extends Node
const ITEMS := [
 {"id":"cpu_i5_12400f","name":"Intel Core i5-12400F","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR4","tdp":65,"price":145,"performance":6200},
 {"id":"cpu_r5_5600","name":"AMD Ryzen 5 5600","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":65,"price":125,"performance":5900},
 {"id":"cpu_r7_7800x3d","name":"AMD Ryzen 7 7800X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":120,"price":360,"performance":11200},
 {"id":"mb_b660_d4","name":"MSI PRO B660M-A DDR4","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"LGA1700","ram":"DDR4","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":115},
 {"id":"mb_b550","name":"ASUS TUF Gaming B550-PLUS","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM4","ram":"DDR4","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":135},
 {"id":"mb_b650","name":"Gigabyte B650 AORUS ELITE AX","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":205},
 {"id":"gpu_rtx4060","name":"MSI GeForce RTX 4060 Ventus 2X","brand":"NVIDIA / MSI","category":"gpu","length":199,"tdp":115,"power_8pin":1,"power_12vhpwr":false,"price":310,"performance":7600},
 {"id":"gpu_rtx4070s","name":"ASUS Dual GeForce RTX 4070 SUPER","brand":"NVIDIA / ASUS","category":"gpu","length":267,"tdp":220,"power_8pin":2,"power_12vhpwr":false,"price":620,"performance":13200},
 {"id":"gpu_rx7800xt","name":"Sapphire Pulse Radeon RX 7800 XT","brand":"AMD / Sapphire","category":"gpu","length":280,"tdp":263,"power_8pin":2,"power_12vhpwr":false,"price":520,"performance":12100},
 {"id":"ram_16_ddr4","name":"Kingston Fury Beast 16GB DDR4-3200","brand":"Kingston","category":"ram","ram":"DDR4","capacity_gb":16,"speed_mhz":3200,"price":42,"performance":900},
 {"id":"ram_32_ddr5","name":"Corsair Vengeance 32GB DDR5-6000","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":32,"speed_mhz":6000,"price":105,"performance":1500},
 {"id":"ssd_1tb","name":"Samsung 990 EVO 1TB NVMe","brand":"Samsung","category":"storage","interface":"NVMe","capacity_gb":1000,"read_mbps":5000,"write_mbps":4200,"form_factor":"M.2 2280","price":88,"performance":1200},
 {"id":"ssd_2tb","name":"WD Black SN850X 2TB","brand":"Western Digital","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":7300,"write_mbps":6600,"form_factor":"M.2 2280","price":155,"performance":1800},
 {"id":"psu_650","name":"Corsair RM650e 650W","brand":"Corsair","category":"psu","cpu_eps_8pin_count":1,"wattage":650,"efficiency":0.87,"pcie_8pin_count":2,"native_12vhpwr":false,"price":95},
 {"id":"psu_850","name":"be quiet! Pure Power 12 M 850W","brand":"be quiet!","category":"psu","cpu_eps_8pin_count":2,"wattage":850,"efficiency":0.90,"pcie_8pin_count":4,"native_12vhpwr":true,"price":145},
 {"id":"case_4000d","name":"Corsair 4000D Airflow","brand":"Corsair","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":360,"form":"ATX","price":105},
 {"id":"case_pop","name":"Fractal Design Pop Air","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":405,"form":"ATX","price":92},
 {"id":"cooler_pa120","name":"Thermalright Peerless Assassin 120 SE","brand":"Thermalright","category":"cooler","cooler_type":"air","height_mm":157,"radiator_mm":0,"max_tdp":250,"price":38},
 {"id":"fan_af120","name":"Corsair AF120 RGB ELITE","brand":"Corsair","category":"fan","airflow_cfm":58,"price":22},
 {"id":"monitor_g5","name":"Samsung Odyssey G5 27-inch","brand":"Samsung","category":"monitor","price":245},
 {"id":"keyboard_k70","name":"Corsair K70 RGB","brand":"Corsair","category":"keyboard","price":125},
 {"id":"mouse_viper","name":"Razer Viper V3 HyperSpeed","brand":"Razer","category":"mouse","price":75},
 {"id":"desk_basic","name":"Рабочий стол мастерской","brand":"Workshop","category":"furniture","price":180},
 {"id":"chair_basic","name":"Кресло мастера","brand":"Workshop","category":"furniture","price":120},
 {"id":"cpu_i7_14700k","name":"Intel Core i7-14700K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":410,"performance":14800},
 {"id":"cpu_r5_7600","name":"AMD Ryzen 5 7600","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":210,"performance":9400},
 {"id":"cpu_r9_7950x","name":"AMD Ryzen 9 7950X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":170,"price":560,"performance":18800},
 {"id":"mb_z790_edge","name":"MSI MPG Z790 EDGE WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":290},
 {"id":"mb_x670e_hero","name":"ASUS ROG Crosshair X670E Hero","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":256,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":620},
 {"id":"mb_b760_ds3h","name":"Gigabyte B760M DS3H DDR4","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"LGA1700","ram":"DDR4","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":105},
 {"id":"gpu_rtx4080s","name":"MSI GeForce RTX 4080 SUPER Gaming X Slim","brand":"NVIDIA / MSI","category":"gpu","length":322,"tdp":320,"power_8pin":3,"power_12vhpwr":true,"price":1050,"performance":20500},
 {"id":"gpu_rtx4090","name":"ASUS TUF Gaming GeForce RTX 4090","brand":"NVIDIA / ASUS","category":"gpu","length":348,"tdp":450,"power_8pin":3,"power_12vhpwr":true,"price":1850,"performance":28500},
 {"id":"gpu_rx7900xtx","name":"Sapphire Nitro+ Radeon RX 7900 XTX","brand":"AMD / Sapphire","category":"gpu","length":320,"tdp":355,"power_8pin":3,"power_12vhpwr":false,"price":980,"performance":22000},
 {"id":"gpu_rx7600","name":"PowerColor Fighter Radeon RX 7600","brand":"AMD / PowerColor","category":"gpu","length":200,"tdp":165,"power_8pin":1,"power_12vhpwr":false,"price":255,"performance":6800},
 {"id":"ram_32_ddr4","name":"Corsair Vengeance LPX 32GB DDR4-3200","brand":"Corsair","category":"ram","ram":"DDR4","capacity_gb":32,"speed_mhz":3200,"price":68,"performance":1250},
 {"id":"ram_64_ddr5","name":"G.Skill Trident Z5 Neo 64GB DDR5-6000","brand":"G.Skill","category":"ram","ram":"DDR5","capacity_gb":64,"speed_mhz":6000,"price":210,"performance":2100},
 {"id":"ssd_500gb","name":"Crucial P3 Plus 500GB NVMe","brand":"Crucial","category":"storage","interface":"NVMe","capacity_gb":500,"read_mbps":4700,"write_mbps":1900,"form_factor":"M.2 2280","price":48,"performance":850},
 {"id":"ssd_4tb","name":"Samsung 990 PRO 4TB NVMe","brand":"Samsung","category":"storage","interface":"NVMe","capacity_gb":4000,"read_mbps":7450,"write_mbps":6900,"form_factor":"M.2 2280","price":360,"performance":2200},
 {"id":"hdd_4tb","name":"Seagate BarraCuda 4TB HDD","brand":"Seagate","category":"storage","interface":"SATA","capacity_gb":4000,"read_mbps":190,"write_mbps":190,"form_factor":"3.5-inch","price":105,"performance":450},
 {"id":"psu_750","name":"Seasonic Focus GX-750 750W","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":2,"wattage":750,"efficiency":0.90,"pcie_8pin_count":4,"native_12vhpwr":false,"price":125},
 {"id":"psu_1000","name":"Corsair RM1000x 1000W","brand":"Corsair","category":"psu","cpu_eps_8pin_count":2,"wattage":1000,"efficiency":0.90,"pcie_8pin_count":6,"native_12vhpwr":false,"price":205},
 {"id":"case_h7flow","name":"NZXT H7 Flow","brand":"NZXT","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":400,"form":"ATX","price":145},
 {"id":"case_meshify2","name":"Fractal Design Meshify 2","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":467,"form":"ATX","price":175},
 {"id":"cooler_nh_d15","name":"Noctua NH-D15 chromax.black","brand":"Noctua","category":"cooler","cooler_type":"air","height_mm":165,"radiator_mm":0,"max_tdp":250,"price":115},
 {"id":"aio_360","name":"NZXT Kraken 360 RGB","brand":"NZXT","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":300,"price":235},
 {"id":"fan_p12","name":"Arctic P12 PWM PST 120mm","brand":"Arctic","category":"fan","airflow_cfm":58,"price":12},
 {"id":"fan_ll120","name":"Corsair LL120 RGB 120mm","brand":"Corsair","category":"fan","airflow_cfm":58,"price":29},
 {"id":"monitor_aw3423","name":"Alienware AW3423DWF 34-inch OLED","brand":"Dell Alienware","category":"monitor","price":920},
 {"id":"monitor_lg27","name":"LG UltraGear 27GR83Q-B 27-inch","brand":"LG","category":"monitor","price":390},
 {"id":"keyboard_huntsman","name":"Razer Huntsman V2","brand":"Razer","category":"keyboard","price":180},
 {"id":"mouse_g502","name":"Logitech G502 X Lightspeed","brand":"Logitech","category":"mouse","price":145},
 {"id":"desk_rgb","name":"Стол с RGB-подсветкой","brand":"Workshop","category":"furniture","price":320},
 {"id":"chair_pro","name":"Эргономичное кресло Pro","brand":"Workshop","category":"furniture","price":280},
 {"id":"cpu_i5_13600kf","name":"Intel Core i5-13600KF","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":285,"performance":11200},
 {"id":"cpu_i5_13400f","name":"Intel Core i5-13400F","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR4","tdp":65,"price":195,"performance":8200},
 {"id":"cpu_r7_5800x3d","name":"AMD Ryzen 7 5800X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":105,"price":285,"performance":9800},
 {"id":"cpu_r7_7700x","name":"AMD Ryzen 7 7700X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":105,"price":295,"performance":11900},
 {"id":"mb_z690_aorus","name":"Gigabyte Z690 AORUS ELITE DDR4","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR4","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":185},
 {"id":"mb_x570_tomahawk","name":"MSI MAG X570S TOMAHAWK MAX WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM4","ram":"DDR4","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":215},
 {"id":"mb_x670e_tuf","name":"ASUS TUF Gaming X670E-PLUS WIFI","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":2,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":275},
 {"id":"gpu_rtx4070ti_s","name":"Gigabyte GeForce RTX 4070 Ti SUPER WINDFORCE","brand":"NVIDIA / Gigabyte","category":"gpu","length":261,"tdp":285,"power_8pin":3,"power_12vhpwr":true,"price":820,"performance":16800},
 {"id":"gpu_rtx3080ti","name":"EVGA GeForce RTX 3080 Ti FTW3 ULTRA","brand":"NVIDIA / EVGA","category":"gpu","length":300,"tdp":350,"power_8pin":3,"power_12vhpwr":false,"price":760,"performance":15500},
 {"id":"gpu_rx6800xt","name":"XFX Speedster MERC 319 Radeon RX 6800 XT","brand":"AMD / XFX","category":"gpu","length":340,"tdp":300,"power_8pin":2,"power_12vhpwr":false,"price":560,"performance":11900},
 {"id":"gpu_rx6700xt","name":"Sapphire Pulse Radeon RX 6700 XT","brand":"AMD / Sapphire","category":"gpu","length":260,"tdp":230,"power_8pin":2,"power_12vhpwr":false,"price":390,"performance":8900},
 {"id":"ram_16_ddr5","name":"Kingston Fury Beast 16GB DDR5-5600","brand":"Kingston","category":"ram","ram":"DDR5","capacity_gb":16,"speed_mhz":5600,"price":55,"performance":1050},
 {"id":"ram_64_ddr4","name":"G.Skill Ripjaws V 64GB DDR4-3600","brand":"G.Skill","category":"ram","ram":"DDR4","capacity_gb":64,"speed_mhz":3600,"price":145,"performance":1650},
 {"id":"ssd_2tb_990pro","name":"Samsung 990 PRO 2TB NVMe","brand":"Samsung","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":7450,"write_mbps":6900,"form_factor":"M.2 2280","price":185,"performance":1950},
 {"id":"ssd_1tb_p5","name":"Crucial P5 Plus 1TB NVMe","brand":"Crucial","category":"storage","interface":"NVMe","capacity_gb":1000,"read_mbps":6600,"write_mbps":5000,"form_factor":"M.2 2280","price":92,"performance":1350},
 {"id":"hdd_8tb_ironwolf","name":"Seagate IronWolf 8TB NAS HDD","brand":"Seagate","category":"storage","interface":"SATA","capacity_gb":8000,"read_mbps":210,"write_mbps":210,"form_factor":"3.5-inch","price":215,"performance":520},
 {"id":"psu_550","name":"be quiet! Pure Power 12 M 550W","brand":"be quiet!","category":"psu","cpu_eps_8pin_count":1,"wattage":550,"efficiency":0.87,"pcie_8pin_count":2,"native_12vhpwr":true,"price":88},
 {"id":"psu_1200","name":"Seasonic PRIME TX-1200 1200W","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":2,"wattage":1200,"efficiency":0.92,"pcie_8pin_count":6,"native_12vhpwr":false,"price":365},
 {"id":"case_o11d","name":"Lian Li O11 Dynamic EVO","brand":"Lian Li","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":426,"form":"ATX","price":185},
 {"id":"case_h5flow","name":"NZXT H5 Flow","brand":"NZXT","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":365,"form":"ATX","price":105},
 {"id":"cooler_darkrock4","name":"be quiet! Dark Rock 4","brand":"be quiet!","category":"cooler","cooler_type":"air","height_mm":159,"radiator_mm":0,"max_tdp":200,"price":82},
 {"id":"aio_h150i","name":"Corsair iCUE H150i ELITE CAPELLIX XT","brand":"Corsair","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":300,"price":260},
 {"id":"fan_f12","name":"Arctic F12 PWM PST 120mm","brand":"Arctic","category":"fan","airflow_cfm":58,"price":10},
 {"id":"monitor_pg279qm","name":"ASUS ROG Swift PG279QM 27-inch","brand":"ASUS","category":"monitor","price":690},
 {"id":"keyboard_k100","name":"Corsair K100 RGB","brand":"Corsair","category":"keyboard","price":240},
 {"id":"mouse_gpro_x","name":"Logitech G PRO X Superlight 2","brand":"Logitech","category":"mouse","price":155},
 {"id":"cpu_r7_9700x","name":"AMD Ryzen 7 9700X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":335,"performance":15800},
 {"id":"cpu_r9_9950x3d","name":"AMD Ryzen 9 9950X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":170,"price":760,"performance":25200},
 {"id":"mb_b850","name":"MSI MAG B850 TOMAHAWK MAX WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":245},
 {"id":"mb_x870","name":"Gigabyte X870 AORUS ELITE WIFI7","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":330},
 {"id":"gpu_rtx5070ti","name":"MSI GeForce RTX 5070 Ti Gaming Trio","brand":"NVIDIA / MSI","category":"gpu","length":338,"tdp":300,"power_8pin":3,"power_12vhpwr":true,"price":920,"performance":18700},
 {"id":"gpu_rtx5080","name":"ASUS TUF Gaming GeForce RTX 5080","brand":"NVIDIA / ASUS","category":"gpu","length":348,"tdp":360,"power_8pin":3,"power_12vhpwr":true,"price":1450,"performance":26300},
 {"id":"gpu_rx9070xt","name":"Sapphire Nitro+ Radeon RX 9070 XT","brand":"AMD / Sapphire","category":"gpu","length":330,"tdp":304,"power_8pin":3,"power_12vhpwr":false,"price":820,"performance":18100},
 {"id":"ram_48_ddr5","name":"Corsair Vengeance 48GB DDR5-7200","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":48,"speed_mhz":7200,"price":155,"performance":1850},
 {"id":"ssd_sata_2tb","name":"Samsung 870 EVO 2TB SATA SSD","brand":"Samsung","category":"storage","interface":"SATA","capacity_gb":2000,"read_mbps":560,"write_mbps":530,"form_factor":"2.5-inch","price":175,"performance":900},
 {"id":"psu_1300","name":"be quiet! Dark Power Pro 13 1300W","brand":"be quiet!","category":"psu","cpu_eps_8pin_count":2,"wattage":1300,"efficiency":0.94,"pcie_8pin_count":6,"native_12vhpwr":true,"price":430},
 {"id":"aio_240","name":"Arctic Liquid Freezer III 240","brand":"Arctic","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":240,"max_tdp":250,"price":105},
 {"id":"fan_t30","name":"Phanteks T30-120 Premium Fan","brand":"Phanteks","category":"fan","airflow_cfm":100,"price":32},
 {"id":"cpu_i3_14100f","name":"Intel Core i3-14100F","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":58,"price":125,"performance":6900},
 {"id":"cpu_i5_14500","name":"Intel Core i5-14500","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":65,"price":235,"performance":10100},
 {"id":"cpu_i7_14700kf","name":"Intel Core i7-14700KF","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":385,"performance":15100},
 {"id":"cpu_i9_14900ks","name":"Intel Core i9-14900KS","brand":"Intel","category":"cpu","cpu_eps_8pin_required":2,"socket":"LGA1700","ram":"DDR5","tdp":150,"price":690,"performance":20500},
 {"id":"cpu_r5_8500g","name":"AMD Ryzen 5 8500G","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":165,"performance":8700},
 {"id":"cpu_r5_9600x","name":"AMD Ryzen 5 9600X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":255,"performance":13300},
 {"id":"cpu_r9_9900x","name":"AMD Ryzen 9 9900X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":120,"price":465,"performance":19400},
 {"id":"mb_z790_aorus_master","name":"Gigabyte Z790 AORUS MASTER X","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","m2_slots":5,"sata_ports":6,"max_memory_gb":256,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":520},
 {"id":"mb_b760_tomahawk","name":"MSI MAG B760 TOMAHAWK WIFI DDR5","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","m2_slots":3,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":205},
 {"id":"mb_b760m_mortar","name":"MSI MAG B760M MORTAR WIFI DDR4","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"LGA1700","ram":"DDR4","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":165},
 {"id":"mb_a620m","name":"ASRock A620M Pro RS WiFi","brand":"ASRock","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"AM5","ram":"DDR5","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":125},
 {"id":"mb_b650e_strix","name":"ASUS ROG STRIX B650E-F GAMING WIFI","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":3,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":285},
 {"id":"mb_x870e_taichi","name":"ASRock X870E Taichi","brand":"ASRock","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":5,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":480},
 {"id":"gpu_rtx5060ti","name":"Gigabyte GeForce RTX 5060 Ti Gaming OC","brand":"NVIDIA / Gigabyte","category":"gpu","length":281,"tdp":180,"power_8pin":1,"power_12vhpwr":false,"price":520,"performance":12600},
 {"id":"gpu_rtx5070","name":"MSI GeForce RTX 5070 Shadow 2X","brand":"NVIDIA / MSI","category":"gpu","length":262,"tdp":250,"power_8pin":2,"power_12vhpwr":false,"price":690,"performance":15800},
 {"id":"gpu_rtx5090","name":"MSI GeForce RTX 5090 Suprim SOC","brand":"NVIDIA / MSI","category":"gpu","length":359,"tdp":575,"power_8pin":3,"power_12vhpwr":true,"price":2850,"performance":36000},
 {"id":"gpu_rx9060xt","name":"PowerColor Hellhound Radeon RX 9060 XT","brand":"AMD / PowerColor","category":"gpu","length":300,"tdp":160,"power_8pin":1,"power_12vhpwr":false,"price":390,"performance":11600},
 {"id":"gpu_rx9070","name":"XFX Swift Radeon RX 9070","brand":"AMD / XFX","category":"gpu","length":320,"tdp":220,"power_8pin":2,"power_12vhpwr":false,"price":650,"performance":15700},
 {"id":"gpu_rx7900gre","name":"Sapphire Pulse Radeon RX 7900 GRE","brand":"AMD / Sapphire","category":"gpu","length":320,"tdp":260,"power_8pin":2,"power_12vhpwr":false,"price":610,"performance":14500},
 {"id":"ram_32_ddr5_6400","name":"G.Skill Flare X5 32GB DDR5-6400","brand":"G.Skill","category":"ram","ram":"DDR5","capacity_gb":32,"speed_mhz":6400,"price":125,"performance":1650},
 {"id":"ram_96_ddr5","name":"Kingston Fury Beast 96GB DDR5-6000","brand":"Kingston","category":"ram","ram":"DDR5","capacity_gb":96,"speed_mhz":6000,"price":285,"performance":2400},
 {"id":"ram_128_ddr5","name":"Corsair Vengeance 128GB DDR5-5600","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":128,"speed_mhz":5600,"price":390,"performance":2550},
 {"id":"ram_16_ddr4_3600","name":"Patriot Viper Steel 16GB DDR4-3600","brand":"Patriot","category":"ram","ram":"DDR4","capacity_gb":16,"speed_mhz":3600,"price":48,"performance":980},
 {"id":"ssd_4tb_990evo","name":"Samsung 990 EVO Plus 4TB NVMe","brand":"Samsung","category":"storage","interface":"NVMe","capacity_gb":4000,"read_mbps":7250,"write_mbps":6300,"form_factor":"M.2 2280","price":310,"performance":2050},
 {"id":"ssd_2tb_p44","name":"Solidigm P44 Pro 2TB NVMe","brand":"Solidigm","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":7000,"write_mbps":6500,"form_factor":"M.2 2280","price":195,"performance":2050},
 {"id":"ssd_1tb_t500","name":"Crucial T500 1TB NVMe","brand":"Crucial","category":"storage","interface":"NVMe","capacity_gb":1000,"read_mbps":7300,"write_mbps":6800,"form_factor":"M.2 2280","price":105,"performance":1500},
 {"id":"hdd_12tb_ironwolf","name":"Seagate IronWolf 12TB NAS HDD","brand":"Seagate","category":"storage","interface":"SATA","capacity_gb":12000,"read_mbps":210,"write_mbps":210,"form_factor":"3.5-inch","price":295,"performance":610},
 {"id":"psu_1600","name":"Corsair AX1600i 1600W","brand":"Corsair","category":"psu","cpu_eps_8pin_count":2,"wattage":1600,"efficiency":0.94,"pcie_8pin_count":6,"native_12vhpwr":false,"price":620},
 {"id":"psu_1000_atx31","name":"MSI MPG A1000G PCIE5 1000W","brand":"MSI","category":"psu","cpu_eps_8pin_count":2,"wattage":1000,"efficiency":0.92,"pcie_8pin_count":6,"native_12vhpwr":true,"price":220},
 {"id":"psu_750_focus","name":"Seasonic Focus GX-750 ATX 3.0","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":2,"wattage":750,"efficiency":0.92,"pcie_8pin_count":4,"native_12vhpwr":true,"price":145},
 {"id":"case_fractal_north","name":"Fractal Design North XL","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":413,"form":"ATX","price":205},
 {"id":"case_lancool3","name":"Lian Li LANCOOL III RGB","brand":"Lian Li","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":435,"form":"ATX","price":175},
 {"id":"case_phanteks_nv7","name":"Phanteks NV7","brand":"Phanteks","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":450,"form":"ATX","price":220},
 {"id":"cooler_nh_u12a","name":"Noctua NH-U12A chromax.black","brand":"Noctua","category":"cooler","cooler_type":"air","height_mm":158,"radiator_mm":0,"max_tdp":180,"price":125},
 {"id":"cooler_assassin4","name":"DeepCool Assassin IV","brand":"DeepCool","category":"cooler","cooler_type":"air","height_mm":164,"radiator_mm":0,"max_tdp":280,"price":100},
 {"id":"aio_420","name":"Arctic Liquid Freezer III 420","brand":"Arctic","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":420,"max_tdp":350,"price":155},
 {"id":"fan_tl_c12","name":"Thermalright TL-C12C-S ARGB 120mm","brand":"Thermalright","category":"fan","airflow_cfm":58,"price":9},
 {"id":"fan_bequiet_silentwings","name":"be quiet! Silent Wings 4 140mm","brand":"be quiet!","category":"fan","airflow_cfm":80,"price":28},
 {"id":"fan_lianli_sl","name":"Lian Li UNI FAN SL-INF 120","brand":"Lian Li","category":"fan","airflow_cfm":58,"price":32},
 {"id":"monitor_pg32ucdm","name":"ASUS ROG Swift OLED PG32UCDM 32-inch","brand":"ASUS","category":"monitor","price":1350},
 {"id":"monitor_odyssey_g8","name":"Samsung Odyssey OLED G8 34-inch","brand":"Samsung","category":"monitor","price":980},
 {"id":"keyboard_g915","name":"Logitech G915 LIGHTSPEED","brand":"Logitech","category":"keyboard","price":210},
 {"id":"keyboard_apexpro","name":"SteelSeries Apex Pro TKL Wireless","brand":"SteelSeries","category":"keyboard","price":245},
 {"id":"mouse_deathadder_v3","name":"Razer DeathAdder V3 Pro","brand":"Razer","category":"mouse","price":145},
 {"id":"mouse_gpro2","name":"Logitech G PRO 2 LIGHTSPEED","brand":"Logitech","category":"mouse","price":130},
 {"id":"desk_electric","name":"Регулируемый электрический стол мастерской","brand":"Workshop","category":"furniture","price":390},
 {"id":"chair_ergonomic","name":"Профессиональное эргономичное кресло","brand":"Workshop","category":"furniture","price":340},
 {"id":"cpu_i5_12600kf","name":"Intel Core i5-12600KF","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":205,"performance":10300},
 {"id":"cpu_i9_12900k","name":"Intel Core i9-12900K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":315,"performance":14500},
 {"id":"cpu_i5_14600kf","name":"Intel Core i5-14600KF","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":295,"performance":12800},
 {"id":"cpu_i9_14900k","name":"Intel Core i9-14900K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":2,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":590,"performance":19800},
 {"id":"cpu_r5_5600g","name":"AMD Ryzen 5 5600G","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":65,"price":145,"performance":6500},
 {"id":"cpu_r7_8700g","name":"AMD Ryzen 7 8700G","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":285,"performance":11200},
 {"id":"cpu_r7_9800x3d","name":"AMD Ryzen 7 9800X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":120,"price":520,"performance":20200},
 {"id":"cpu_r9_9900x3d","name":"AMD Ryzen 9 9900X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":120,"price":650,"performance":22100},
 {"id":"mb_z790_maximus_hero","name":"ASUS ROG MAXIMUS Z790 HERO","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","m2_slots":5,"sata_ports":6,"max_memory_gb":256,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":620},
 {"id":"mb_z790_proart","name":"ASUS ProArt Z790-CREATOR WIFI","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":8,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":460},
 {"id":"mb_b760m_ds3h","name":"Gigabyte B760M DS3H AX DDR5","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"LGA1700","ram":"DDR5","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":145},
 {"id":"mb_x670e_aorus_master","name":"Gigabyte X670E AORUS MASTER","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":6,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":460},
 {"id":"mb_b650m_ds3h","name":"Gigabyte B650M DS3H","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"AM5","ram":"DDR5","form":"mATX","m2_slots":2,"sata_ports":4,"max_memory_gb":128,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":145},
 {"id":"mb_x570s_carbon","name":"MSI MPG X570S CARBON MAX WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM4","ram":"DDR4","form":"ATX","m2_slots":4,"sata_ports":6,"max_memory_gb":192,"max_memory_speed_mhz":5000,"pcie_x16_slots":1,"price":295},
 {"id":"gpu_rtx3050","name":"ASUS Dual GeForce RTX 3050 8GB","brand":"NVIDIA / ASUS","category":"gpu","length":200,"tdp":130,"power_8pin":1,"power_12vhpwr":false,"price":235,"performance":5200},
 {"id":"gpu_rtx3060ti","name":"MSI GeForce RTX 3060 Ti Gaming X Trio","brand":"NVIDIA / MSI","category":"gpu","length":323,"tdp":240,"power_8pin":2,"power_12vhpwr":false,"price":390,"performance":9000},
 {"id":"gpu_rtx3070ti","name":"Gigabyte GeForce RTX 3070 Ti Gaming OC","brand":"NVIDIA / Gigabyte","category":"gpu","length":320,"tdp":290,"power_8pin":2,"power_12vhpwr":false,"price":480,"performance":10800},
 {"id":"gpu_rtx4070ti","name":"ASUS TUF Gaming GeForce RTX 4070 Ti","brand":"NVIDIA / ASUS","category":"gpu","length":305,"tdp":285,"power_8pin":3,"power_12vhpwr":true,"price":780,"performance":16600},
 {"id":"gpu_rtx4080","name":"Gigabyte GeForce RTX 4080 Gaming OC","brand":"NVIDIA / Gigabyte","category":"gpu","length":342,"tdp":320,"power_8pin":3,"power_12vhpwr":true,"price":1120,"performance":21100},
 {"id":"gpu_rx7700xt","name":"Sapphire Pulse Radeon RX 7700 XT","brand":"AMD / Sapphire","category":"gpu","length":280,"tdp":245,"power_8pin":2,"power_12vhpwr":false,"price":430,"performance":11200},
 {"id":"gpu_rx7900xt","name":"XFX Speedster MERC 310 Radeon RX 7900 XT","brand":"AMD / XFX","category":"gpu","length":344,"tdp":315,"power_8pin":3,"power_12vhpwr":false,"price":760,"performance":18500},
 {"id":"gpu_rx6950xt","name":"PowerColor Red Devil Radeon RX 6950 XT","brand":"AMD / PowerColor","category":"gpu","length":320,"tdp":335,"power_8pin":3,"power_12vhpwr":false,"price":650,"performance":15400},
 {"id":"ram_tridentz5_32","name":"G.Skill Trident Z5 RGB 32GB DDR5-6400","brand":"G.Skill","category":"ram","ram":"DDR5","capacity_gb":32,"speed_mhz":6400,"price":145,"performance":1750},
 {"id":"ram_renegade_32","name":"Kingston Fury Renegade 32GB DDR5-7200","brand":"Kingston","category":"ram","ram":"DDR5","capacity_gb":32,"speed_mhz":7200,"price":190,"performance":1900},
 {"id":"ram_dominator_64","name":"Corsair Dominator Titanium 64GB DDR5-6600","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":64,"speed_mhz":6600,"price":310,"performance":2250},
 {"id":"ram_tforce_32_ddr4","name":"TeamGroup T-Force Delta RGB 32GB DDR4-3600","brand":"TeamGroup","category":"ram","ram":"DDR4","capacity_gb":32,"speed_mhz":3600,"price":82,"performance":1320},
 {"id":"ram_ripjaws_32_ddr4","name":"G.Skill Ripjaws V 32GB DDR4-4000","brand":"G.Skill","category":"ram","ram":"DDR4","capacity_gb":32,"speed_mhz":4000,"price":95,"performance":1420},
 {"id":"ssd_sn770_2tb","name":"WD Black SN770 2TB NVMe","brand":"Western Digital","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":5150,"write_mbps":4850,"form_factor":"M.2 2280","price":145,"performance":1550},
 {"id":"ssd_t705_2tb","name":"Crucial T705 2TB PCIe 5.0 NVMe","brand":"Crucial","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":14500,"write_mbps":12700,"form_factor":"M.2 2280","price":295,"performance":2600},
 {"id":"ssd_firecuda_4tb","name":"Seagate FireCuda 530 4TB NVMe","brand":"Seagate","category":"storage","interface":"NVMe","capacity_gb":4000,"read_mbps":7300,"write_mbps":6900,"form_factor":"M.2 2280","price":410,"performance":2250},
 {"id":"ssd_mx500_2tb","name":"Crucial MX500 2TB SATA SSD","brand":"Crucial","category":"storage","interface":"SATA","capacity_gb":2000,"read_mbps":560,"write_mbps":510,"form_factor":"2.5-inch","price":165,"performance":820},
 {"id":"hdd_wdblue_8tb","name":"Western Digital Blue 8TB HDD","brand":"Western Digital","category":"storage","interface":"SATA","capacity_gb":8000,"read_mbps":185,"write_mbps":185,"form_factor":"3.5-inch","price":185,"performance":500},
 {"id":"hdd_toshiba_x300_10tb","name":"Toshiba X300 10TB Performance HDD","brand":"Toshiba","category":"storage","interface":"SATA","capacity_gb":10000,"read_mbps":250,"write_mbps":250,"form_factor":"3.5-inch","price":245,"performance":570},
 {"id":"psu_rm850x_shift","name":"Corsair RM850x SHIFT 850W","brand":"Corsair","category":"psu","cpu_eps_8pin_count":2,"wattage":850,"efficiency":0.92,"pcie_8pin_count":4,"native_12vhpwr":true,"price":185},
 {"id":"psu_focus_gx1000","name":"Seasonic Focus GX-1000 ATX 3.0","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":2,"wattage":1000,"efficiency":0.92,"pcie_8pin_count":6,"native_12vhpwr":true,"price":215},
 {"id":"psu_toughpower_1200","name":"Thermaltake Toughpower GF3 1200W","brand":"Thermaltake","category":"psu","cpu_eps_8pin_count":2,"wattage":1200,"efficiency":0.92,"pcie_8pin_count":6,"native_12vhpwr":true,"price":285},
 {"id":"psu_darkpower_850","name":"be quiet! Dark Power 13 850W","brand":"be quiet!","category":"psu","cpu_eps_8pin_count":2,"wattage":850,"efficiency":0.94,"pcie_8pin_count":4,"native_12vhpwr":true,"price":245},
 {"id":"case_lancool216","name":"Lian Li LANCOOL 216 RGB","brand":"Lian Li","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":392,"form":"ATX","price":115},
 {"id":"case_fractal_torrent","name":"Fractal Design Torrent","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":423,"form":"ATX","price":205},
 {"id":"case_nzxt_h9","name":"NZXT H9 Flow","brand":"NZXT","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":435,"form":"ATX","price":165},
 {"id":"case_corsair_5000d","name":"Corsair 5000D Airflow","brand":"Corsair","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":420,"form":"ATX","price":175},
 {"id":"case_torrent_compact","name":"Fractal Design Torrent Compact","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":155,"max_radiator_mm":240,"max_gpu":330,"form":"ATX","price":165},
 {"id":"cooler_nhd15_g2","name":"Noctua NH-D15 G2","brand":"Noctua","category":"cooler","cooler_type":"air","height_mm":168,"radiator_mm":0,"max_tdp":300,"price":155},
 {"id":"cooler_ak620","name":"DeepCool AK620","brand":"DeepCool","category":"cooler","cooler_type":"air","height_mm":160,"radiator_mm":0,"max_tdp":260,"price":68},
 {"id":"aio_arctic_360","name":"Arctic Liquid Freezer III 360","brand":"Arctic","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":350,"price":135},
 {"id":"aio_ek_nucleus","name":"EK Nucleus AIO CR360 Lux","brand":"EK","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":330,"price":195},
 {"id":"aio_kraken_elite","name":"NZXT Kraken Elite 360 RGB","brand":"NZXT","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":320,"price":285},
 {"id":"fan_arctic_p14","name":"Arctic P14 PWM PST 140mm","brand":"Arctic","category":"fan","airflow_cfm":78,"price":13},
 {"id":"fan_noctua_a12x25","name":"Noctua NF-A12x25 PWM","brand":"Noctua","category":"fan","airflow_cfm":60,"price":34},
 {"id":"fan_coolermaster_mobius","name":"Cooler Master Mobius 120","brand":"Cooler Master","category":"fan","airflow_cfm":58,"price":25},
 {"id":"fan_silentwings_pro4","name":"be quiet! Silent Wings Pro 4 120mm","brand":"be quiet!","category":"fan","airflow_cfm":80,"price":32},
 {"id":"fan_lianli_tl_lcd","name":"Lian Li UNI FAN TL LCD 120","brand":"Lian Li","category":"fan","airflow_cfm":58,"price":48},
 {"id":"monitor_lg32gs95ue","name":"LG UltraGear 32GS95UE 32-inch OLED","brand":"LG","category":"monitor","price":1850},
 {"id":"monitor_aw2725df","name":"Alienware AW2725DF 27-inch QD-OLED","brand":"Dell Alienware","category":"monitor","price":880},
 {"id":"monitor_gigabyte_m32u","name":"Gigabyte M32U 32-inch 4K","brand":"Gigabyte","category":"monitor","price":640},
 {"id":"monitor_msi_274qrf","name":"MSI MAG 274QRF QD E2 27-inch","brand":"MSI","category":"monitor","price":340},
 {"id":"keyboard_wooting60he","name":"Wooting 60HE+","brand":"Wooting","category":"keyboard","price":185},
 {"id":"keyboard_keychron_q1","name":"Keychron Q1 Max","brand":"Keychron","category":"keyboard","price":205},
 {"id":"mouse_basilisk_v3pro","name":"Razer Basilisk V3 Pro","brand":"Razer","category":"mouse","price":165},
 {"id":"mouse_mxmaster3s","name":"Logitech MX Master 3S","brand":"Logitech","category":"mouse","price":105},
 {"id":"mouse_aerox5","name":"SteelSeries Aerox 5 Wireless","brand":"SteelSeries","category":"mouse","price":125},
 {"id":"desk_pro_workbench","name":"Профессиональный регулируемый верстак с инструментами","brand":"Workshop","category":"furniture","price":520},
 {"id":"cabinet_parts_wall","name":"Настенная система хранения комплектующих","brand":"Workshop","category":"furniture","price":260},
 {"id":"cpu_r5_7500f","name":"AMD Ryzen 5 7500F","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":65,"price":175,"performance":9000},
 {"id":"cpu_r7_5700x","name":"AMD Ryzen 7 5700X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":65,"price":185,"performance":8500},
 {"id":"cpu_r9_5950x","name":"AMD Ryzen 9 5950X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":105,"price":390,"performance":15100},
 {"id":"cpu_i5_12600k","name":"Intel Core i5-12600K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":225,"performance":10800},
 {"id":"cpu_i7_13700kf","name":"Intel Core i7-13700KF","brand":"Intel","category":"cpu","cpu_eps_8pin_required":1,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":365,"performance":15800},
 {"id":"cpu_ultra7_265k","name":"Intel Core Ultra 7 265K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":2,"socket":"LGA1851","ram":"DDR5","tdp":125,"price":395,"performance":19200},
 {"id":"cpu_ultra9_285k","name":"Intel Core Ultra 9 285K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":2,"socket":"LGA1851","ram":"DDR5","tdp":125,"price":610,"performance":22600},
 {"id":"mb_z890_aorus_elite","name":"Gigabyte Z890 AORUS ELITE WIFI7","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1851","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":4,"max_memory_gb":256,"max_memory_speed_mhz":8800,"pcie_x16_slots":1,"price":290},
 {"id":"mb_z890_tomahawk","name":"MSI MAG Z890 TOMAHAWK WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1851","ram":"DDR5","form":"ATX","m2_slots":4,"sata_ports":4,"max_memory_gb":256,"max_memory_speed_mhz":8800,"pcie_x16_slots":1,"price":315},
 {"id":"mb_b850m_pro","name":"ASRock B850M Pro RS WiFi","brand":"ASRock","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"AM5","ram":"DDR5","form":"mATX","m2_slots":3,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"pcie_x16_slots":1,"price":165},
 {"id":"mb_x870e_hero","name":"ASUS ROG Crosshair X870E Hero","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","m2_slots":5,"sata_ports":4,"max_memory_gb":256,"max_memory_speed_mhz":8600,"pcie_x16_slots":1,"price":700},
 {"id":"mb_b550_aorus_pro","name":"Gigabyte B550 AORUS PRO V2","brand":"Gigabyte","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM4","ram":"DDR4","form":"ATX","m2_slots":2,"sata_ports":6,"max_memory_gb":128,"max_memory_speed_mhz":5200,"pcie_x16_slots":1,"price":175},
 {"id":"gpu_rtx5060","name":"MSI GeForce RTX 5060 8G Gaming","brand":"NVIDIA / MSI","category":"gpu","length":204,"tdp":145,"power_8pin":1,"power_12vhpwr":false,"price":330,"performance":11200},
 {"id":"gpu_rtx5070ti_suprim","name":"MSI GeForce RTX 5070 Ti Suprim SOC","brand":"NVIDIA / MSI","category":"gpu","length":338,"tdp":300,"power_8pin":3,"power_12vhpwr":true,"price":1120,"performance":19300},
 {"id":"gpu_rx7900xtx_pulse","name":"Sapphire Pulse Radeon RX 7900 XTX","brand":"AMD / Sapphire","category":"gpu","length":313,"tdp":355,"power_8pin":3,"power_12vhpwr":false,"price":930,"performance":21600},
 {"id":"gpu_rx7800xt_nitro","name":"Sapphire Nitro+ Radeon RX 7800 XT","brand":"AMD / Sapphire","category":"gpu","length":320,"tdp":263,"power_8pin":2,"power_12vhpwr":false,"price":585,"performance":12400},
 {"id":"ram_24_ddr5_6400","name":"Corsair Vengeance 24GB DDR5-6400","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":24,"speed_mhz":6400,"price":82,"performance":1320},
 {"id":"ram_48_ddr5_6000","name":"Kingston Fury Renegade 48GB DDR5-6000","brand":"Kingston","category":"ram","ram":"DDR5","capacity_gb":48,"speed_mhz":6000,"price":145,"performance":1780},
 {"id":"ram_32_ddr4_3600","name":"Corsair Vengeance RGB Pro 32GB DDR4-3600","brand":"Corsair","category":"ram","ram":"DDR4","capacity_gb":32,"speed_mhz":3600,"price":88,"performance":1380},
 {"id":"ssd_2tb_990evo_plus","name":"Samsung 990 EVO Plus 2TB NVMe","brand":"Samsung","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":7250,"write_mbps":6300,"form_factor":"M.2 2280","price":165,"performance":1850},
 {"id":"ssd_4tb_sn850x","name":"WD Black SN850X 4TB NVMe","brand":"Western Digital","category":"storage","interface":"NVMe","capacity_gb":4000,"read_mbps":7300,"write_mbps":6600,"form_factor":"M.2 2280","price":325,"performance":2150},
 {"id":"ssd_1tb_870evo","name":"Samsung 870 EVO 1TB SATA SSD","brand":"Samsung","category":"storage","interface":"SATA","capacity_gb":1000,"read_mbps":560,"write_mbps":530,"form_factor":"2.5-inch","price":105,"performance":760},
 {"id":"hdd_16tb_exos","name":"Seagate Exos X16 16TB HDD","brand":"Seagate","category":"storage","interface":"SATA","capacity_gb":16000,"read_mbps":261,"write_mbps":261,"form_factor":"3.5-inch","price":345,"performance":640},
 {"id":"psu_rm750x_shift","name":"Corsair RM750x SHIFT 750W","brand":"Corsair","category":"psu","cpu_eps_8pin_count":2,"wattage":750,"efficiency":0.91,"pcie_8pin_count":4,"native_12vhpwr":false,"price":155},
 {"id":"psu_vertex_gx1200","name":"Seasonic VERTEX GX-1200 ATX 3.0","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":2,"wattage":1200,"efficiency":0.93,"pcie_8pin_count":6,"native_12vhpwr":true,"price":315},
 {"id":"psu_msi_a1000g","name":"MSI MPG A1000G PCIE5 1000W","brand":"MSI","category":"psu","cpu_eps_8pin_count":2,"wattage":1000,"efficiency":0.90,"pcie_8pin_count":6,"native_12vhpwr":true,"price":205},
 {"id":"case_phanteks_nv5","name":"Phanteks NV5","brand":"Phanteks","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":420,"max_gpu":440,"form":"ATX","price":125},
 {"id":"case_h6flow","name":"NZXT H6 Flow RGB","brand":"NZXT","category":"case","max_air_cooler_height_mm":170,"max_radiator_mm":360,"max_gpu":365,"form":"ATX","price":135},
 {"id":"aio_lianli_galahad2","name":"Lian Li Galahad II Trinity Performance 360","brand":"Lian Li","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":360,"price":225},
 {"id":"cooler_assassin4s","name":"DeepCool Assassin IV S","brand":"DeepCool","category":"cooler","cooler_type":"air","height_mm":164,"radiator_mm":0,"max_tdp":280,"price":82},
 {"id":"fan_bequiet_140","name":"be quiet! Silent Wings 4 140mm PWM","brand":"be quiet!","category":"fan","airflow_cfm":78,"price":27},
 {"id":"fan_phanteks_d30","name":"Phanteks D30-120 D-RGB","brand":"Phanteks","category":"fan","airflow_cfm":100,"price":34},
 {"id":"monitor_asus_pg32ucdm","name":"ASUS ROG Swift OLED PG32UCDM 32-inch","brand":"ASUS","category":"monitor","price":1290},
 {"id":"keyboard_logitech_g915x","name":"Logitech G915 X LIGHTSPEED","brand":"Logitech","category":"keyboard","price":230},
 {"id":"mouse_steelseries_aerox9","name":"SteelSeries Aerox 9 Wireless","brand":"SteelSeries","category":"mouse","price":155},
 {"id":"desk_secretlab_magnus","name":"Secretlab MAGNUS металлический стол","brand":"Secretlab","category":"furniture","price":650},
 {"id":"cpu_r5_7600x","name":"AMD Ryzen 5 7600X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM5","ram":"DDR5","tdp":105,"price":235,"performance":16500},
 {"id":"cpu_r9_7900x","name":"AMD Ryzen 9 7900X","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":170,"price":395,"performance":25800},
 {"id":"cpu_i5_13600k","name":"Intel Core i5-13600K","brand":"Intel","category":"cpu","cpu_eps_8pin_required":2,"socket":"LGA1700","ram":"DDR5","tdp":125,"price":285,"performance":20800},
 {"id":"cpu_r9_7950x3d","name":"AMD Ryzen 9 7950X3D","brand":"AMD","category":"cpu","cpu_eps_8pin_required":2,"socket":"AM5","ram":"DDR5","tdp":120,"price":620,"performance":29000},
 {"id":"cpu_r7_5700g","name":"AMD Ryzen 7 5700G","brand":"AMD","category":"cpu","cpu_eps_8pin_required":1,"socket":"AM4","ram":"DDR4","tdp":65,"price":175,"performance":11200},
 {"id":"mb_z790_strix","name":"ASUS ROG Strix Z790-F Gaming WiFi II","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"LGA1700","ram":"DDR5","form":"ATX","pcie_x16_slots":1,"m2_slots":4,"sata_ports":6,"max_memory_gb":192,"max_memory_speed_mhz":8000,"price":340},
 {"id":"mb_b650e_tuf","name":"ASUS TUF Gaming B650E-PLUS WiFi","brand":"ASUS","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","pcie_x16_slots":1,"m2_slots":3,"sata_ports":4,"max_memory_gb":192,"max_memory_speed_mhz":8000,"price":255},
 {"id":"mb_b550m_mortar","name":"MSI MAG B550M MORTAR MAX WIFI","brand":"MSI","category":"motherboard","cpu_eps_8pin_slots":1,"socket":"AM4","ram":"DDR4","form":"mATX","pcie_x16_slots":1,"m2_slots":2,"sata_ports":6,"max_memory_gb":128,"max_memory_speed_mhz":4400,"price":155},
 {"id":"mb_x670e_taichi","name":"ASRock X670E Taichi","brand":"ASRock","category":"motherboard","cpu_eps_8pin_slots":2,"socket":"AM5","ram":"DDR5","form":"ATX","pcie_x16_slots":1,"m2_slots":4,"sata_ports":8,"max_memory_gb":192,"max_memory_speed_mhz":8000,"price":430},
 {"id":"gpu_rtx4070_twin","name":"ZOTAC Gaming GeForce RTX 4070 Twin Edge","brand":"NVIDIA / ZOTAC","category":"gpu","length":267,"tdp":200,"power_8pin":1,"power_12vhpwr":false,"price":525,"performance":15100},
 {"id":"gpu_rtx4060ti_16","name":"MSI GeForce RTX 4060 Ti 16GB Ventus 2X","brand":"NVIDIA / MSI","category":"gpu","length":260,"tdp":165,"power_8pin":1,"power_12vhpwr":false,"price":435,"performance":11300},
 {"id":"gpu_rx6900xt","name":"Sapphire Nitro+ Radeon RX 6900 XT","brand":"AMD / Sapphire","category":"gpu","length":335,"tdp":300,"power_8pin":2,"power_12vhpwr":false,"price":585,"performance":16000},
 {"id":"gpu_arc_b580","name":"Intel Arc B580 Limited Edition","brand":"Intel","category":"gpu","length":272,"tdp":190,"power_8pin":1,"power_12vhpwr":false,"price":315,"performance":12100},
 {"id":"ram_32_ddr5_6400_gskill","name":"G.Skill Trident Z5 Neo 32GB DDR5-6400","brand":"G.Skill","category":"ram","ram":"DDR5","capacity_gb":32,"speed_mhz":6400,"price":112,"performance":1660},
 {"id":"ram_64_ddr5_6400","name":"Corsair Vengeance 64GB DDR5-6400","brand":"Corsair","category":"ram","ram":"DDR5","capacity_gb":64,"speed_mhz":6400,"price":235,"performance":2220},
 {"id":"ram_128_ddr4_3200","name":"Kingston Server Premier 128GB DDR4-3200","brand":"Kingston","category":"ram","ram":"DDR4","capacity_gb":128,"speed_mhz":3200,"price":285,"performance":2300},
 {"id":"ram_2x24_ddr5_7200","name":"TeamGroup T-Force Delta RGB 48GB DDR5-7200","brand":"TeamGroup","category":"ram","ram":"DDR5","capacity_gb":48,"speed_mhz":7200,"price":175,"performance":1920},
 {"id":"ssd_sn850x_1tb","name":"WD Black SN850X 1TB NVMe","brand":"Western Digital","category":"storage","interface":"NVMe","capacity_gb":1000,"read_mbps":7300,"write_mbps":6300,"form_factor":"M.2 2280","price":118,"performance":1510},
 {"id":"ssd_kc3000_2tb","name":"Kingston KC3000 2TB NVMe","brand":"Kingston","category":"storage","interface":"NVMe","capacity_gb":2000,"read_mbps":7000,"write_mbps":7000,"form_factor":"M.2 2280","price":188,"performance":2010},
 {"id":"hdd_wdred_12tb","name":"WD Red Plus 12TB NAS HDD","brand":"Western Digital","category":"storage","interface":"SATA","capacity_gb":12000,"read_mbps":210,"write_mbps":210,"form_factor":"3.5-inch","price":275,"performance":590},
 {"id":"ssd_mx500_1tb","name":"Crucial MX500 1TB SATA SSD","brand":"Crucial","category":"storage","interface":"SATA","capacity_gb":1000,"read_mbps":560,"write_mbps":510,"form_factor":"2.5-inch","price":92,"performance":720},
 {"id":"psu_rm850e","name":"Corsair RM850e 850W ATX 3.1","brand":"Corsair","category":"psu","cpu_eps_8pin_count":2,"wattage":850,"efficiency":0.90,"pcie_8pin_count":4,"native_12vhpwr":true,"price":165},
 {"id":"psu_focus_gx650","name":"Seasonic Focus GX-650 650W","brand":"Seasonic","category":"psu","cpu_eps_8pin_count":1,"wattage":650,"efficiency":0.90,"pcie_8pin_count":2,"native_12vhpwr":false,"price":112},
 {"id":"case_fractal_north_xl","name":"Fractal Design North XL","brand":"Fractal Design","category":"case","max_air_cooler_height_mm":185,"max_radiator_mm":420,"max_gpu":480,"form":"ATX","price":220},
 {"id":"case_hyte_y60","name":"HYTE Y60","brand":"HYTE","category":"case","max_air_cooler_height_mm":160,"max_radiator_mm":360,"max_gpu":375,"form":"ATX","price":200},
 {"id":"cooler_nh_d15_g2","name":"Noctua NH-D15 G2","brand":"Noctua","category":"cooler","cooler_type":"air","height_mm":168,"radiator_mm":0,"max_tdp":250,"price":150},
 {"id":"aio_ek_nucleus_360","name":"EK Nucleus AIO CR360 Lux","brand":"EK","category":"cooler","cooler_type":"aio","height_mm":0,"radiator_mm":360,"max_tdp":320,"price":220},
 {"id":"fan_lianli_sl120_v2","name":"Lian Li UNI FAN SL120 V2","brand":"Lian Li","category":"fan","airflow_cfm":64,"price":29},
 {"id":"fan_corsair_qx120","name":"Corsair iCUE LINK QX120 RGB","brand":"Corsair","category":"fan","airflow_cfm":63,"price":38},
 {"id":"monitor_lg_27gs95qe","name":"LG UltraGear 27GS95QE OLED 27-inch","brand":"LG","category":"monitor","resolution":"2560x1440","refresh_hz":240,"panel":"OLED","price":850},
 {"id":"keyboard_keychron_q1max","name":"Keychron Q1 Max Wireless","brand":"Keychron","category":"keyboard","switch_type":"mechanical","wireless":true,"layout":"75%","price":190},
 {"id":"mouse_logitech_superlight2","name":"Logitech G Pro X Superlight 2","brand":"Logitech","category":"mouse","wireless":true,"weight_g":60,"dpi":32000,"price":150},
 {"id":"chair_secretlab_titan","name":"Secretlab TITAN Evo","brand":"Secretlab","category":"furniture","price":520},
]
func all_items() -> Array:
 return ITEMS.duplicate(true)
func by_category(category: String) -> Array:
 var result: Array = []
 for item in ITEMS:
  if item.category == category: result.append(item.duplicate(true))
 return result

func search_items(query: String = "", category: String = "all", sort_mode: String = "default") -> Array:
 var result: Array = []
 var normalized_query := query.strip_edges().to_lower()
 for item in ITEMS:
  if category != "all" and str(item.get("category","")) != category:
   continue
  if not normalized_query.is_empty():
   var searchable := "%s %s %s" % [str(item.get("name","")),str(item.get("brand","")),str(item.get("id",""))]
   if not searchable.to_lower().contains(normalized_query):
    continue
  result.append(item.duplicate(true))
 match sort_mode:
  "price_asc":
   result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
    var a_price := int(a.get("price",0))
    var b_price := int(b.get("price",0))
    if a_price == b_price:
     return str(a.get("name","")) < str(b.get("name",""))
    return a_price < b_price
   )
  "price_desc":
   result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
    var a_price := int(a.get("price",0))
    var b_price := int(b.get("price",0))
    if a_price == b_price:
     return str(a.get("name","")) < str(b.get("name",""))
    return a_price > b_price
   )
  "performance_desc":
   result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
    var a_score := int(a.get("performance",0))
    var b_score := int(b.get("performance",0))
    if a_score == b_score:
     return str(a.get("name","")) < str(b.get("name",""))
    return a_score > b_score
   )
 return result

func item_summary(item: Dictionary) -> String:
 var category := str(item.get("category",""))
 match category:
  "cpu":
   return "%s • %d W • %d pts" % [str(item.get("socket","")),int(item.get("tdp",0)),int(item.get("performance",0))]
  "motherboard":
   return "%s • %s • M.2 %d • SATA %d" % [str(item.get("socket","")),str(item.get("ram","")),int(item.get("m2_slots",0)),int(item.get("sata_ports",0))]
  "gpu":
   return "%d mm • %d W • %d pts" % [int(item.get("length",0)),int(item.get("tdp",0)),int(item.get("performance",0))]
  "ram":
   return "%d GB • %d MHz" % [int(item.get("capacity_gb",0)),int(item.get("speed_mhz",0))]
  "storage":
   return "%d GB • %s • %d/%d MB/s" % [int(item.get("capacity_gb",0)),str(item.get("interface","")),int(item.get("read_mbps",0)),int(item.get("write_mbps",0))]
  "psu":
   return "%d W • %.0f%% efficiency" % [int(item.get("wattage",0)),float(item.get("efficiency",0.0)) * 100.0]
  "case":
   return "%s • GPU до %d mm" % [str(item.get("form","")),int(item.get("max_gpu",0))]
  "cooler":
   return "%s • до %d W TDP" % [str(item.get("cooler_type","")),int(item.get("max_tdp",0))]
  "fan":
   return "%.1f CFM" % float(item.get("airflow_cfm",0.0))
  "monitor":
   return "%s • %d Hz • %s" % [str(item.get("resolution","")),int(item.get("refresh_hz",0)),str(item.get("panel",""))]
  "keyboard":
   return "%s • %s" % [str(item.get("switch_type","")),str(item.get("layout",""))]
  "mouse":
   return "%d DPI • %d g" % [int(item.get("dpi",0)),int(item.get("weight_g",0))]
  "furniture":
   return "Мебель для мастерской"
 return ""
func get_item(item_id: String) -> Dictionary:
 for item in ITEMS:
  if item.id == item_id: return item.duplicate(true)
 return {}
func categories() -> Array[String]:
 return ["cpu","motherboard","gpu","ram","storage","psu","case","cooler","fan","monitor","keyboard","mouse","furniture"]

func required_level(item: Dictionary) -> int:
 var category := str(item.get("category",""))
 var price := int(item.get("price",0))
 var performance := int(item.get("performance",0))
 match category:
  "cpu":
   if performance >= 18000: return 6
   if performance >= 14000: return 4
   if performance >= 11000: return 3
   if performance >= 9000: return 2
  "gpu":
   if performance >= 25000: return 6
   if performance >= 20000: return 5
   if performance >= 16000: return 4
   if performance >= 12000: return 3
   if performance >= 9000: return 2
  "motherboard":
   if price >= 500: return 5
   if price >= 250: return 3
   if price >= 180: return 2
  "ram":
   if price >= 200: return 4
   if price >= 140: return 3
   if price >= 100: return 2
  "storage":
   if price >= 300: return 4
   if price >= 180: return 3
   if price >= 120: return 2
  "psu":
   var wattage := int(item.get("wattage",0))
   if wattage >= 1200: return 5
   if wattage >= 1000: return 3
   if wattage >= 850: return 2
  "case":
   if price >= 180: return 3
   if price >= 140: return 2
  "cooler":
   var capacity := int(item.get("max_tdp",0))
   if capacity >= 300: return 4
   if capacity >= 250: return 2
  "fan":
   if price >= 25: return 2
  "monitor":
   if price >= 600: return 4
   if price >= 350: return 3
  "keyboard":
   if price >= 200: return 3
   if price >= 150: return 2
  "mouse":
   if price >= 150: return 3
   if price >= 120: return 2
  "furniture":
   if price >= 300: return 3
   if price >= 250: return 2
 return 1

func unlocked_item_count(level: int) -> int:
 var count := 0
 for item in ITEMS:
  if required_level(item) <= level:
   count += 1
 return count

func next_unlock_level(level: int) -> int:
 var next_level := 0
 for item in ITEMS:
  var needed := required_level(item)
  if needed > level and (next_level == 0 or needed < next_level):
   next_level = needed
 return next_level
