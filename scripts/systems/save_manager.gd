extends Node
const SAVE_PATH := "user://pc_build_simulator_save.json"
var data: Dictionary = {}
func _ready() -> void:
 load_game()
func defaults() -> Dictionary:
 return {"money":2500,"level":1,"experience":0,"inventory":[],"unlocked_workshop":1,"completed_orders":0,"builds":[],"settings":{"quality":"medium","sensitivity":1.0,"show_fps":false},"career_started":false}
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
