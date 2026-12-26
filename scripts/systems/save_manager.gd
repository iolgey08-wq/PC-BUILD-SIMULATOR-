extends Node
const SAVE_PATH := "user://pc_build_simulator_save.json"
var data: Dictionary = {}
func _ready() -> void:
 load_game()
func defaults() -> Dictionary:
 return {"money":2500,"level":1,"experience":0,"inventory":[],"workshop_layout":[],"unlocked_workshop":1,"completed_orders":0,"builds":[],"settings":{"quality":"medium","sensitivity":1.0,"show_fps":false,"rgb_hue":0.52},"career_started":false,"tutorial_completed":false}
func load_game() -> void:
 if not FileAccess.file_exists(SAVE_PATH):
  data = defaults()
  save_game()
  return
 var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
 if file == null:
  data = defaults()
  return
 var parsed = JSON.parse_string(file.get_as_text())
 data = parsed if parsed is Dictionary else defaults()
 for key in defaults():
  if not data.has(key): data[key] = defaults()[key]
 var default_settings: Dictionary = defaults().settings
 if not (data.settings is Dictionary):
  data.settings = default_settings.duplicate(true)
 else:
  for setting in default_settings:
   if not data.settings.has(setting):
    data.settings[setting] = default_settings[setting]
func save_game() -> void:
 var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
 if file: file.store_string(JSON.stringify(data,"\t"))
func add_money(amount: int) -> void:
 data.money = int(data.get("money",0)) + amount
 save_game()
func spend_money(amount: int) -> bool:
 if int(data.get("money",0)) < amount: return false
 data.money = int(data.money) - amount
 save_game()
 return true
func add_experience(amount: int) -> void:
 data.experience = int(data.get("experience",0)) + amount
 while int(data.experience) >= int(data.level) * 500:
  data.experience = int(data.experience) - int(data.level) * 500
  data.level = int(data.level) + 1
 save_game()
