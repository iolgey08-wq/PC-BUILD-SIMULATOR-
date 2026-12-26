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
const MAINTENANCE_ORDERS := [
 {"title":"Срочная очистка игрового ПК","task":"clean_dust","description":"Клиент жалуется на перегрев из-за пыли. Очисти систему охлаждения.","reward":140},
 {"title":"Обслуживание системы охлаждения","task":"replace_paste","description":"Температуры процессора выросли. Замени термопасту.","reward":165},
 {"title":"Восстановление процессора","task":"repair_cpu","description":"Процессор работает нестабильно. Восстанови его ресурс до 100%.","reward":210},
 {"title":"Ремонт видеокарты","task":"repair_gpu","description":"Видеокарта теряет производительность. Проведи ремонт до 100%.","reward":240},
 {"title":"Восстановление накопителя","task":"repair_storage","description":"Накопитель показывает признаки износа. Восстанови его ресурс.","reward":180}
]
const MAINTENANCE_PROFILES := {
 "light":{"label":"ЛЁГКАЯ","reward_multiplier":1.0,"dust":32.0,"paste":0.55,"cpu":78.0,"gpu":82.0,"storage":86.0},
 "standard":{"label":"СРЕДНЯЯ","reward_multiplier":1.25,"dust":58.0,"paste":0.25,"cpu":58.0,"gpu":64.0,"storage":72.0},
 "severe":{"label":"СЛОЖНАЯ","reward_multiplier":1.6,"dust":86.0,"paste":0.08,"cpu":35.0,"gpu":42.0,"storage":50.0}
}
func maintenance_profile_options(level: int) -> Array[String]:
 var available_profiles: Array[String] = ["light","standard"]
 if level >= 4:
  available_profiles.append("severe")
 return available_profiles

func maintenance_order_reward(base_reward: int, severity: String) -> int:
 var profile: Dictionary = MAINTENANCE_PROFILES.get(severity,MAINTENANCE_PROFILES["standard"])
 return int(round(float(base_reward) * float(profile.reward_multiplier)))

func generate_order() -> Dictionary:
 if randf() < 0.35:
  active_order = MAINTENANCE_ORDERS.pick_random().duplicate(true)
  active_order.type = "maintenance"
  var available_profiles := maintenance_profile_options(int(SaveManager.data.get("level",1)))
  var severity: String = available_profiles.pick_random()
  var profile: Dictionary = MAINTENANCE_PROFILES[severity]
  active_order.severity = severity
  active_order.severity_label = str(profile.label)
  active_order.reward = maintenance_order_reward(int(active_order.reward),severity)
 else:
  active_order = ORDER_TEMPLATES.pick_random().duplicate(true)
  active_order.type = "build"
  active_order.reward = int(active_order.budget * 0.18)
 active_order.client = ["Алексей","Мария","Дмитрий","Ирина","Максим"].pick_random()
 return active_order

func prepare_maintenance_build() -> void:
 var cpu: Dictionary = Catalog.get_item("cpu_i5_12400f")
 var gpu: Dictionary = Catalog.get_item("gpu_rtx4060")
 var severity := str(active_order.get("severity","standard"))
 var profile: Dictionary = MAINTENANCE_PROFILES.get(severity,MAINTENANCE_PROFILES["standard"])
 current_build = {
  "cpu":cpu,"motherboard":Catalog.get_item("mb_b660_d4"),"gpu":gpu,
  "ram":[Catalog.get_item("ram_16_ddr4"),Catalog.get_item("ram_16_ddr4")],
  "storage":[Catalog.get_item("ssd_1tb")],"psu":Catalog.get_item("psu_650"),
  "case":Catalog.get_item("case_4000d"),"cooler":Catalog.get_item("cooler_pa120"),
  "fan":[Catalog.get_item("fan_af120"),Catalog.get_item("fan_af120")],
  "maintenance":{"dust":float(profile.dust),"paste_quality":float(profile.paste),"health":{"cpu":float(profile.cpu),"gpu":float(profile.gpu),"storage":float(profile.storage)}}
 }

func maintenance_task_status(task: String, build: Dictionary) -> String:
 var maintenance: Dictionary = build.get("maintenance",{})
 match task:
  "clean_dust":
   return "Пыль: %d%% / цель 0%%" % int(round(float(maintenance.get("dust",0.0))))
  "replace_paste":
   return "Термопаста: %d%% / цель 100%%" % int(round(float(maintenance.get("paste_quality",1.0)) * 100.0))
  "repair_cpu","repair_gpu","repair_storage":
   var category := task.trim_prefix("repair_")
   var installed = build.get(category,{})
   var present := (installed is Dictionary and not installed.is_empty()) or (installed is Array and not installed.is_empty())
   if not present:
    return "Компонент %s отсутствует" % category.to_upper()
   var health: Dictionary = maintenance.get("health",{})
   return "%s: %d%% / цель 100%%" % [category.to_upper(),int(round(float(health.get(category,100.0))))]
 return "Неизвестная задача"

func maintenance_task_complete(task: String, build: Dictionary) -> bool:
 var maintenance: Dictionary = build.get("maintenance",{})
 match task:
  "clean_dust":
   return float(maintenance.get("dust",0.0)) <= 0.1
  "replace_paste":
   return float(maintenance.get("paste_quality",1.0)) >= 0.999
  "repair_cpu","repair_gpu","repair_storage":
   var category := task.trim_prefix("repair_")
   var installed = build.get(category,{})
   var present := (installed is Dictionary and not installed.is_empty()) or (installed is Array and not installed.is_empty())
   if not present:
    return false
   var health: Dictionary = maintenance.get("health",{})
   return float(health.get(category,100.0)) >= 99.99
 return false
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
