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
 {"id":"chair_basic","name":"Кресло мастера","brand":"Workshop","category":"furniture","price":120},
 {"id":"cpu_i7_14700k","name":"Intel Core i7-14700K","brand":"Intel","category":"cpu","socket":"LGA1700","ram":"DDR5","tdp":125,"price":410,"performance":14800},
 {"id":"cpu_r5_7600","name":"AMD Ryzen 5 7600","brand":"AMD","category":"cpu","socket":"AM5","ram":"DDR5","tdp":65,"price":210,"performance":9400},
 {"id":"cpu_r9_7950x","name":"AMD Ryzen 9 7950X","brand":"AMD","category":"cpu","socket":"AM5","ram":"DDR5","tdp":170,"price":560,"performance":18800},
 {"id":"mb_z790_edge","name":"MSI MPG Z790 EDGE WIFI","brand":"MSI","category":"motherboard","socket":"LGA1700","ram":"DDR5","form":"ATX","price":290},
 {"id":"mb_x670e_hero","name":"ASUS ROG Crosshair X670E Hero","brand":"ASUS","category":"motherboard","socket":"AM5","ram":"DDR5","form":"ATX","price":620},
 {"id":"mb_b760_ds3h","name":"Gigabyte B760M DS3H DDR4","brand":"Gigabyte","category":"motherboard","socket":"LGA1700","ram":"DDR4","form":"mATX","price":105},
 {"id":"gpu_rtx4080s","name":"MSI GeForce RTX 4080 SUPER Gaming X Slim","brand":"NVIDIA / MSI","category":"gpu","length":322,"tdp":320,"price":1050,"performance":20500},
 {"id":"gpu_rtx4090","name":"ASUS TUF Gaming GeForce RTX 4090","brand":"NVIDIA / ASUS","category":"gpu","length":348,"tdp":450,"price":1850,"performance":28500},
 {"id":"gpu_rx7900xtx","name":"Sapphire Nitro+ Radeon RX 7900 XTX","brand":"AMD / Sapphire","category":"gpu","length":320,"tdp":355,"price":980,"performance":22000},
 {"id":"gpu_rx7600","name":"PowerColor Fighter Radeon RX 7600","brand":"AMD / PowerColor","category":"gpu","length":200,"tdp":165,"price":255,"performance":6800},
 {"id":"ram_32_ddr4","name":"Corsair Vengeance LPX 32GB DDR4-3200","brand":"Corsair","category":"ram","ram":"DDR4","price":68,"performance":1250},
 {"id":"ram_64_ddr5","name":"G.Skill Trident Z5 Neo 64GB DDR5-6000","brand":"G.Skill","category":"ram","ram":"DDR5","price":210,"performance":2100},
 {"id":"ssd_500gb","name":"Crucial P3 Plus 500GB NVMe","brand":"Crucial","category":"storage","price":48,"performance":850},
 {"id":"ssd_4tb","name":"Samsung 990 PRO 4TB NVMe","brand":"Samsung","category":"storage","price":360,"performance":2200},
 {"id":"hdd_4tb","name":"Seagate BarraCuda 4TB HDD","brand":"Seagate","category":"storage","price":105,"performance":450},
 {"id":"psu_750","name":"Seasonic Focus GX-750 750W","brand":"Seasonic","category":"psu","wattage":750,"price":125},
 {"id":"psu_1000","name":"Corsair RM1000x 1000W","brand":"Corsair","category":"psu","wattage":1000,"price":205},
 {"id":"case_h7flow","name":"NZXT H7 Flow","brand":"NZXT","category":"case","max_gpu":400,"form":"ATX","price":145},
 {"id":"case_meshify2","name":"Fractal Design Meshify 2","brand":"Fractal Design","category":"case","max_gpu":467,"form":"ATX","price":175},
 {"id":"cooler_nh_d15","name":"Noctua NH-D15 chromax.black","brand":"Noctua","category":"cooler","price":115},
 {"id":"aio_360","name":"NZXT Kraken 360 RGB","brand":"NZXT","category":"cooler","price":235},
 {"id":"fan_p12","name":"Arctic P12 PWM PST 120mm","brand":"Arctic","category":"fan","price":12},
 {"id":"fan_ll120","name":"Corsair LL120 RGB 120mm","brand":"Corsair","category":"fan","price":29},
 {"id":"monitor_aw3423","name":"Alienware AW3423DWF 34-inch OLED","brand":"Dell Alienware","category":"monitor","price":920},
 {"id":"monitor_lg27","name":"LG UltraGear 27GR83Q-B 27-inch","brand":"LG","category":"monitor","price":390},
 {"id":"keyboard_huntsman","name":"Razer Huntsman V2","brand":"Razer","category":"keyboard","price":180},
 {"id":"mouse_g502","name":"Logitech G502 X Lightspeed","brand":"Logitech","category":"mouse","price":145},
 {"id":"desk_rgb","name":"Стол с RGB-подсветкой","brand":"Workshop","category":"furniture","price":320},
 {"id":"chair_pro","name":"Эргономичное кресло Pro","brand":"Workshop","category":"furniture","price":280}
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
