extends Node

func run_benchmark(build: Dictionary, profile: String = "balanced") -> Dictionary:
 var cpu: Dictionary = _component_dictionary(build.get("cpu",{}))
 var gpu: Dictionary = _component_dictionary(build.get("gpu",{}))
 var ram_value = build.get("ram",{})
 var storage_value = build.get("storage",{})
 var normalized_profile := "render" if profile == "rendering" else profile
 var profile_key := normalized_profile if normalized_profile in ["balanced","gaming","render","stress"] else "balanced"
 var profile_names := {"balanced":"Сбалансированный","gaming":"Игровой","render":"Рендеринг","stress":"Стресс-тест"}
 var cpu_load_factor: float = 1.18 if profile_key == "stress" else 1.12 if profile_key == "render" else 0.95 if profile_key == "gaming" else 1.0
 var gpu_load_factor: float = 1.18 if profile_key == "stress" else 0.88 if profile_key == "render" else 1.0
 var maintenance: Dictionary = _component_dictionary(build.get("maintenance",{}))
 var health: Dictionary = _component_dictionary(maintenance.get("health",{}))
 var cpu_health: float = clampf(float(health.get("cpu",100.0)),0.0,100.0)
 var gpu_health: float = clampf(float(health.get("gpu",100.0)),0.0,100.0)
 var storage_health: float = clampf(float(health.get("storage",100.0)),0.0,100.0)
 var tuning: Dictionary = _component_dictionary(build.get("overclock",{}))
 var cpu_overclock: float = clampf(float(tuning.get("cpu",0.0)),0.0,15.0) if not cpu.is_empty() else 0.0
 var gpu_overclock: float = clampf(float(tuning.get("gpu",0.0)),0.0,20.0) if not gpu.is_empty() else 0.0
 var cpu_score := int(float(cpu.get("performance",0)) * (0.55 + cpu_health * 0.0045) * (1.0 + cpu_overclock * 0.006))
 var gpu_score := int(float(gpu.get("performance",0)) * (0.55 + gpu_health * 0.0045) * (1.0 + gpu_overclock * 0.008))
 var ram_score := 0
 if ram_value is Dictionary:
  ram_score = int(ram_value.get("performance",0))
 elif ram_value is Array:
  var total_ram_score := 0
  for ram_item in ram_value:
   if ram_item is Dictionary:
    total_ram_score += int(ram_item.get("performance",0))
  ram_score = int(float(total_ram_score) * minf(1.0,1.0 / maxf(1.0,float(ram_value.size()) / 2.0)))
 var bios: Dictionary = build.get("bios",{}) if build.get("bios",{}) is Dictionary else {}
 var memory_profile := str(bios.get("memory_profile","auto"))
 var rated_memory_speed := 0
 var memory_modules: Array = ram_value if ram_value is Array else [ram_value]
 for memory_module in memory_modules:
  if memory_module is Dictionary:
   var module_speed := int(memory_module.get("speed_mhz",0))
   if module_speed > 0:
    rated_memory_speed = module_speed if rated_memory_speed <= 0 else mini(rated_memory_speed,module_speed)
 var motherboard: Dictionary = _component_dictionary(build.get("motherboard",{}))
 var memory_jedec_speed := 3200 if str(motherboard.get("ram","")) == "DDR4" else 4800
 var requested_memory_speed := mini(rated_memory_speed,memory_jedec_speed) if memory_profile in ["auto","jedec"] else rated_memory_speed
 var effective_memory_speed := mini(requested_memory_speed,int(motherboard.get("max_memory_speed_mhz",requested_memory_speed))) if rated_memory_speed > 0 else 0
 if rated_memory_speed > 0 and effective_memory_speed > 0:
  ram_score = int(float(ram_score) * clampf(float(effective_memory_speed) / float(maxi(1,memory_jedec_speed)),0.85,1.35))
 var fan_profile := str(bios.get("fan_profile","balanced"))
 var fan_curve_temp_adjustment := -4.0 if fan_profile == "performance" else 4.0 if fan_profile == "quiet" else 0.0
 var storage_metrics: Dictionary = _storage_metrics(storage_value)
 var storage_score := 0
 if storage_value is Dictionary:
  storage_score = int(storage_value.get("performance",0))
 elif storage_value is Array:
  var drive_scores: Array[int] = []
  for drive in storage_value:
   if drive is Dictionary:
    drive_scores.append(int(drive.get("performance",0)))
  drive_scores.sort()
  if not drive_scores.is_empty():
   storage_score = drive_scores[drive_scores.size() - 1]
   for index in range(drive_scores.size() - 1):
    storage_score += int(float(drive_scores[index]) * 0.25)
 storage_score = int(float(storage_score) * (0.55 + storage_health * 0.0045))
 var gaming: int
 var productivity: int
 if profile_key == "gaming":
  gaming = int(gpu_score * 0.78 + cpu_score * 0.22)
  productivity = int(cpu_score * 0.62 + ram_score * 0.22 + storage_score * 0.16)
 elif profile_key == "render":
  gaming = int(gpu_score * 0.50 + cpu_score * 0.50)
  productivity = int(cpu_score * 0.72 + ram_score * 0.18 + storage_score * 0.10)
 else:
  gaming = int(gpu_score * 0.72 + cpu_score * 0.28)
  productivity = int(cpu_score * 0.62 + ram_score * 0.22 + storage_score * 0.16)
 var overall := int(gaming * 0.65 + productivity * 0.35)
 var fps := int(gaming / 75.0)
 var cpu_watts := int(round(float(cpu.get("tdp",0)) * (1.0 + cpu_overclock * 0.018) * cpu_load_factor))
 var gpu_watts := int(round(float(gpu.get("tdp",0)) * (1.0 + gpu_overclock * 0.020) * gpu_load_factor))
 var estimated_power := cpu_watts + gpu_watts + 250
 var psu: Dictionary = _component_dictionary(build.get("psu",{}))
 var psu_capacity: int = int(psu.get("wattage",0))
 var psu_efficiency: float = clampf(float(psu.get("efficiency",0.90)),0.70,0.98)
 var wall_power: int = int(ceil(float(estimated_power) / psu_efficiency)) if estimated_power > 0 else 0
 var psu_load_percent: float = float(estimated_power) / float(psu_capacity) * 100.0 if psu_capacity > 0 else 0.0
 var psu_headroom: int = psu_capacity - estimated_power
 var monthly_energy_cost: float = float(wall_power) / 1000.0 * 4.0 * 30.0 * 0.35
 var fan_count := _fan_count(build.get("fan",[]))
 var total_airflow_cfm := _fan_airflow_cfm(build.get("fan",[]))
 var airflow_bonus: int = mini(12,maxi(mini(12,fan_count * 2),int(total_airflow_cfm / 25.0)))
 var cooler: Dictionary = _component_dictionary(build.get("cooler",{}))
 var cooler_capacity: int = int(cooler.get("max_tdp",65)) if not cooler.is_empty() else 65
 var cooler_bonus: float = minf(14.0,5.0 + float(cooler_capacity) * 0.035) if not cooler.is_empty() else 0.0
 var cpu_thermal_overload: int = maxi(0,cpu_watts - cooler_capacity)
 var dust_level: float = clampf(float(maintenance.get("dust",0.0)),0.0,100.0)
 var paste_quality: float = clampf(float(maintenance.get("paste_quality",1.0)),0.0,1.0)
 var dust_penalty: float = dust_level * 0.12
 var paste_penalty: float = (1.0 - paste_quality) * 15.0
 var estimated_cpu_temp: float = 42.0 + float(cpu_watts) * 0.18 + float(cpu_thermal_overload) * 0.20 - cooler_bonus - float(airflow_bonus) * 0.42 + dust_penalty + paste_penalty + (100.0 - cpu_health) * 0.06 + fan_curve_temp_adjustment
 var estimated_gpu_temp: float = 43.0 + float(gpu_watts) * 0.11 - float(airflow_bonus) * 0.72 + dust_penalty + (100.0 - gpu_health) * 0.05 + fan_curve_temp_adjustment
 var cpu_overclock_risk: bool = cpu_overclock > 10.0
 var gpu_overclock_risk: bool = gpu_overclock > 14.0
 var overclock_unstable: bool = cpu_overclock_risk or gpu_overclock_risk or estimated_cpu_temp > 95.0 or estimated_gpu_temp > 92.0
 if overclock_unstable:
  gaming = int(float(gaming) * 0.82)
  productivity = int(float(productivity) * 0.88)
 var cpu_throttle: float = clampf((estimated_cpu_temp - 85.0) / 40.0,0.0,0.3)
 var gpu_throttle: float = clampf((estimated_gpu_temp - 85.0) / 35.0,0.0,0.3)
 gaming = int(float(gaming) * (1.0 - gpu_throttle * 0.75 - cpu_throttle * 0.25))
 productivity = int(float(productivity) * (1.0 - cpu_throttle))
 overall = int(float(gaming) * 0.65 + float(productivity) * 0.35)
 fps = int(gaming / 75.0)
 var fault_details: Array[String] = []
 if cpu_overclock_risk:
  fault_details.append("CPU overclock: частота повышена слишком сильно — возможна нестабильность")
 if gpu_overclock_risk:
  fault_details.append("GPU overclock: слишком высокий разгон видеокарты — снизь частоту")
 if overclock_unstable and not cpu_overclock_risk and not gpu_overclock_risk:
  fault_details.append("Overclock stability: температура под нагрузкой слишком высокая — усили охлаждение")
 if psu_capacity > 0 and psu_load_percent > 85.0:
  fault_details.append("PSU load: блок питания загружен на %.0f%% — проверь запас мощности" % psu_load_percent)
 if not cpu.is_empty() and cpu_health < 70.0:
  fault_details.append("CPU: деградация вычислительного ресурса")
 if not gpu.is_empty() and gpu_health < 70.0:
  fault_details.append("GPU: износ графического ядра, возможны артефакты")
 if not _component_array_for_diagnostics(storage_value).is_empty() and storage_health < 70.0:
  fault_details.append("Накопитель: износ памяти, риск ошибок чтения")
 if dust_level >= 35.0:
  fault_details.append("Охлаждение: требуется очистка от пыли")
 if paste_quality <= 0.5 and not cpu.is_empty():
  fault_details.append("CPU: низкая эффективность термопасты")
 if not cpu.is_empty() and cooler.is_empty():
  fault_details.append("CPU cooling: кулер не установлен — установи совместимый кулер")
 elif not cpu.is_empty() and cpu_watts > cooler_capacity:
  fault_details.append("CPU cooling: кулер слабее TDP процессора — выбери модель с запасом по ваттам")
 if fan_count == 0 and cpu_watts + gpu_watts >= 250:
  fault_details.append("Airflow: корпусные вентиляторы не установлены — добавь вентиляторы на вдув и выдув")
 elif total_airflow_cfm < 100.0 and cpu_watts + gpu_watts >= 350:
  fault_details.append("Airflow: суммарный поток ниже 100 CFM — установи более производительные вентиляторы или добавь второй/третий")
 if estimated_cpu_temp >= 80.0:
  fault_details.append("CPU temperature: высокая температура — проверь прижим кулера, термопасту и пыль")
 if estimated_gpu_temp >= 80.0:
  fault_details.append("GPU temperature: высокая температура — улучши приток воздуха к видеокарте")
 if maxf(cpu_throttle,gpu_throttle) > 0.0:
  fault_details.append("Thermal throttling: производительность снижена — устрани перегрев CPU/GPU и проверь воздушный поток")
 return {
  "gaming":gaming,
  "profile":profile_key,
  "profile_name":profile_names[profile_key],
  "cpu_load_percent":int(round(cpu_load_factor * 100.0)),
  "gpu_load_percent":int(round(gpu_load_factor * 100.0)),
  "productivity":productivity,
  "overall":overall,
  "estimated_fps_1080p":fps,
  "estimated_fps_1440p":int(fps * 0.68),
  "estimated_fps_4k":int(fps * 0.42),
  "estimated_power_watts":estimated_power,
  "cpu_overclock_percent":cpu_overclock,
  "gpu_overclock_percent":gpu_overclock,
  "overclock_stable":not overclock_unstable,
  "overclock_stability":"СТАБИЛЬНО" if not overclock_unstable else "НЕСТАБИЛЬНО",
  "wall_power_watts":wall_power,
  "psu_capacity_watts":psu_capacity,
  "psu_load_percent":psu_load_percent,
  "psu_headroom_watts":psu_headroom,
  "monthly_energy_cost":monthly_energy_cost,
  "estimated_cpu_temp":clampi(int(round(estimated_cpu_temp)),35,105),
  "estimated_gpu_temp":clampi(int(round(estimated_gpu_temp)),35,100),
  "dust_level":dust_level,
  "cpu_health":cpu_health,
  "gpu_health":gpu_health,
  "storage_health":storage_health,
  "storage_capacity_gb":int(storage_metrics.capacity_gb),
  "storage_read_mbps":int(storage_metrics.read_mbps),
  "storage_write_mbps":int(storage_metrics.write_mbps),
  "storage_devices":int(storage_metrics.devices),
  "bios_memory_profile":memory_profile,
  "memory_rated_speed_mhz":rated_memory_speed,
  "memory_effective_speed_mhz":effective_memory_speed,
  "bios_fan_profile":fan_profile,
  "fan_curve_temp_adjustment":fan_curve_temp_adjustment,
  "damaged_components":_damaged_components(health,build),
  "fault_details":fault_details,
  "paste_quality":paste_quality,
  "thermal_throttle_percent":int(round(maxf(cpu_throttle,gpu_throttle) * 100.0)),
  "cooler_capacity_watts":cooler_capacity,
  "case_fan_count":fan_count,
  "case_airflow_cfm":total_airflow_cfm,
  "airflow_bonus":airflow_bonus,
  "grade":"S" if overall >= 18000 else "A" if overall >= 11000 else "B" if overall >= 6500 else "C" if overall > 0 else "—"
 }

func _component_dictionary(value: Variant) -> Dictionary:
 return value if value is Dictionary else {}

func _component_array_for_diagnostics(value: Variant) -> Array:
 if value is Array:
  return value
 if value is Dictionary and not value.is_empty():
  return [value]
 return []

func _storage_metrics(storage_value: Variant) -> Dictionary:
 var capacity_gb := 0
 var read_mbps := 0
 var write_mbps := 0
 var devices := 0
 for drive in _component_array_for_diagnostics(storage_value):
  if not (drive is Dictionary):
   continue
  var catalog_drive: Dictionary = Catalog.get_item(str(drive.get("id","")))
  capacity_gb += int(drive.get("capacity_gb",catalog_drive.get("capacity_gb",0)))
  read_mbps = maxi(read_mbps,int(drive.get("read_mbps",catalog_drive.get("read_mbps",0))))
  write_mbps = maxi(write_mbps,int(drive.get("write_mbps",catalog_drive.get("write_mbps",0))))
  devices += 1
 return {"capacity_gb":capacity_gb,"read_mbps":read_mbps,"write_mbps":write_mbps,"devices":devices}

func _damaged_components(health: Dictionary, build: Dictionary) -> Array[String]:
 var damaged: Array[String] = []
 for category in ["cpu","gpu","storage"]:
  var installed = build.get(category,{})
  var has_component := false
  if installed is Dictionary:
   has_component = not installed.is_empty()
  elif installed is Array:
   for item in installed:
    if item is Dictionary and not item.is_empty():
     has_component = true
     break
  if has_component and float(health.get(category,100.0)) < 70.0:
   damaged.append(category)
 return damaged

func _fan_count(fan_data: Variant) -> int:
 if fan_data is Array:
  return fan_data.size()
 if fan_data is Dictionary:
  return 0 if fan_data.is_empty() else 1
 return 0

func _fan_airflow_cfm(fan_data: Variant) -> float:
 var total := 0.0
 if fan_data is Dictionary:
  if not fan_data.is_empty():
   total = float(fan_data.get("airflow_cfm",58.0))
 elif fan_data is Array:
  for fan_item in fan_data:
   if fan_item is Dictionary:
    total += float(fan_item.get("airflow_cfm",58.0))
 return total
