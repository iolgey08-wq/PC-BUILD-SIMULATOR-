extends Node
var current_mode := "menu"
var current_build: Dictionary = {}
var active_order: Dictionary = {}
const ORDER_TEMPLATES := [
 {"title":"Игровой ПК для Full HD","budget":950,"minimum_score":6500,"required":["cpu","gpu","motherboard","ram","storage","psu","case"]},
 {"title":"Компактная рабочая станция","budget":1200,"minimum_score":7800,"required":["cpu","motherboard","ram","storage","psu","case"]},
 {"title":"Мощный игровой компьютер","budget":1900,"minimum_score":11500,"required":["cpu","gpu","motherboard","ram","storage","psu","case"]}
]
func new_build() -> void:
 current_build = {"cpu":{},"motherboard":{},"gpu":{},"ram":{},"storage":{},"psu":{},"case":{},"cooler":{},"fan":[]}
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
 for key in ["cpu","gpu","ram","storage"]:
  score += int(current_build.get(key,{}).get("performance",0))
 return score
func build_complete_for_order() -> bool:
 for slot in active_order.get("required",[]):
  if current_build.get(slot,{}).is_empty(): return false
 return true
