extends Node
const ITEMS := [
 {"id":"cpu_i5_12400f","name":"Intel Core i5-12400F","brand":"Intel","category":"cpu","socket":"LGA1700","ram":"DDR4","tdp":65,"price":145,"performance":6200},
 {"id":"cpu_r5_5600","name":"AMD Ryzen 5 5600","brand":"AMD","category":"cpu","socket":"AM4","ram":"DDR4","tdp":65,"price":125,"performance":5900},
 {"id":"cpu_r7_7800x3d","name":"AMD Ryzen 7 7800X3D","brand":"AMD","category":"cpu","socket":"AM5","ram":"DDR5","tdp":120,"price":360,"performance":11200},
 {"id":"mb_b660_d4","name":"MSI PRO B660M-A DDR4","brand":"MSI","category":"motherboard","socket":"LGA1700","ram":"DDR4","form":"mATX","price":115},
 {"id":"mb_b550","name":"ASUS TUF Gaming B550-PLUS","brand":"ASUS","category":"motherboard","socket":"AM4","ram":"DDR4","form":"ATX","price":135},
 {"id":"mb_b650","name":"Gigabyte B650 AORUS ELITE AX","brand":"Gigabyte","category":"motherboard","socket":"AM5","ram":"DDR5","form":"ATX","price":205},
 {"id":"gpu_rtx4060","name":"MSI GeForce RTX 4060 Ventus 2X","brand":"NVIDIA / MSI","category":"gpu","length":199,"tdp":115,"price":310,"performance":7600},
 {"id":"gpu_rtx4070s","name":"ASUS Dual GeForce RTX 4070 SUPER","brand":"NVIDIA / ASUS","category":"gpu","length":267,"tdp":220,"price":620,"performance":13200},
 {"id":"gpu_rx7800xt","name":"Sapphire Pulse Radeon RX 7800 XT","brand":"AMD / Sapphire","category":"gpu","length":280,"tdp":263,"price":520,"performance":12100},
 {"id":"ram_16_ddr4","name":"Kingston Fury Beast 16GB DDR4-3200","brand":"Kingston","category":"ram","ram":"DDR4","price":42,"performance":900},
 {"id":"ram_32_ddr5","name":"Corsair Vengeance 32GB DDR5-6000","brand":"Corsair","category":"ram","ram":"DDR5","price":105,"performance":1500},
 {"id":"ssd_1tb","name":"Samsung 990 EVO 1TB NVMe","brand":"Samsung","category":"storage","price":88,"performance":1200},
 {"id":"ssd_2tb","name":"WD Black SN850X 2TB","brand":"Western Digital","category":"storage","price":155,"performance":1800},
 {"id":"psu_650","name":"Corsair RM650e 650W","brand":"Corsair","category":"psu","wattage":650,"price":95},
 {"id":"psu_850","name":"be quiet! Pure Power 12 M 850W","brand":"be quiet!","category":"psu","wattage":850,"price":145},
 {"id":"case_4000d","name":"Corsair 4000D Airflow","brand":"Corsair","category":"case","max_gpu":360,"form":"ATX","price":105},
 {"id":"case_pop","name":"Fractal Design Pop Air","brand":"Fractal Design","category":"case","max_gpu":405,"form":"ATX","price":92},
 {"id":"cooler_pa120","name":"Thermalright Peerless Assassin 120 SE","brand":"Thermalright","category":"cooler","price":38},
 {"id":"fan_af120","name":"Corsair AF120 RGB ELITE","brand":"Corsair","category":"fan","price":22},
 {"id":"monitor_g5","name":"Samsung Odyssey G5 27-inch","brand":"Samsung","category":"monitor","price":245},
 {"id":"keyboard_k70","name":"Corsair K70 RGB","brand":"Corsair","category":"keyboard","price":125},
 {"id":"mouse_viper","name":"Razer Viper V3 HyperSpeed","brand":"Razer","category":"mouse","price":75},
 {"id":"desk_basic","name":"Рабочий стол мастерской","brand":"Workshop","category":"furniture","price":180},
 {"id":"chair_basic","name":"Кресло мастера","brand":"Workshop","category":"furniture","price":120}
]
func all_items() -> Array:
 return ITEMS.duplicate(true)
func by_category(category: String) -> Array:
 var result: Array = []
 for item in ITEMS:
  if item.category == category: result.append(item.duplicate(true))
 return result
func get_item(item_id: String) -> Dictionary:
 for item in ITEMS:
  if item.id == item_id: return item.duplicate(true)
 return {}
func categories() -> Array[String]:
 return ["cpu","motherboard","gpu","ram","storage","psu","case","cooler","fan","monitor","keyboard","mouse","furniture"]
