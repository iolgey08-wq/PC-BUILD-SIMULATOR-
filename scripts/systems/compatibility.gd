extends Node
func validate(build: Dictionary) -> Dictionary:
 var errors: Array[String] = []
 var warnings: Array[String] = []
 var cpu: Dictionary = build.get("cpu", {})
 var board: Dictionary = build.get("motherboard", {})
 var gpu: Dictionary = build.get("gpu", {})
 var ram_value = build.get("ram", {})
 var ram_items: Array = _as_component_array(ram_value)
 var case_item: Dictionary = build.get("case", {})
 var psu: Dictionary = build.get("psu", {})
 if cpu.is_empty(): errors.append("Не установлен процессор")
 if board.is_empty(): errors.append("Не установлена материнская плата")
 if case_item.is_empty(): errors.append("Не выбран корпус")
 if ram_items.is_empty(): errors.append("Не установлена оперативная память")
 if psu.is_empty(): errors.append("Не установлен блок питания")
 var storage_items: Array = _as_component_array(build.get("storage",[]))
 if storage_items.is_empty():
  errors.append("Не установлен накопитель")
 if not board.is_empty() and storage_items.size() > int(board.get("storage_slots",4)):
  errors.append("Слишком много накопителей: доступно слотов %d" % int(board.get("storage_slots",4)))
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
  if storage_item is Dictionary and not str(storage_item.get("category","storage")) in ["storage"]:
   errors.append("В слот накопителя установлен неподходящий компонент")
 if not gpu.is_empty() and not case_item.is_empty() and int(gpu.get("length",0)) > int(case_item.get("max_gpu",0)):
  errors.append("Видеокарта не помещается в корпус")
 if not board.is_empty() and not case_item.is_empty():
  var board_form := str(board.get("form","ATX"))
  var case_form := str(case_item.get("form","ATX"))
  if case_form == "mATX" and board_form == "ATX":
   errors.append("Материнская плата ATX не помещается в корпус mATX")
 var cooler: Dictionary = build.get("cooler",{})
 if not cpu.is_empty():
  if cooler.is_empty() and int(cpu.get("tdp",0)) >= 125:
   warnings.append("Для этого процессора рекомендуется мощное охлаждение")
  elif not cooler.is_empty() and int(cooler.get("max_tdp",0)) > 0 and int(cpu.get("tdp",0)) > int(cooler.get("max_tdp",0)):
   errors.append("Кулер не рассчитан на теплопакет процессора")
 var required_watts := int(cpu.get("tdp",65)) + int(gpu.get("tdp",0)) + 250
 if not psu.is_empty() and int(psu.get("wattage",0)) < required_watts:
  errors.append("Недостаточная мощность БП: нужно около %d Вт" % required_watts)
 return {"compatible":errors.is_empty(),"errors":errors,"warnings":warnings,"recommended_watts":required_watts}
func _as_component_array(value: Variant) -> Array:
 if value is Array:
  return value
 if value is Dictionary and not value.is_empty():
  return [value]
 return []

func estimate_power(build: Dictionary) -> int:
 return 250 + int(build.get("cpu",{}).get("tdp",0)) + int(build.get("gpu",{}).get("tdp",0))
