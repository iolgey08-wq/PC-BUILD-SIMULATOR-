extends Node
const SAVE_PATH := "user://pc_build_simulator_save.json"
const TEMP_PATH := "user://pc_build_simulator_save.tmp"
const BACKUP_PATH := "user://pc_build_simulator_save.bak"
var data: Dictionary = {}

func _ready() -> void:
 load_game()

func defaults() -> Dictionary:
 return {"money":2500,"level":1,"experience":0,"inventory":[],"workshop_layout":[],"unlocked_workshop":1,"completed_orders":0,"reputation":0,"customer_rating_total":0,"customer_rating_count":0,"last_customer_rating":0,"last_customer_review":"","five_star_orders":0,"career_rewards_earned":0,"builds":[],"settings":{"quality":"medium","sensitivity":1.0,"show_fps":false,"rgb_hue":0.52},"career_started":false,"tutorial_completed":false}

func _read_save(path: String) -> Variant:
 if not FileAccess.file_exists(path):
  return null
 var file := FileAccess.open(path,FileAccess.READ)
 if file == null:
  return null
 var parsed = JSON.parse_string(file.get_as_text())
 file.close()
 return parsed if parsed is Dictionary else null

func _merge_defaults() -> void:
 var default_data := defaults()
 for key in default_data:
  if not data.has(key):
   var fallback = default_data[key]
   data[key] = fallback.duplicate(true) if fallback is Dictionary or fallback is Array else fallback
 for key in ["inventory","workshop_layout","builds"]:
  if not (data.get(key) is Array):
   data[key] = default_data[key].duplicate(true)
 if not (data.get("settings") is Dictionary):
  data.settings = default_data.settings.duplicate(true)
 else:
  for setting in default_data.settings:
   if not data.settings.has(setting):
    data.settings[setting] = default_data.settings[setting]

func load_game() -> void:
 var parsed = _read_save(SAVE_PATH)
 var recovered_from_backup := false
 if not (parsed is Dictionary):
  parsed = _read_save(BACKUP_PATH)
  recovered_from_backup = parsed is Dictionary
 data = parsed if parsed is Dictionary else defaults()
 _merge_defaults()
 if parsed == null or recovered_from_backup:
  save_game()

func save_game() -> void:
 var file := FileAccess.open(TEMP_PATH,FileAccess.WRITE)
 if file == null:
  push_error("Не удалось открыть временный файл сохранения: " + str(FileAccess.get_open_error()))
  return
 file.store_string(JSON.stringify(data,"\t"))
 file.flush()
 var write_error := file.get_error()
 file.close()
 if write_error != OK:
  DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
  push_error("Не удалось записать файл сохранения: " + str(write_error))
  return
 var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
 var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
 var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
 if FileAccess.file_exists(BACKUP_PATH):
  var remove_backup_error := DirAccess.remove_absolute(backup_absolute)
  if remove_backup_error != OK:
   DirAccess.remove_absolute(temp_absolute)
   push_error("Не удалось обновить резервную копию сохранения: " + str(remove_backup_error))
   return
 if FileAccess.file_exists(SAVE_PATH):
  var backup_error := DirAccess.rename_absolute(save_absolute,backup_absolute)
  if backup_error != OK:
   DirAccess.remove_absolute(temp_absolute)
   push_error("Не удалось создать резервную копию сохранения: " + str(backup_error))
   return
 var replace_error := DirAccess.rename_absolute(temp_absolute,save_absolute)
 if replace_error != OK:
  if FileAccess.file_exists(BACKUP_PATH):
   DirAccess.rename_absolute(backup_absolute,save_absolute)
  push_error("Не удалось заменить файл сохранения: " + str(replace_error))
  return

func record_customer_review(review: Dictionary) -> void:
 var rating: int = clampi(int(review.get("rating",3)),1,5)
 data.customer_rating_total = int(data.get("customer_rating_total",0)) + rating
 data.customer_rating_count = int(data.get("customer_rating_count",0)) + 1
 data.last_customer_rating = rating
 data.last_customer_review = str(review.get("review",""))
 if rating == 5:
  data.five_star_orders = int(data.get("five_star_orders",0)) + 1
 save_game()

func add_money(amount: int) -> void:
 data.money = int(data.get("money",0)) + amount
 save_game()

func spend_money(amount: int) -> bool:
 if int(data.get("money",0)) < amount: return false
 data.money = int(data.money) - amount
 save_game()
 return true

func level_up_reward(new_level: int) -> int:
 return 200 + maxi(1,new_level) * 150

func add_experience(amount: int) -> void:
 data.experience = maxi(0,int(data.get("experience",0)) + amount)
 while int(data.experience) >= int(data.level) * 500:
  data.experience = int(data.experience) - int(data.level) * 500
  data.level = int(data.level) + 1
  var milestone_reward := level_up_reward(int(data.level))
  data.money = int(data.get("money",0)) + milestone_reward
  data.career_rewards_earned = int(data.get("career_rewards_earned",0)) + milestone_reward
 save_game()
