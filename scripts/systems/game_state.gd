extends Node
var current_mode := "menu"
var current_build: Dictionary = {}
var active_order: Dictionary = {}
const ORDER_TEMPLATES := [
 {"title":"Игровой ПК для Full HD","budget":950,"minimum_score":5500,"benchmark_profile":"gaming","required":["cpu","gpu","motherboard","ram","storage","psu","case"]},
 {"title":"Компактная рабочая станция","budget":1200,"minimum_score":5200,"benchmark_profile":"render","max_cpu_temp":88,"max_power_watts":900,"required":["cpu","motherboard","ram","storage","psu","case"]},
 {"title":"Мощный игровой компьютер","budget":1900,"minimum_score":9000,"benchmark_profile":"gaming","required":["cpu","gpu","motherboard","ram","storage","psu","case"]},
 {"title":"Киберспортивный ПК для высокой частоты кадров","budget":1250,"minimum_score":7800,"benchmark_profile":"gaming","required":["cpu","gpu","motherboard","ram","storage","psu","case","cooler"]},
 {"title":"Станция для 3D-рендеринга","budget":2600,"minimum_score":14500,"benchmark_profile":"render","required":["cpu","motherboard","ram","storage","psu","case","cooler"]},
 {"title":"Игровая система для 1440p","budget":1750,"minimum_score":11800,"benchmark_profile":"gaming","minimum_fps_1440p":90,"required":["cpu","gpu","motherboard","ram","storage","psu","case","cooler"]},
 {"title":"Флагманская игровая сборка 4K","budget":3200,"minimum_score":21000,"benchmark_profile":"stress","minimum_fps_4k":75,"max_gpu_temp":84,"max_power_watts":1100,"required":["cpu","gpu","motherboard","ram","storage","psu","case","cooler"]},
 {"title":"Тихий домашний компьютер","budget":1050,"minimum_score":4300,"benchmark_profile":"balanced","max_cpu_temp":78,"max_gpu_temp":78,"max_power_watts":550,"required":["cpu","motherboard","ram","storage","psu","case","cooler"]}
]
func new_build() -> void:
 current_build = {"cpu":{},"motherboard":{},"gpu":{},"ram":[],"storage":[],"psu":{},"case":{},"cooler":{},"fan":[],"cable_routes":{"24pin":"clean","eps":"clean","pcie":"clean","sata":"clean"},"maintenance":{"dust":0.0,"paste_quality":1.0},"bios":bios_defaults()}
 active_order = {}

func prepare_build_order(order: Dictionary) -> void:
 new_build()
 active_order = order.duplicate(true)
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
const MAINTENANCE_HARDWARE_PROFILES := {
 "intel_ddr4":{"label":"Intel • DDR4 • SATA","cpu":"cpu_i5_13400f","motherboard":"mb_b760_ds3h","gpu":"gpu_rx7600","ram":["ram_16_ddr4","ram_16_ddr4"],"storage":["hdd_4tb"],"psu":"psu_550","case":"case_h5flow","cooler":"cooler_pa120","fan":["fan_f12","fan_f12"]},
 "amd_am4":{"label":"AMD Ryzen • AM4 • NVMe","cpu":"cpu_r7_5800x3d","motherboard":"mb_b550","gpu":"gpu_rx7800xt","ram":["ram_32_ddr4","ram_32_ddr4"],"storage":["ssd_2tb"],"psu":"psu_750","case":"case_h7flow","cooler":"cooler_darkrock4","fan":["fan_f12","fan_f12","fan_f12"]},
 "amd_am5":{"label":"AMD Ryzen • AM5 • DDR5","cpu":"cpu_r5_7600","motherboard":"mb_b650","gpu":"gpu_rtx4070s","ram":["ram_16_ddr5","ram_16_ddr5"],"storage":["ssd_2tb_990pro"],"psu":"psu_750","case":"case_pop","cooler":"cooler_darkrock4","fan":["fan_p12","fan_p12"]}
}
func maintenance_profile_options(level: int) -> Array[String]:
 var available_profiles: Array[String] = ["light","standard"]
 if level >= 4:
  available_profiles.append("severe")
 return available_profiles

func maintenance_hardware_profile_options() -> Array[String]:
 return ["intel_ddr4","amd_am4","amd_am5"]

func maintenance_hardware_profile(profile_id: String) -> Dictionary:
 var profile: Dictionary = MAINTENANCE_HARDWARE_PROFILES.get(profile_id,MAINTENANCE_HARDWARE_PROFILES["intel_ddr4"])
 return profile.duplicate(true)

func _catalog_items(item_ids: Array) -> Array[Dictionary]:
 var result: Array[Dictionary] = []
 for item_id in item_ids:
  var item: Dictionary = Catalog.get_item(str(item_id))
  if not item.is_empty():
   result.append(item)
 return result

func maintenance_order_reward(base_reward: int, severity: String) -> int:
 var profile: Dictionary = MAINTENANCE_PROFILES.get(severity,MAINTENANCE_PROFILES["standard"])
 return int(round(float(base_reward) * float(profile.reward_multiplier)))

func maintenance_condition_for_task(severity: String, task: String) -> Dictionary:
 var profile: Dictionary = MAINTENANCE_PROFILES.get(severity,MAINTENANCE_PROFILES["standard"])
 var health := {"cpu":100.0,"gpu":100.0,"storage":100.0}
 var dust := 0.0
 var paste := 1.0
 match task:
  "clean_dust":
   dust = float(profile.dust)
  "replace_paste":
   paste = float(profile.paste)
  "repair_cpu":
   health.cpu = float(profile.cpu)
  "repair_gpu":
   health.gpu = float(profile.gpu)
  "repair_storage":
   health.storage = float(profile.storage)
  _:
   dust = float(profile.dust)
   paste = float(profile.paste)
   health = {"cpu":float(profile.cpu),"gpu":float(profile.gpu),"storage":float(profile.storage)}
 return {"dust":dust,"paste_quality":paste,"health":health}

func order_reputation_reward(order: Dictionary) -> int:
 if str(order.get("type","build")) != "maintenance":
  return 5
 match str(order.get("severity","standard")):
  "light": return 3
  "severe": return 8
 return 5

func customer_review_for_order(order: Dictionary, build: Dictionary, benchmark_result: Dictionary, compatibility_result: Dictionary) -> Dictionary:
 var score: float = 4.0
 if not bool(compatibility_result.get("compatible",false)):
  score = 1.0
 elif str(order.get("type","build")) == "maintenance":
  score = 4.5
  var service_hottest: float = maxf(float(benchmark_result.get("estimated_cpu_temp",35.0)),float(benchmark_result.get("estimated_gpu_temp",35.0)))
  if service_hottest > 90.0:
   score -= 1.2
  elif service_hottest > 80.0:
   score -= 0.6
  if int(benchmark_result.get("thermal_throttle_percent",0)) > 0:
   score -= minf(1.0,float(benchmark_result.get("thermal_throttle_percent",0)) / 25.0)
  if not benchmark_result.get("damaged_components",[]).is_empty():
   score -= 0.5
 else:
  var target_score: int = maxi(1,int(order.get("minimum_score",1)))
  var achieved_score: float = float(benchmark_result.get("overall",0))
  var ratio: float = achieved_score / float(target_score)
  score = 3.0 + clampf((ratio - 1.0) * 2.0,0.0,1.7)
  var build_hottest: float = maxf(float(benchmark_result.get("estimated_cpu_temp",35.0)),float(benchmark_result.get("estimated_gpu_temp",35.0)))
  if build_hottest > 90.0:
   score -= 1.0
  elif build_hottest > 80.0:
   score -= 0.5
  var warnings: Array = compatibility_result.get("warnings",[])
  score -= minf(0.8,float(warnings.size()) * 0.2)
  var budget: int = int(order.get("budget",0))
  if budget > 0 and build_cost_for_review(build) <= int(float(budget) * 0.8):
   score += 0.3
 var stars: int = clampi(roundi(score),1,5)
 var review_text := ""
 match stars:
  5: review_text = "Клиент в восторге: работа выполнена отлично и компьютер готов к нагрузкам."
  4: review_text = "Клиент доволен: компьютер работает хорошо, мастерская заслужила доверие."
  3: review_text = "Клиент принял работу: задача решена, но есть пространство для улучшений."
  2: review_text = "Клиент заметил недостатки: стоит внимательнее проверять охлаждение и комплектующие."
  _: review_text = "Клиент разочарован: качество результата оказалось ниже ожиданий."
 return {"rating":stars,"review":review_text,"bonus":order_quality_bonus(int(order.get("reward",0)),stars)}

func build_cost_for_review(build: Dictionary) -> int:
 var total := 0
 for value in build.values():
  if value is Dictionary:
   total += int(value.get("price",0))
  elif value is Array:
   for item in value:
    if item is Dictionary:
     total += int(item.get("price",0))
 return total

func order_quality_bonus(base_reward: int, stars: int) -> int:
 var bonus_percent: int = clampi(stars - 3,0,2) * 5
 return int(round(float(base_reward) * float(bonus_percent) / 100.0))

func maintenance_customer_symptom(task: String, severity: String) -> String:
 var tone := "" if severity == "light" else "" if severity == "standard" else "Ситуация срочная: "
 match task:
  "clean_dust": return tone + "компьютер стал громче шуметь, а корпус давно не чистили."
  "replace_paste": return tone + "после нагрузки процессор быстро нагревается и снижает частоты."
  "repair_cpu": return tone + "система зависает даже при обычной работе, подозреваю процессор."
  "repair_gpu": return tone + "в играх появились просадки и артефакты изображения."
  "repair_storage": return tone + "загрузка системы стала долгой, файлы открываются с задержкой."
 return "Клиент просит провести полную диагностику компьютера."

func order_benchmark_profile(order: Dictionary) -> String:
 var profile := str(order.get("benchmark_profile","balanced"))
 return "render" if profile == "rendering" else profile if ["balanced","gaming","render","stress"].has(profile) else "balanced"

func order_frame_rate_requirements(order: Dictionary) -> Array[String]:
 var requirements: Array[String] = []
 if order.has("minimum_fps_1440p"):
  requirements.append("1440p ≥ %d FPS" % int(order.minimum_fps_1440p))
 if order.has("minimum_fps_4k"):
  requirements.append("4K ≥ %d FPS" % int(order.minimum_fps_4k))
 return requirements

func validate_order_frame_rate(order: Dictionary, benchmark_result: Dictionary) -> Dictionary:
 var errors: Array[String] = []
 if order.has("minimum_fps_1440p"):
  var target_1440p := int(order.minimum_fps_1440p)
  var actual_1440p := int(benchmark_result.get("estimated_fps_1440p",0))
  if actual_1440p < target_1440p:
   errors.append("1440p: %d / %d FPS" % [actual_1440p,target_1440p])
 if order.has("minimum_fps_4k"):
  var target_4k := int(order.minimum_fps_4k)
  var actual_4k := int(benchmark_result.get("estimated_fps_4k",0))
  if actual_4k < target_4k:
   errors.append("4K: %d / %d FPS" % [actual_4k,target_4k])
 return {"passed":errors.is_empty(),"errors":errors}

func order_thermal_requirements(order: Dictionary) -> Array[String]:
 var requirements: Array[String] = []
 if order.has("max_cpu_temp"):
  requirements.append("CPU ≤ %d°C" % int(order.max_cpu_temp))
 if order.has("max_gpu_temp"):
  requirements.append("GPU ≤ %d°C" % int(order.max_gpu_temp))
 if order.has("max_power_watts"):
  requirements.append("Потребление ≤ %d Вт" % int(order.max_power_watts))
 return requirements

func validate_order_thermals(order: Dictionary, benchmark_result: Dictionary) -> Dictionary:
 var errors: Array[String] = []
 if order.has("max_cpu_temp"):
  var cpu_limit := float(order.max_cpu_temp)
  var cpu_temp := float(benchmark_result.get("estimated_cpu_temp",0.0))
  if cpu_temp > cpu_limit:
   errors.append("CPU %d°C / лимит %d°C" % [int(round(cpu_temp)),int(round(cpu_limit))])
 if order.has("max_gpu_temp"):
  var gpu_limit := float(order.max_gpu_temp)
  var gpu_temp := float(benchmark_result.get("estimated_gpu_temp",0.0))
  if gpu_temp > gpu_limit:
   errors.append("GPU %d°C / лимит %d°C" % [int(round(gpu_temp)),int(round(gpu_limit))])
 if order.has("max_power_watts"):
  var power_limit := int(order.max_power_watts)
  var power_draw := int(benchmark_result.get("estimated_power_watts",0))
  if power_draw > power_limit:
   errors.append("Потребление %d Вт / лимит %d Вт" % [power_draw,power_limit])
 return {"passed":errors.is_empty(),"errors":errors}

func order_benchmark_profile_label(order: Dictionary) -> String:
 match order_benchmark_profile(order):
  "gaming": return "ИГРОВОЙ • УПОР НА GPU"
  "render": return "РЕНДЕРИНГ • УПОР НА CPU"
  "stress": return "СТРЕСС-ТЕСТ • МАКСИМАЛЬНАЯ НАГРУЗКА"
  _: return "СБАЛАНСИРОВАННЫЙ"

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
  var hardware_options := maintenance_hardware_profile_options()
  var hardware_id: String = hardware_options.pick_random()
  var hardware_profile: Dictionary = maintenance_hardware_profile(hardware_id)
  active_order.hardware_profile = hardware_id
  active_order.hardware_profile_label = str(hardware_profile.label)
  active_order.customer_symptom = maintenance_customer_symptom(str(active_order.get("task","")),severity)
 else:
  active_order = ORDER_TEMPLATES.pick_random().duplicate(true)
  active_order.type = "build"
  active_order.reward = int(active_order.budget * 0.18)
 active_order.client = ["Алексей","Мария","Дмитрий","Ирина","Максим"].pick_random()
 return active_order

func prepare_maintenance_build() -> void:
 var severity := str(active_order.get("severity","standard"))
 var task := str(active_order.get("task",""))
 var condition := maintenance_condition_for_task(severity,task)
 var hardware_id := str(active_order.get("hardware_profile","intel_ddr4"))
 var hardware: Dictionary = maintenance_hardware_profile(hardware_id)
 current_build = {
  "cpu":Catalog.get_item(str(hardware.cpu)),
  "motherboard":Catalog.get_item(str(hardware.motherboard)),
  "gpu":Catalog.get_item(str(hardware.gpu)),
  "ram":_catalog_items(hardware.get("ram",[])),
  "storage":_catalog_items(hardware.get("storage",[])),
  "psu":Catalog.get_item(str(hardware.psu)),
  "case":Catalog.get_item(str(hardware.case)),
  "cooler":Catalog.get_item(str(hardware.cooler)),
  "fan":_catalog_items(hardware.get("fan",[])),
  "maintenance":{"dust":float(condition.dust),"paste_quality":float(condition.paste_quality),"health":condition.health}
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
   var present: bool =  (installed is Dictionary and not installed.is_empty()) or (installed is Array and not installed.is_empty())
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
   var present: bool =  (installed is Dictionary and not installed.is_empty()) or (installed is Array and not installed.is_empty())
   if not present:
    return false
   var health: Dictionary = maintenance.get("health",{})
   return float(health.get(category,100.0)) >= 99.99
 return false
func installed_component_count(build: Dictionary) -> int:
 var count := 0
 for category in ["cpu","motherboard","gpu","ram","storage","psu","case","cooler","fan"]:
  var value: Variant = build.get(category,{})
  if value is Dictionary and not value.is_empty():
   count += 1
  elif value is Array:
   count += value.size()
 return count

func bios_defaults() -> Dictionary:
 return {"memory_profile":"auto","fan_profile":"balanced","boot_device":"auto"}

func bios_settings_for(build: Dictionary) -> Dictionary:
 var settings: Dictionary = build.get("bios",{}).duplicate(true) if build.get("bios",{}) is Dictionary else {}
 var defaults := bios_defaults()
 for key in defaults:
  if not settings.has(key):
   settings[key] = defaults[key]
 if not ["auto","jedec","xmp","expo"].has(str(settings.memory_profile)):
  settings.memory_profile = "auto"
 if not ["quiet","balanced","performance"].has(str(settings.fan_profile)):
  settings.fan_profile = "balanced"
 if not ["auto","nvme","sata"].has(str(settings.boot_device)):
  settings.boot_device = "auto"
 return settings

func set_bios_setting(setting: String, value: String) -> bool:
 var allowed := {"memory_profile":["auto","jedec","xmp","expo"],"fan_profile":["quiet","balanced","performance"],"boot_device":["auto","nvme","sata"]}
 if not allowed.has(setting) or not allowed[setting].has(value):
  return false
 var settings := bios_settings_for(current_build)
 settings[setting] = value
 current_build["bios"] = settings
 return true

func bios_effective_memory_speed(build: Dictionary) -> int:
 var board: Dictionary = build.get("motherboard",{}) if build.get("motherboard",{}) is Dictionary else {}
 var ram_value: Variant = build.get("ram",[])
 var rated_speed := 0
 for module in (ram_value if ram_value is Array else [ram_value]):
  if module is Dictionary:
   var module_speed := int(module.get("speed_mhz",0))
   if module_speed > 0:
    rated_speed = module_speed if rated_speed <= 0 else mini(rated_speed,module_speed)
 var jedec_speed := 3200 if str(board.get("ram","")) == "DDR4" else 4800
 var profile := str(bios_settings_for(build).memory_profile)
 var requested_speed := mini(rated_speed,jedec_speed) if profile in ["auto","jedec"] else rated_speed
 return mini(requested_speed,int(board.get("max_memory_speed_mhz",requested_speed))) if rated_speed > 0 else 0

func bios_fan_speed_multiplier(build: Dictionary) -> float:
 match str(bios_settings_for(build).fan_profile):
  "quiet": return 0.65
  "performance": return 1.35
  _: return 1.0

func bios_boot_device_status(build: Dictionary) -> Dictionary:
 var settings := bios_settings_for(build)
 var has_nvme := false
 var has_sata := false
 var storage_value: Variant = build.get("storage",[])
 var drives: Array = storage_value if storage_value is Array else [storage_value]
 for drive in drives:
  if not drive is Dictionary:
   continue
  var interface_name := str(drive.get("interface","")).to_lower()
  var form_factor := str(drive.get("form_factor","")).to_lower()
  if interface_name == "nvme" or form_factor == "m.2":
   has_nvme = true
  elif interface_name == "sata" or form_factor in ["2.5","3.5"]:
   has_sata = true
 var preferred := str(settings.boot_device)
 var available := true
 var detail := "Автоматический выбор загрузочного накопителя"
 if preferred == "nvme":
  available = has_nvme
  detail = "NVMe " + ("обнаружен" if available else "не найден")
 elif preferred == "sata":
  available = has_sata
  detail = "SATA " + ("обнаружен" if available else "не найден")
 elif drives.is_empty():
  available = false
  detail = "Загрузочный накопитель не обнаружен"
 return {"available":available,"detail":detail,"nvme":has_nvme,"sata":has_sata}

func _post_component_present(value: Variant) -> bool:
 if value is Dictionary:
  return not value.is_empty()
 if value is Array:
  for item in value:
   if item is Dictionary and not item.is_empty():
    return true
 return false

func post_diagnostics(build: Dictionary) -> Dictionary:
 var checks: Array[Dictionary] = []
 var required_slots := [
  {"slot":"cpu","name":"Процессор"},
  {"slot":"motherboard","name":"Материнская плата"},
  {"slot":"ram","name":"Оперативная память"},
  {"slot":"gpu","name":"Видеокарта"},
  {"slot":"psu","name":"Блок питания"},
  {"slot":"cooler","name":"Охлаждение процессора"}
 ]
 for requirement in required_slots:
  var slot := str(requirement.slot)
  var present := _post_component_present(build.get(slot,{}))
  checks.append({"name":str(requirement.name),"passed":present,"blocking":true,"detail":"Обнаружено" if present else "Компонент не установлен"})
 var storage_present := _post_component_present(build.get("storage",[]))
 checks.append({"name":"Накопитель","passed":storage_present,"blocking":false,"detail":"Устройство найдено" if storage_present else "Нет загрузочного устройства — BIOS доступен, ОС не загрузится"})
 var compatibility_result: Dictionary = Compatibility.validate(build)
 var compatibility_ok := bool(compatibility_result.get("compatible",false))
 var compatibility_detail := "Все аппаратные проверки пройдены"
 if not compatibility_ok:
  var compatibility_errors := PackedStringArray()
  for error in compatibility_result.get("errors",[]):
   compatibility_errors.append(str(error))
  compatibility_detail = "; ".join(compatibility_errors)
 checks.append({"name":"Совместимость","passed":compatibility_ok,"blocking":true,"detail":compatibility_detail})
 var benchmark_result: Dictionary = Benchmark.run_benchmark(build)
 var psu_value: Variant = build.get("psu",{})
 var psu_wattage := int(psu_value.get("wattage",0)) if psu_value is Dictionary else 0
 var required_wattage := int(ceil(float(benchmark_result.get("estimated_power_watts",0)) * 1.15))
 var power_headroom_ok := psu_wattage >= required_wattage and psu_wattage > 0
 checks.append({"name":"Резерв мощности БП","passed":power_headroom_ok,"blocking":false,"detail":"БП %d Вт • желательно не менее %d Вт" % [psu_wattage,required_wattage]})
 var boot_status: Dictionary = bios_boot_device_status(build)
 checks.append({"name":"Приоритет загрузки","passed":bool(boot_status.available),"blocking":false,"detail":str(boot_status.detail)})
 var can_boot := true
 var warning_count := 0
 for check in checks:
  if not bool(check.get("passed",false)):
   if bool(check.get("blocking",false)):
    can_boot = false
   else:
    warning_count += 1
 return {"checks":checks,"can_boot":can_boot,"warning_count":warning_count,"compatibility":compatibility_result,"benchmark":benchmark_result}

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
