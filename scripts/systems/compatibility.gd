extends Node
func validate(build: Dictionary) -> Dictionary:
 var errors: Array[String] = []
 var warnings: Array[String] = []
 var cpu: Dictionary = _component_dictionary(build.get("cpu",{}))
 var board: Dictionary = _component_dictionary(build.get("motherboard",{}))
 var gpu: Dictionary = _component_dictionary(build.get("gpu",{}))
 var ram_value = build.get("ram",{})
 var ram_items: Array = _as_component_array(ram_value)
 var case_item: Dictionary = _component_dictionary(build.get("case",{}))
 var psu: Dictionary = _component_dictionary(build.get("psu",{}))
 for component_key in ["cpu","motherboard","gpu","case","psu","cooler"]:
  var raw_component = build.get(component_key,{})
  if raw_component != null and not (raw_component is Dictionary):
   if not (raw_component is String and raw_component.is_empty()):
    errors.append("Некорректная запись компонента: " + component_key.to_upper())
 if cpu.is_empty(): errors.append("Не установлен процессор")
 if board.is_empty(): errors.append("Не установлена материнская плата")
 if case_item.is_empty(): errors.append("Не выбран корпус")
 if ram_items.is_empty(): errors.append("Не установлена оперативная память")
 if psu.is_empty(): errors.append("Не установлен блок питания")
 var installed_memory_gb := 0
 var installed_memory_speed_mhz := 0
 for ram_item in ram_items:
  if ram_item is Dictionary:
   installed_memory_gb += int(ram_item.get("capacity_gb",0))
   installed_memory_speed_mhz = maxi(installed_memory_speed_mhz,int(ram_item.get("speed_mhz",0)))
 if not board.is_empty():
  var maximum_memory_gb := int(board.get("max_memory_gb",128))
  var maximum_memory_speed := int(board.get("max_memory_speed_mhz",8000))
  if installed_memory_gb > maximum_memory_gb:
   errors.append("Слишком большой объём RAM: установлено %d ГБ, плата поддерживает до %d ГБ" % [installed_memory_gb,maximum_memory_gb])
  if installed_memory_speed_mhz > maximum_memory_speed:
   warnings.append("Частота RAM %d МГц выше паспортного лимита платы %d МГц — память может работать на сниженной частоте" % [installed_memory_speed_mhz,maximum_memory_speed])
 var storage_items: Array = _as_component_array(build.get("storage",[]))
 if storage_items.is_empty():
  errors.append("Не установлен накопитель")
 if not cpu.is_empty() and not board.is_empty():
  if cpu.get("socket","") != board.get("socket",""):
   errors.append("Сокет процессора не подходит к материнской плате")
  if cpu.get("ram","") != "" and board.get("ram","") != "" and cpu.get("ram") != board.get("ram"):
   errors.append("Контроллер памяти процессора не поддерживает тип RAM платы")
 if not board.is_empty():
  var max_ram_slots := int(board.get("ram_slots",4))
  if ram_items.size() > max_ram_slots:
   errors.append("Слишком много модулей RAM: доступно слотов %d" % max_ram_slots)
  for ram_item in ram_items:
   if ram_item is Dictionary and ram_item.get("ram","") != board.get("ram",""):
    errors.append("Тип памяти не поддерживается материнской платой")
 for storage_item in storage_items:
  if not (storage_item is Dictionary):
   errors.append("Некорректная запись накопителя")
  elif str(storage_item.get("category","storage")) != "storage":
   errors.append("В слот накопителя установлен неподходящий компонент")
 errors.append_array(storage_slot_errors(board,storage_items))
 if not gpu.is_empty() and not board.is_empty():
  var gpu_interface := str(gpu.get("interface","PCIe x16"))
  if gpu_interface != "PCIe x16":
   errors.append("Видеокарта требует неподдерживаемый интерфейс PCIe")
  if int(board.get("pcie_x16_slots",1)) < 1:
   errors.append("На материнской плате нет свободного слота PCIe x16 для видеокарты")
 if not cpu.is_empty() and not board.is_empty() and not psu.is_empty():
  var cpu_eps_required := int(cpu.get("cpu_eps_8pin_required",1))
  var board_eps_slots := int(board.get("cpu_eps_8pin_slots",1))
  var psu_eps_count := int(psu.get("cpu_eps_8pin_count",1))
  if board_eps_slots < cpu_eps_required:
   errors.append("Материнская плата имеет недостаточно разъёмов CPU EPS: требуется %d, доступно %d" % [cpu_eps_required,board_eps_slots])
  if psu_eps_count < cpu_eps_required:
   errors.append("БП имеет недостаточно кабелей CPU EPS 8-pin: требуется %d, доступно %d" % [cpu_eps_required,psu_eps_count])
 if not gpu.is_empty() and not psu.is_empty():
  var gpu_power_8pin := int(gpu.get("power_8pin",1 if int(gpu.get("tdp",0)) <= 180 else 2 if int(gpu.get("tdp",0)) <= 300 else 3))
  var gpu_needs_12vhpwr := bool(gpu.get("power_12vhpwr",false))
  var psu_8pin_count := int(psu.get("pcie_8pin_count",2 if int(psu.get("wattage",0)) < 750 else 4 if int(psu.get("wattage",0)) < 1000 else 6))
  var psu_native_12vhpwr := bool(psu.get("native_12vhpwr",false))
  if gpu_needs_12vhpwr and psu_native_12vhpwr:
   pass
  elif psu_8pin_count < gpu_power_8pin:
   errors.append("Недостаточно PCIe-разъёмов питания GPU: требуется %d, доступно %d" % [gpu_power_8pin,psu_8pin_count])
  elif gpu_needs_12vhpwr:
   warnings.append("Видеокарта с 12VHPWR подключается через переходник от %d PCIe 8-pin кабелей" % gpu_power_8pin)
 if not gpu.is_empty() and not case_item.is_empty() and int(gpu.get("length",0)) > int(case_item.get("max_gpu",0)):
  errors.append("Видеокарта не помещается в корпус")
 if not board.is_empty() and not case_item.is_empty():
  var board_form := str(board.get("form","ATX"))
  var case_form := str(case_item.get("form","ATX"))
  if case_form == "mATX" and board_form == "ATX":
   errors.append("Материнская плата ATX не помещается в корпус mATX")
 var cooler: Dictionary = _component_dictionary(build.get("cooler",{}))
 if not cpu.is_empty():
  if cooler.is_empty() and int(cpu.get("tdp",0)) >= 125:
   warnings.append("Для этого процессора рекомендуется мощное охлаждение")
  elif not cooler.is_empty() and int(cooler.get("max_tdp",0)) > 0 and int(cpu.get("tdp",0)) > int(cooler.get("max_tdp",0)):
   errors.append("Кулер не рассчитан на теплопакет процессора")
 if not cooler.is_empty() and not case_item.is_empty():
  var cooler_type := str(cooler.get("cooler_type","air"))
  if cooler_type == "aio":
   var radiator_size := int(cooler.get("radiator_mm",360))
   var case_radiator_limit := int(case_item.get("max_radiator_mm",360))
   if radiator_size > case_radiator_limit:
    errors.append("Радиатор СЖО %d мм не поддерживается корпусом (максимум %d мм)" % [radiator_size,case_radiator_limit])
  else:
   var cooler_height := int(cooler.get("height_mm",160))
   var case_height_limit := int(case_item.get("max_air_cooler_height_mm",170))
   if cooler_height > case_height_limit:
    errors.append("Высота кулера %d мм превышает лимит корпуса %d мм" % [cooler_height,case_height_limit])
 var required_watts := int(cpu.get("tdp",65)) + int(gpu.get("tdp",0)) + 250
 var psu_capacity := int(psu.get("wattage",0))
 var psu_load_percent: float = float(required_watts) / float(psu_capacity) * 100.0 if psu_capacity > 0 else 0.0
 var psu_headroom := psu_capacity - required_watts
 if not psu.is_empty() and psu_capacity < required_watts:
  errors.append("Недостаточная мощность БП: нужно около %d Вт" % required_watts)
 elif psu_capacity > 0 and psu_load_percent > 85.0:
  warnings.append("БП загружен на %.0f%% — рекомендуется запас мощности для пиковых нагрузок" % psu_load_percent)
 return {"compatible":errors.is_empty(),"errors":errors,"warnings":warnings,"recommended_watts":required_watts,"psu_capacity_watts":psu_capacity,"psu_load_percent":psu_load_percent,"psu_headroom_watts":psu_headroom,"memory_capacity_gb":installed_memory_gb,"memory_speed_mhz":installed_memory_speed_mhz,"gpu_power_8pin_required":int(gpu.get("power_8pin",0)),"gpu_power_12vhpwr":bool(gpu.get("power_12vhpwr",false)),"psu_pcie_8pin_count":int(psu.get("pcie_8pin_count",0)),"psu_native_12vhpwr":bool(psu.get("native_12vhpwr",false)),"cpu_eps_8pin_required":int(cpu.get("cpu_eps_8pin_required",0)),"board_cpu_eps_8pin_slots":int(board.get("cpu_eps_8pin_slots",0)),"psu_cpu_eps_8pin_count":int(psu.get("cpu_eps_8pin_count",0))}
func preview_item(build: Dictionary, item: Dictionary) -> Dictionary:
 var category := str(item.get("category",""))
 var supported_categories := ["cpu","motherboard","gpu","ram","storage","psu","case","cooler","fan"]
 if not supported_categories.has(category):
  return {"applicable":false,"compatible":true,"errors":[],"warnings":[]}
 var candidate := build.duplicate(true)
 if category in ["ram","storage","fan"]:
  var installed_parts := _as_component_array(candidate.get(category,{}))
  installed_parts.append(item.duplicate(true))
  candidate[category] = installed_parts
 else:
  candidate[category] = item.duplicate(true)
 var result: Dictionary = validate(candidate)
 result["applicable"] = true
 return result

func storage_slot_summary(board: Dictionary, storage_value: Variant) -> String:
 var nvme_count := 0
 var sata_count := 0
 for drive in _as_component_array(storage_value):
  if not (drive is Dictionary):
   continue
  var drive_interface := str(drive.get("interface",""))
  if drive_interface.is_empty():
   drive_interface = "SATA" if str(drive.get("id","")).begins_with("hdd") else "NVMe"
  if drive_interface == "NVMe":
   nvme_count += 1
  elif drive_interface == "SATA":
   sata_count += 1
 return "M.2 %d/%d • SATA %d/%d" % [nvme_count,int(board.get("m2_slots",2)),sata_count,int(board.get("sata_ports",4))]

func storage_slot_errors(board: Dictionary, storage_value: Variant) -> Array[String]:
 var errors: Array[String] = []
 if board.is_empty():
  return errors
 var nvme_count := 0
 var sata_count := 0
 var drives := _as_component_array(storage_value)
 for drive in drives:
  if not (drive is Dictionary):
   errors.append("Некорректная запись накопителя")
   continue
  var drive_interface := str(drive.get("interface",""))
  if drive_interface.is_empty():
   drive_interface = "SATA" if str(drive.get("id","")).begins_with("hdd") else "NVMe"
  if drive_interface == "NVMe":
   nvme_count += 1
  elif drive_interface == "SATA":
   sata_count += 1
  else:
   errors.append("Неизвестный интерфейс накопителя: " + drive_interface)
 if nvme_count > int(board.get("m2_slots",2)):
  errors.append("Недостаточно слотов M.2: нужно %d, доступно %d" % [nvme_count,int(board.get("m2_slots",2))])
 if sata_count > int(board.get("sata_ports",4)):
  errors.append("Недостаточно портов SATA: нужно %d, доступно %d" % [sata_count,int(board.get("sata_ports",4))])
 return errors

func _component_dictionary(value: Variant) -> Dictionary:
 return value if value is Dictionary else {}

func _as_component_array(value: Variant) -> Array:
 if value is Array:
  return value
 if value is Dictionary and not value.is_empty():
  return [value]
 return []

func estimate_power(build: Dictionary) -> int:
 var cpu := _component_dictionary(build.get("cpu",{}))
 var gpu := _component_dictionary(build.get("gpu",{}))
 return 250 + int(cpu.get("tdp",0)) + int(gpu.get("tdp",0))
