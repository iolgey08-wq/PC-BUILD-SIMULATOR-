extends Node
var current_mode := "menu"
var current_build: Dictionary = {}
var active_order: Dictionary = {}
const ORDER_TEMPLATES := [
 {"title":"Игровой ПК для Full HD","budget":950,"minimum_score":5500,"required":["cpu","gpu","motherboard","ram","storage","psu","case"]},
 {"title":"Компактная рабочая станция","budget":1200,"minimum_score":5200,"required":["cpu","motherboard","ram","storage","psu","case"]},
 {"title":"Мощный игровой компьютер","budget":1900,"minimum_score":9000,"required":["cpu","gpu","motherboard","ram","storage","psu","case"]}
]
func new_build() -> void:
 current_build = {"cpu":{},"motherboard":{},"gpu":{},"ram":[],"storage":[],"psu":{},"case":{},"cooler":{},"fan":[],"maintenance":{"dust":0.0,"paste_quality":1.0}}
func generate_order() -> Dictionary:
 active_order = ORDER_TEMPLATES.pick_random().duplicate(true)
 active_order.client = ["Алексей","Мария","Дмитрий","Ирина","Максим"].pick_random()
 active_order.reward = int(active_order.budget * 0.18)
 return active_order
func build_cost() -> int:
 var total := 0
 for value in current_build.values():
  if value is Dictionary: total += int(value.get("price",0))
  elif value is Array:
   for item in value: total += int(item.get("price",0))
 return total
func build_performance() -> int:
 var score := 0
 for key in ["cpu","gpu"]:
  var component = current_build.get(key,{})
  if component is Dictionary:
   score += int(component.get("performance",0))
 var storage_value = current_build.get("storage",[])
 if storage_value is Dictionary:
  score += int(storage_value.get("performance",0))
 elif storage_value is Array:
  var storage_scores: Array[int] = []
  for storage_item in storage_value:
   if storage_item is Dictionary:
    storage_scores.append(int(storage_item.get("performance",0)))
  storage_scores.sort()
  if not storage_scores.is_empty():
   score += storage_scores[storage_scores.size() - 1]
   for index in range(storage_scores.size() - 1):
    score += int(float(storage_scores[index]) * 0.25)
 var ram_value = current_build.get("ram",[])
 if ram_value is Dictionary:
  score += int(ram_value.get("performance",0))
 elif ram_value is Array:
  for ram_item in ram_value:
   if ram_item is Dictionary:
    score += int(ram_item.get("performance",0))
 return score
func build_complete_for_order() -> bool:
 for slot in active_order.get("required",[]):
  var value = current_build.get(slot,{})
  if value is Dictionary and value.is_empty():
   return false
  if value is Array and value.is_empty():
   return false
  if value == null:
   return false
 return true
