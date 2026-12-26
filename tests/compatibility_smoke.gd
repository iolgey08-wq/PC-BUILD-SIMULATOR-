extends SceneTree
func _check(condition: bool, message: String) -> bool:
 if not condition:
  push_error(message)
  return false
 return true

func _has_fault(result: Dictionary, phrase: String) -> bool:
 for detail in result.get("fault_details",[]):
  if str(detail).contains(phrase):
   return true
 return false

func _has_warning(result: Dictionary, phrase: String) -> bool:
 for warning in result.get("warnings",[]):
  if str(warning).contains(phrase):
   return true
 return false

func _has_compatibility_error(result: Dictionary, phrase: String) -> bool:
 for error_text in result.get("errors",[]):
  if str(error_text).contains(phrase):
   return true
 return false

func _initialize() -> void:
 var save_manager_fixture = load("res://scripts/systems/save_manager.gd").new()
 save_manager_fixture.data = {"money":100}
 save_manager_fixture._merge_defaults()
 if not _check(save_manager_fixture.data.get("active_build",{}) is Dictionary and save_manager_fixture.data.get("active_order",{}) is Dictionary and str(save_manager_fixture.data.get("active_mode","")) == "free","Older save files should migrate to active-workshop progress defaults"):
  quit(1)
  return
 save_manager_fixture.data.active_mode = "career"
 save_manager_fixture._merge_defaults()
 if not _check(str(save_manager_fixture.data.active_mode) == "career","Career workshop sessions should remain resumable after a save migration"):
  quit(1)
  return
 save_manager_fixture.data.active_mode = "benchmark"
 save_manager_fixture._merge_defaults()
 if not _check(str(save_manager_fixture.data.active_mode) == "benchmark","Benchmark workshop sessions should remain resumable after a save migration"):
  quit(1)
  return
 var compatibility = load("res://scripts/systems/compatibility.gd").new()
 var catalog = load("res://scripts/data/catalog.gd").new()
 var benchmark = load("res://scripts/systems/benchmark.gd").new()
 var build := {"cpu":catalog.get_item("cpu_i5_12400f"),"motherboard":catalog.get_item("mb_b660_d4"),"gpu":catalog.get_item("gpu_rtx4060"),"ram":catalog.get_item("ram_16_ddr4"),"storage":catalog.get_item("ssd_1tb"),"case":catalog.get_item("case_4000d"),"psu":catalog.get_item("psu_650"),"cooler":catalog.get_item("cooler_pa120")}
 if not _check(compatibility.validate(build).compatible,"Expected compatible starter PC"):
   quit(1)
   return
 if not _check(catalog.required_level(catalog.get_item("cpu_i5_12400f")) == 1 and catalog.required_level(catalog.get_item("cpu_r9_7950x")) == 6,"Entry CPUs should be available immediately while flagship CPUs require high career levels"):
  quit(1)
  return
 if not _check(catalog.required_level(catalog.get_item("gpu_rtx4090")) == 6 and catalog.required_level(catalog.get_item("gpu_rtx4060")) == 1,"GPU unlock tiers should distinguish starter and flagship graphics cards"):
  quit(1)
  return
 if not _check(catalog.unlocked_item_count(1) < catalog.all_items().size() and catalog.unlocked_item_count(6) == catalog.all_items().size(),"Career progression should gradually unlock the complete component catalogue"):
  quit(1)
  return
 if not _check(catalog.next_unlock_level(1) == 2 and catalog.next_unlock_level(6) == 0,"Career dashboard should identify the next available catalogue milestone"):
  quit(1)
  return
 var seen_catalog_ids: Dictionary = {}
 for item in catalog.all_items():
  var item_id := str(item.get("id",""))
  if not _check(not item_id.is_empty() and not seen_catalog_ids.has(item_id),"Every catalogue product must have a unique non-empty id"):
   quit(1)
   return
  seen_catalog_ids[item_id] = true
  if not _check(int(item.get("price",0)) > 0 and not str(item.get("name","")).is_empty() and not str(item.get("category","")).is_empty(),"Every catalogue product must define a name, category and positive price"):
   quit(1)
   return
 var required_catalogue_metadata := {
  "cpu":["socket","ram","tdp","performance","cpu_eps_8pin_required"],
  "motherboard":["socket","ram","form","pcie_x16_slots","cpu_eps_8pin_slots","m2_slots","sata_ports","max_memory_gb","max_memory_speed_mhz"],
  "gpu":["length","tdp","power_8pin","power_12vhpwr","performance"],
  "ram":["ram","capacity_gb","speed_mhz","performance"],
  "psu":["wattage","efficiency","pcie_8pin_count","native_12vhpwr","cpu_eps_8pin_count"],
  "case":["form","max_gpu","max_air_cooler_height_mm","max_radiator_mm"],
  "cooler":["cooler_type","height_mm","radiator_mm","max_tdp"],
  "fan":["airflow_cfm"]
 }
 for hardware_item in catalog.all_items():
  var hardware_category := str(hardware_item.get("category",""))
  for metadata_key in required_catalogue_metadata.get(hardware_category,[]):
   if not _check(hardware_item.has(metadata_key),"Catalogue item %s is missing required %s metadata" % [str(hardware_item.get("id","unknown")),metadata_key]):
    quit(1)
    return
 var ryzen_search: Array = catalog.search_items("ryzen","cpu")
 var ryzen_search_valid := not ryzen_search.is_empty()
 for searched_item in ryzen_search:
  if str(searched_item.get("category","")) != "cpu" or not str(searched_item.get("name","")).to_lower().contains("ryzen"):
   ryzen_search_valid = false
   break
 if not _check(ryzen_search_valid,"Catalogue search should find AMD Ryzen products only inside the selected category"):
  quit(1)
  return
 var samsung_search: Array = catalog.search_items("990","storage")
 var samsung_search_valid := samsung_search.size() >= 4
 for searched_item in samsung_search:
  if str(searched_item.get("brand","")) != "Samsung":
   samsung_search_valid = false
   break
 if not _check(samsung_search_valid,"Catalogue search should match model names and brand data"):
  quit(1)
  return
 var storage_price_sorted: Array = catalog.search_items("","storage","price_asc")
 if not _check(storage_price_sorted.size() == 27 and int(storage_price_sorted[0].price) <= int(storage_price_sorted[storage_price_sorted.size() - 1].price),"Catalogue price sorting should order all storage products from cheapest to most expensive"):
  quit(1)
  return
 var storage_performance_sorted: Array = catalog.search_items("","storage","performance_desc")
 if not _check(int(storage_performance_sorted[0].performance) >= int(storage_performance_sorted[storage_performance_sorted.size() - 1].performance),"Catalogue performance sorting should put the fastest rated storage product first"):
  quit(1)
  return
 if not _check(catalog.item_summary(catalog.get_item("ssd_1tb")).contains("1000 GB") and catalog.item_summary(catalog.get_item("mb_b650e_tuf")).contains("M.2 3"),"Catalogue product summaries should expose key hardware specifications for shop tooltips"):
  quit(1)
  return
 var storage_catalog_count := 0
 for catalogue_item in catalog.all_items():
  if str(catalogue_item.get("category","")) == "storage":
   storage_catalog_count += 1
   if not _check(int(catalogue_item.get("capacity_gb",0)) > 0 and int(catalogue_item.get("read_mbps",0)) > 0 and int(catalogue_item.get("write_mbps",0)) > 0 and not str(catalogue_item.get("form_factor","")).is_empty(),"Every storage product must define capacity, sequential speeds and physical form factor"):
    quit(1)
    return
 if not _check(storage_catalog_count == 27,"All 27 storage products should expose complete physical and performance metadata"):
  quit(1)
  return
 if not _check(catalog.all_items().size() == 270 and catalog.get_item("gpu_rtx5080").performance == 26300 and catalog.get_item("psu_1300").wattage == 1300 and catalog.get_item("cpu_ultra9_285k").socket == "LGA1851","Expanded catalogue should include the new flagship hardware specifications and Intel LGA1851 platform"):
  quit(1)
  return
 var storage_metrics_build: Dictionary = {"storage":[catalog.get_item("ssd_1tb"),catalog.get_item("hdd_4tb")]}
 var storage_metrics_result: Dictionary = benchmark.run_benchmark(storage_metrics_build)
 if not _check(int(storage_metrics_result.storage_capacity_gb) == 5000 and int(storage_metrics_result.storage_read_mbps) == 5000 and int(storage_metrics_result.storage_write_mbps) == 4200 and int(storage_metrics_result.storage_devices) == 2,"Benchmark should report combined storage capacity and the fastest installed sequential read/write speeds"):
  quit(1)
  return
 var legacy_storage_metrics: Dictionary = benchmark.run_benchmark({"storage":[{"id":"ssd_1tb"}]})
 if not _check(int(legacy_storage_metrics.storage_capacity_gb) == 1000 and int(legacy_storage_metrics.storage_read_mbps) == 5000,"Legacy saved drives should inherit their current catalogue storage specifications"):
  quit(1)
  return
 var malformed_component_build: Dictionary = build.duplicate(true)
 malformed_component_build.cpu = "corrupt-cpu"
 malformed_component_build.motherboard = 42
 malformed_component_build.gpu = ["invalid-gpu"]
 malformed_component_build.case = "missing-case"
 malformed_component_build.psu = 17
 malformed_component_build.cooler = "invalid-cooler"
 var malformed_component_result: Dictionary = compatibility.validate(malformed_component_build)
 if not _check(not malformed_component_result.compatible and _has_compatibility_error(malformed_component_result,"Некорректная запись компонента"),"Compatibility checks must reject malformed saved component data without crashing"):
  quit(1)
  return
 var malformed_benchmark_result: Dictionary = benchmark.run_benchmark({"cpu":"invalid","gpu":42,"psu":[],"cooler":"bad","maintenance":"bad","overclock":17})
 if not _check(malformed_benchmark_result.has("overall") and malformed_benchmark_result.has("estimated_cpu_temp"),"Benchmark must safely handle malformed optional component data from a damaged save"):
  quit(1)
  return
 var expanded_am5_build: Dictionary = {"cpu":catalog.get_item("cpu_r5_7600x"),"motherboard":catalog.get_item("mb_b650e_tuf"),"gpu":catalog.get_item("gpu_rtx4070_twin"),"ram":[catalog.get_item("ram_32_ddr5_6400_gskill")],"storage":[catalog.get_item("ssd_kc3000_2tb")],"case":catalog.get_item("case_fractal_north_xl"),"psu":catalog.get_item("psu_rm850e"),"cooler":catalog.get_item("cooler_nh_d15_g2"),"fan":[catalog.get_item("fan_arctic_p14")]}
 if not _check(compatibility.validate(expanded_am5_build).compatible,"New Ryzen 7000, B650E, DDR5, RTX 4070 and NVMe parts should form a compatible AM5 build"):
  quit(1)
  return
 var post_game_state = load("res://scripts/systems/game_state.gd").new()
 var post_result: Dictionary = post_game_state.post_diagnostics(expanded_am5_build)
 if not _check(bool(post_result.get("can_boot",false)) and post_result.get("checks",[]).size() >= 9,"A fully compatible AM5 build with adequate PSU headroom should pass BIOS POST"):
  quit(1)
  return
 var missing_ram_post_build: Dictionary = expanded_am5_build.duplicate(true)
 missing_ram_post_build["ram"] = []
 var missing_ram_post: Dictionary = post_game_state.post_diagnostics(missing_ram_post_build)
 if not _check(not bool(missing_ram_post.get("can_boot",true)),"BIOS POST must block startup when no RAM is installed"):
  quit(1)
  return
 var low_power_post_build: Dictionary = expanded_am5_build.duplicate(true)
 low_power_post_build["psu"] = low_power_post_build["psu"].duplicate(true)
 low_power_post_build["psu"]["wattage"] = 300
 var low_power_post: Dictionary = post_game_state.post_diagnostics(low_power_post_build)
 if not _check(not bool(low_power_post.get("can_boot",true)),"BIOS POST must block startup when the PSU cannot support the hardware"):
  quit(1)
  return
 var bios_state: Dictionary = post_game_state.bios_settings_for(expanded_am5_build)
 if not _check(bios_state.get("memory_profile") == "auto" and bios_state.get("fan_profile") == "balanced","New builds should receive safe default BIOS settings"):
  quit(1)
  return
 var bios_fixture: Dictionary = expanded_am5_build.duplicate(true)
 bios_fixture["bios"] = {"memory_profile":"xmp","fan_profile":"performance","boot_device":"nvme"}
 if not _check(post_game_state.bios_effective_memory_speed(bios_fixture) == 6400,"XMP should apply rated DDR5 memory speed within motherboard limits"):
  quit(1)
  return
 var jedec_fixture: Dictionary = bios_fixture.duplicate(true)
 jedec_fixture["bios"]["memory_profile"] = "jedec"
 if not _check(post_game_state.bios_effective_memory_speed(jedec_fixture) == 4800,"JEDEC mode should use the safe baseline DDR5 speed"):
  quit(1)
  return
 var balanced_fixture: Dictionary = bios_fixture.duplicate(true)
 balanced_fixture["bios"]["fan_profile"] = "balanced"
 var balanced_benchmark: Dictionary = benchmark.run_benchmark(balanced_fixture)
 var quiet_fixture: Dictionary = bios_fixture.duplicate(true)
 quiet_fixture["bios"]["fan_profile"] = "quiet"
 var quiet_benchmark: Dictionary = benchmark.run_benchmark(quiet_fixture)
 var performance_fixture: Dictionary = bios_fixture.duplicate(true)
 performance_fixture["bios"]["fan_profile"] = "performance"
 var performance_benchmark: Dictionary = benchmark.run_benchmark(performance_fixture)
 if not _check(performance_benchmark.estimated_cpu_temp < balanced_benchmark.estimated_cpu_temp and quiet_benchmark.estimated_cpu_temp > balanced_benchmark.estimated_cpu_temp,"BIOS fan curves should trade quiet operation for lower temperatures"):
  quit(1)
  return
 var mixed_memory_fixture: Dictionary = expanded_am5_build.duplicate(true)
 mixed_memory_fixture["ram"] = [catalog.get_item("ram_32_ddr5_6400_gskill"),catalog.get_item("ram_16_ddr5")]
 mixed_memory_fixture["bios"] = {"memory_profile":"xmp","fan_profile":"balanced","boot_device":"auto"}
 if not _check(post_game_state.bios_effective_memory_speed(mixed_memory_fixture) == 5600,"Mixed memory modules should run at the slowest installed DIMM speed"):
  quit(1)
  return
 var mixed_memory_benchmark: Dictionary = benchmark.run_benchmark(mixed_memory_fixture)
 if not _check(int(mixed_memory_benchmark.get("memory_effective_speed_mhz",0)) == 5600,"Benchmark should use the slowest installed DIMM speed"):
  quit(1)
  return
 if not _check(is_equal_approx(post_game_state.bios_fan_speed_multiplier({"bios":{"fan_profile":"quiet"}}),0.65) and is_equal_approx(post_game_state.bios_fan_speed_multiplier({"bios":{"fan_profile":"balanced"}}),1.0) and is_equal_approx(post_game_state.bios_fan_speed_multiplier({"bios":{"fan_profile":"performance"}}),1.35),"BIOS fan profiles should expose distinct physical fan-speed multipliers"):
  quit(1)
  return
 var invalid_boot_fixture: Dictionary = bios_fixture.duplicate(true)
 invalid_boot_fixture["bios"]["boot_device"] = "sata"
 if not _check(not bool(post_game_state.bios_boot_device_status(invalid_boot_fixture).available),"BIOS should warn when SATA boot priority has no SATA drive"):
  quit(1)
  return
 if not _check(not post_game_state.set_bios_setting("fan_profile","turbo"),"BIOS API should reject unknown fan profiles"):
  quit(1)
  return
 var named_build: Dictionary = expanded_am5_build.duplicate(true)
 named_build["_meta"] = {"name":"Test AM5 build","saved_at":"2026-12-26T00:00:00"}
 var component_counter = load("res://scripts/systems/game_state.gd").new()
 var named_build_component_count: int = component_counter.installed_component_count(named_build)
 var plain_build_component_count: int = component_counter.installed_component_count(expanded_am5_build)
 if not _check(named_build_component_count == plain_build_component_count,"Saved build metadata and cable routing settings must not be counted as installed PC components"):
  quit(1)
  return
 var named_build_compatibility: Dictionary = compatibility.validate(named_build)
 var plain_build_benchmark: Dictionary = benchmark.run_benchmark(expanded_am5_build)
 var named_build_benchmark: Dictionary = benchmark.run_benchmark(named_build)
 if not _check(named_build_compatibility.compatible and int(named_build_benchmark.overall) == int(plain_build_benchmark.overall),"Saved build names and timestamps must not affect compatibility or benchmark results"):
  quit(1)
  return
 var ram_purchase_preview: Dictionary = compatibility.preview_item(expanded_am5_build,catalog.get_item("ram_64_ddr5_6400"))
 if not _check(bool(ram_purchase_preview.get("applicable",false)) and bool(ram_purchase_preview.get("compatible",false)) and int(ram_purchase_preview.get("memory_capacity_gb",0)) == 96,"Shop compatibility preview should simulate adding a second RAM kit to the current build"):
  quit(1)
  return
 var wrong_socket_preview: Dictionary = compatibility.preview_item(expanded_am5_build,catalog.get_item("cpu_i7_14700k"))
 if not _check(bool(wrong_socket_preview.get("applicable",false)) and not bool(wrong_socket_preview.get("compatible",true)) and not wrong_socket_preview.get("errors",[]).is_empty(),"Shop compatibility preview should flag a CPU with the wrong socket before purchase"):
  quit(1)
  return
 var storage_purchase_preview: Dictionary = compatibility.preview_item(expanded_am5_build,catalog.get_item("ssd_sn850x_1tb"))
 if not _check(bool(storage_purchase_preview.get("compatible",false)),"Shop compatibility preview should allow an additional NVMe drive while M.2 slots remain available"):
  quit(1)
  return
 var peripheral_preview: Dictionary = compatibility.preview_item(expanded_am5_build,catalog.get_item("monitor_lg_27gs95qe"))
 if not _check(not bool(peripheral_preview.get("applicable",true)) and bool(peripheral_preview.get("compatible",false)),"Peripheral purchases should bypass internal PC component compatibility checks"):
  quit(1)
  return
 var expanded_intel_build: Dictionary = {"cpu":catalog.get_item("cpu_i7_14700k"),"motherboard":catalog.get_item("mb_z790_strix"),"gpu":catalog.get_item("gpu_rx7900gre"),"ram":[catalog.get_item("ram_64_ddr5_6400")],"storage":[catalog.get_item("ssd_sn850x_1tb")],"case":catalog.get_item("case_fractal_north_xl"),"psu":catalog.get_item("psu_rm850e"),"cooler":catalog.get_item("aio_arctic_360"),"fan":[catalog.get_item("fan_noctua_a12x25")]}
 if not _check(compatibility.validate(expanded_intel_build).compatible,"New Intel 14th-gen, Z790, Radeon RX 7900 GRE and 360mm AIO parts should form a compatible build"):
  quit(1)
  return
 var expanded_am4_build: Dictionary = {"cpu":catalog.get_item("cpu_r5_5600"),"motherboard":catalog.get_item("mb_b550m_mortar"),"gpu":catalog.get_item("gpu_rtx4060ti_16"),"ram":[catalog.get_item("ram_32_ddr4_3600")],"storage":[catalog.get_item("ssd_mx500_1tb")],"case":catalog.get_item("case_hyte_y60"),"psu":catalog.get_item("psu_focus_gx650"),"cooler":catalog.get_item("cooler_pa120"),"fan":[catalog.get_item("fan_arctic_p14")]}
 if not _check(compatibility.validate(expanded_am4_build).compatible,"New Ryzen 5000, B550M, DDR4 and SATA SSD parts should form a compatible AM4 build"):
  quit(1)
  return
 var next_gen_build := {"cpu":catalog.get_item("cpu_r7_9700x"),"motherboard":catalog.get_item("mb_b850"),"gpu":catalog.get_item("gpu_rtx5070ti"),"ram":[catalog.get_item("ram_48_ddr5")],"storage":[catalog.get_item("ssd_sata_2tb")],"case":catalog.get_item("case_h7flow"),"psu":catalog.get_item("psu_850"),"cooler":catalog.get_item("aio_240"),"fan":[catalog.get_item("fan_t30")]}
 if not _check(compatibility.validate(next_gen_build).compatible,"New AM5, DDR5, SATA SSD and high-end GPU catalogue parts should form a compatible build"):
  quit(1)
  return
 var flagship_build := {"cpu":catalog.get_item("cpu_r9_9950x3d"),"motherboard":catalog.get_item("mb_x870e_taichi"),"gpu":catalog.get_item("gpu_rtx5080"),"ram":[catalog.get_item("ram_96_ddr5")],"storage":[catalog.get_item("ssd_4tb_990evo")],"case":catalog.get_item("case_phanteks_nv7"),"psu":catalog.get_item("psu_1000_atx31"),"cooler":catalog.get_item("aio_420"),"fan":[catalog.get_item("fan_lianli_sl")]}
 if not _check(compatibility.validate(flagship_build).compatible,"Flagship AM5, RTX 5080, NVMe and high-capacity PSU configuration should be compatible"):
  quit(1)
  return
 var memory_capacity_build: Dictionary = build.duplicate(true)
 memory_capacity_build.cpu = catalog.get_item("cpu_r5_7600")
 memory_capacity_build.motherboard = catalog.get_item("mb_b650")
 memory_capacity_build.ram = [catalog.get_item("ram_96_ddr5"),catalog.get_item("ram_96_ddr5")]
 var memory_capacity_result: Dictionary = compatibility.validate(memory_capacity_build)
 if not _check(not memory_capacity_result.compatible and memory_capacity_result.memory_capacity_gb == 192,"Motherboard memory-capacity limits must reject oversized RAM configurations"):
  quit(1)
  return
 var memory_speed_build: Dictionary = build.duplicate(true)
 memory_speed_build.cpu = catalog.get_item("cpu_r5_7600")
 var speed_limited_board: Dictionary = catalog.get_item("mb_b650").duplicate(true)
 speed_limited_board.max_memory_speed_mhz = 6000
 memory_speed_build.motherboard = speed_limited_board
 memory_speed_build.ram = [catalog.get_item("ram_renegade_32")]
 var memory_speed_result: Dictionary = compatibility.validate(memory_speed_build)
 if not _check(memory_speed_result.compatible and memory_speed_result.memory_speed_mhz == 7200 and _has_warning(memory_speed_result,"сниженной частоте"),"RAM speed above board specification should warn about downclocking without blocking the build"):
  quit(1)
  return
 var eps_build: Dictionary = {"cpu":catalog.get_item("cpu_r9_9950x3d"),"motherboard":catalog.get_item("mb_x870e_hero"),"gpu":catalog.get_item("gpu_rtx4070s"),"ram":[catalog.get_item("ram_32_ddr5")],"storage":[catalog.get_item("ssd_1tb")],"case":catalog.get_item("case_h7flow"),"psu":catalog.get_item("psu_850"),"cooler":catalog.get_item("cooler_pa120")}
 var eps_ok: Dictionary = compatibility.validate(eps_build)
 if not _check(eps_ok.compatible and eps_ok.cpu_eps_8pin_required == 2 and eps_ok.psu_cpu_eps_8pin_count == 2,"High-power CPU, dual-EPS motherboard and PSU should pass CPU power validation"):
  quit(1)
  return
 var eps_weak_board: Dictionary = eps_build.duplicate(true)
 eps_weak_board.motherboard = eps_weak_board.motherboard.duplicate(true)
 eps_weak_board.motherboard.cpu_eps_8pin_slots = 1
 if not _check(not compatibility.validate(eps_weak_board).compatible and _has_compatibility_error(compatibility.validate(eps_weak_board),"CPU EPS"),"Motherboard with insufficient CPU EPS sockets must reject a high-power CPU"):
  quit(1)
  return
 var eps_weak_psu: Dictionary = eps_build.duplicate(true)
 eps_weak_psu.psu = eps_weak_psu.psu.duplicate(true)
 eps_weak_psu.psu.cpu_eps_8pin_count = 1
 if not _check(not compatibility.validate(eps_weak_psu).compatible and _has_compatibility_error(compatibility.validate(eps_weak_psu),"CPU EPS"),"PSU with insufficient CPU EPS cables must reject a high-power CPU"):
  quit(1)
  return
 var lga1851_build: Dictionary = {"cpu":catalog.get_item("cpu_ultra9_285k"),"motherboard":catalog.get_item("mb_z890_aorus_elite"),"gpu":catalog.get_item("gpu_rtx5070"),"ram":[catalog.get_item("ram_32_ddr5")],"storage":[catalog.get_item("ssd_2tb_990evo_plus")],"case":catalog.get_item("case_phanteks_nv5"),"psu":catalog.get_item("psu_vertex_gx1200"),"cooler":catalog.get_item("aio_lianli_galahad2")}
 if not _check(compatibility.validate(lga1851_build).compatible,"New Intel LGA1851 platform should pass socket, memory and power checks"):
  quit(1)
  return
 var cooler_fit_build: Dictionary = build.duplicate(true)
 cooler_fit_build.case = catalog.get_item("case_torrent_compact")
 cooler_fit_build.cooler = catalog.get_item("cooler_nh_d15")
 var cooler_fit_result: Dictionary = compatibility.validate(cooler_fit_build)
 if not _check(not cooler_fit_result.compatible and _has_compatibility_error(cooler_fit_result,"Высота кулера"),"A tall air cooler must be rejected when it exceeds case clearance"):
  quit(1)
  return
 var radiator_fit_build: Dictionary = build.duplicate(true)
 radiator_fit_build.case = catalog.get_item("case_torrent_compact")
 radiator_fit_build.cooler = catalog.get_item("aio_360")
 var radiator_fit_result: Dictionary = compatibility.validate(radiator_fit_build)
 if not _check(not radiator_fit_result.compatible and _has_compatibility_error(radiator_fit_result,"Радиатор СЖО"),"An oversized AIO radiator must be rejected when the case cannot mount it"):
  quit(1)
  return
 var airflow_low_build: Dictionary = build.duplicate(true)
 airflow_low_build.fan = [catalog.get_item("fan_f12")]
 var airflow_high_build: Dictionary = build.duplicate(true)
 airflow_high_build.fan = [catalog.get_item("fan_t30"),catalog.get_item("fan_t30"),catalog.get_item("fan_t30")]
 var airflow_low_result: Dictionary = benchmark.run_benchmark(airflow_low_build)
 var airflow_high_result: Dictionary = benchmark.run_benchmark(airflow_high_build)
 if not _check(airflow_high_result.case_airflow_cfm > airflow_low_result.case_airflow_cfm and airflow_high_result.estimated_cpu_temp < airflow_low_result.estimated_cpu_temp and airflow_high_result.airflow_bonus > airflow_low_result.airflow_bonus,"Higher aggregate fan airflow should improve cooling and reduce CPU temperature"):
  quit(1)
  return
 var native_connector_result: Dictionary = compatibility.validate(flagship_build)
 if not _check(native_connector_result.compatible and native_connector_result.gpu_power_12vhpwr and native_connector_result.psu_native_12vhpwr,"Native 12VHPWR power supply should connect to a modern flagship GPU"):
  quit(1)
  return
 var adapter_build: Dictionary = {"cpu":catalog.get_item("cpu_r5_7600"),"motherboard":catalog.get_item("mb_b650"),"gpu":catalog.get_item("gpu_rtx4070ti"),"ram":catalog.get_item("ram_32_ddr5"),"storage":catalog.get_item("ssd_1tb"),"case":catalog.get_item("case_h7flow"),"psu":catalog.get_item("psu_750"),"cooler":catalog.get_item("cooler_pa120")}
 var adapter_result: Dictionary = compatibility.validate(adapter_build)
 if not _check(adapter_result.compatible and _has_warning(adapter_result,"переходник"),"Three available PCIe cables should support a 12VHPWR GPU through its adapter with a warning"):
  quit(1)
  return
 adapter_build.psu = catalog.get_item("psu_650")
 var missing_gpu_power: Dictionary = compatibility.validate(adapter_build)
 if not _check(not missing_gpu_power.compatible and _has_compatibility_error(missing_gpu_power,"разъёмов питания"),"A PSU without enough GPU power connectors must be rejected"):
  quit(1)
  return
 var weak_power_build: Dictionary = flagship_build.duplicate(true)
 weak_power_build.psu = catalog.get_item("psu_550")
 if not _check(not compatibility.validate(weak_power_build).compatible,"A high-end GPU build must reject an undersized power supply"):
  quit(1)
  return
 var save_manager_script = load("res://scripts/systems/save_manager.gd")
 var save_manager = save_manager_script.new()
 if not _check(save_manager.level_up_reward(2) == 500 and save_manager.level_up_reward(5) == 950,"Career level milestones should award increasing cash bonuses"):
  quit(1)
  return
 save_manager.data = save_manager.defaults()
 save_manager.data.completed_orders = 10
 save_manager.data.level = 3
 save_manager.data.reputation = 50
 save_manager.data.five_star_orders = 5
 save_manager.data.maintenance_orders_completed = 10
 var earned_achievements: Array[Dictionary] = save_manager.update_career_achievements()
 if not _check(earned_achievements.size() == 6,"Career statistics should unlock all six milestone achievements"):
  quit(1)
  return
 if not _check(int(save_manager.data.achievement_rewards_earned) == 3300 and int(save_manager.data.money) == 5800,"Achievement rewards should be paid once and tracked separately"):
  quit(1)
  return
 if not _check(save_manager.update_career_achievements().is_empty(),"Unlocked career achievements must not pay out twice"):
  quit(1)
  return
 save_manager.free()
 var game_profile: Dictionary = benchmark.run_benchmark(build,"gaming")
 var render_profile: Dictionary = benchmark.run_benchmark(build,"render")
 var stress_profile: Dictionary = benchmark.run_benchmark(build,"stress")
 if not _check(game_profile.profile == "gaming" and game_profile.gaming > render_profile.gaming,"Gaming profile should prioritize graphics performance"):
  quit(1)
  return
 if not _check(render_profile.profile_name == "Рендеринг" and render_profile.productivity > game_profile.productivity,"Rendering profile should prioritize productivity workload"):
  quit(1)
  return
 var balanced_profile: Dictionary = benchmark.run_benchmark(build,"balanced")
 var invalid_profile: Dictionary = benchmark.run_benchmark(build,"not_a_profile")
 if not _check(invalid_profile.profile == "balanced","Unknown benchmark profiles should safely fall back to balanced mode"):
  quit(1)
  return
 if not _check(stress_profile.estimated_power_watts > balanced_profile.estimated_power_watts and stress_profile.estimated_cpu_temp > balanced_profile.estimated_cpu_temp and stress_profile.estimated_gpu_temp > balanced_profile.estimated_gpu_temp,"Stress profile should increase system load, power draw and component temperatures"):
  quit(1)
  return
 var score = benchmark.run_benchmark(build)
 var tuned_build: Dictionary = build.duplicate(true)
 tuned_build.overclock = {"cpu":5.0,"gpu":8.0}
 var tuned_score: Dictionary = benchmark.run_benchmark(tuned_build)
 if not _check(tuned_score.overall > score.overall and tuned_score.estimated_power_watts > score.estimated_power_watts and tuned_score.overclock_stable,"Moderate CPU/GPU overclocking should improve performance while increasing power draw safely"):
  quit(1)
  return
 var extreme_build: Dictionary = build.duplicate(true)
 extreme_build.overclock = {"cpu":15.0,"gpu":20.0}
 var extreme_score: Dictionary = benchmark.run_benchmark(extreme_build)
 if not _check(not extreme_score.overclock_stable and extreme_score.overall < tuned_score.overall and _has_fault(extreme_score,"слишком сильно"),"Extreme overclocking should trigger instability diagnostics and reduce the result"):
  quit(1)
  return
 var reset_build: Dictionary = build.duplicate(true)
 reset_build.overclock = {"cpu":0.0,"gpu":0.0}
 var reset_score: Dictionary = benchmark.run_benchmark(reset_build)
 if not _check(reset_score.overall == score.overall and reset_score.estimated_power_watts == score.estimated_power_watts,"Resetting overclock should restore stock performance and power draw"):
  quit(1)
  return
 if not _check(score.overall > 5500,"Expected starter PC benchmark to pass entry gaming order"):
   quit(1)
   return
 if not _check(score.estimated_fps_1440p > 0 and score.estimated_fps_4k > 0,"Expected resolution FPS estimates"):
   quit(1)
   return
 var clean_build: Dictionary = build.duplicate(true)
 clean_build.cooler = catalog.get_item("cooler_pa120")
 clean_build.maintenance = {"dust":0.0,"paste_quality":1.0}
 var clean_thermal = benchmark.run_benchmark(clean_build)
 var dirty_build: Dictionary = clean_build.duplicate(true)
 dirty_build.maintenance = {"dust":80.0,"paste_quality":0.25}
 var dirty_thermal = benchmark.run_benchmark(dirty_build)
 if not _check(dirty_thermal.estimated_cpu_temp > clean_thermal.estimated_cpu_temp,"Dust and degraded thermal paste should increase CPU temperature"):
  quit(1)
  return
 if not _check(dirty_thermal.estimated_gpu_temp > clean_thermal.estimated_gpu_temp,"Dust buildup should increase GPU temperature"):
  quit(1)
  return
 dirty_build.maintenance = {"dust":0.0,"paste_quality":1.0}
 var serviced_thermal = benchmark.run_benchmark(dirty_build)
 if not _check(serviced_thermal.estimated_cpu_temp == clean_thermal.estimated_cpu_temp and serviced_thermal.estimated_gpu_temp == clean_thermal.estimated_gpu_temp,"Cleaning and thermal paste replacement should restore baseline temperatures"):
  quit(1)
  return
 var healthy_build: Dictionary = build.duplicate(true)
 healthy_build.maintenance = {"dust":0.0,"paste_quality":1.0,"health":{"cpu":100.0,"gpu":100.0,"storage":100.0}}
 var worn_build: Dictionary = healthy_build.duplicate(true)
 worn_build.maintenance = {"dust":0.0,"paste_quality":1.0,"health":{"cpu":55.0,"gpu":55.0,"storage":55.0}}
 var healthy_score = benchmark.run_benchmark(healthy_build)
 var worn_score = benchmark.run_benchmark(worn_build)
 if not _check(worn_score.overall < healthy_score.overall,"Component wear should reduce benchmark performance"):
  quit(1)
  return
 if not _check(worn_score.damaged_components.size() == 3,"Diagnostics should identify worn CPU, GPU and storage"):
  quit(1)
  return
 if not _check(worn_score.fault_details.size() == 3 and worn_score.fault_details[0].contains("CPU"),"Diagnostics should explain each worn component"):
  quit(1)
  return
 var repaired_build: Dictionary = worn_build.duplicate(true)
 repaired_build.maintenance = {"dust":0.0,"paste_quality":1.0,"health":{"cpu":100.0,"gpu":100.0,"storage":100.0}}
 var repaired_score = benchmark.run_benchmark(repaired_build)
 if not _check(repaired_score.overall == healthy_score.overall and repaired_score.damaged_components.is_empty(),"Restored component health should clear faults and restore benchmark performance"):
  quit(1)
  return
 var empty_fault_build: Dictionary = {"maintenance":{"health":{"cpu":10.0,"gpu":10.0,"storage":10.0}}}
 if not _check(benchmark.run_benchmark(empty_fault_build).damaged_components.is_empty(),"Diagnostics must not report faults for components that are not installed"):
  quit(1)
  return
 var clean_hot_build: Dictionary = {"cpu":catalog.get_item("cpu_r9_7950x"),"gpu":catalog.get_item("gpu_rtx4090"),"cooler":{"max_tdp":100},"maintenance":{"dust":0.0,"paste_quality":1.0}}
 var overheated_build: Dictionary = clean_hot_build.duplicate(true)
 overheated_build.maintenance = {"dust":100.0,"paste_quality":0.0}
 var clean_hot_result = benchmark.run_benchmark(clean_hot_build)
 var overheated_result = benchmark.run_benchmark(overheated_build)
 if not _check(overheated_result.thermal_throttle_percent > 0,"Critical component temperatures should activate thermal throttling"):
  quit(1)
  return
 if not _check(overheated_result.overall < clean_hot_result.overall,"Thermal throttling should reduce benchmark performance"):
  quit(1)
  return
 if not _check(score.estimated_power_watts == compatibility.estimate_power(build) and score.estimated_gpu_temp > 0,"Benchmark power estimate must match PSU sizing and include thermal estimates"):
   quit(1)
   return
 if not _check(score.wall_power_watts >= score.estimated_power_watts and score.monthly_energy_cost > 0,"Benchmark should account for PSU conversion losses and estimated electricity cost"):
  quit(1)
  return
 var high_load_build: Dictionary = build.duplicate(true)
 high_load_build.cpu = catalog.get_item("cpu_r9_7950x")
 high_load_build.motherboard = catalog.get_item("mb_b650")
 high_load_build.gpu = catalog.get_item("gpu_rtx4090")
 high_load_build.ram = catalog.get_item("ram_32_ddr5")
 high_load_build.psu = catalog.get_item("psu_1000")
 high_load_build.case = catalog.get_item("case_4000d")
 high_load_build.cooler = catalog.get_item("cooler_darkrock4")
 var high_load_compatibility: Dictionary = compatibility.validate(high_load_build)
 var high_load_benchmark: Dictionary = benchmark.run_benchmark(high_load_build)
 if not _check(high_load_compatibility.compatible and float(high_load_compatibility.psu_load_percent) > 85.0 and not high_load_compatibility.warnings.is_empty(),"A PSU near its rated capacity should trigger a power-headroom warning"):
  quit(1)
  return
 if not _check(float(high_load_benchmark.psu_load_percent) > 85.0 and high_load_benchmark.psu_headroom_watts == 130 and _has_fault(high_load_benchmark,"блок питания загружен"),"Benchmark diagnostics should expose PSU load, headroom and high-load fault"):
  quit(1)
  return
 build.motherboard = catalog.get_item("mb_b650")
 if not _check(not compatibility.validate(build).compatible,"Expected CPU socket mismatch"):
   quit(1)
   return
 build.motherboard = catalog.get_item("mb_b660_d4")
 build.cpu = catalog.get_item("cpu_i7_14700k")
 if not _check(not compatibility.validate(build).compatible,"Expected CPU memory-controller mismatch"):
   quit(1)
   return
 build.cpu = catalog.get_item("cpu_i5_12400f")
 build.ram = [catalog.get_item("ram_32_ddr5"),catalog.get_item("ram_32_ddr5")]
 if not _check(not compatibility.validate(build).compatible,"Expected RAM generation mismatch"):
  quit(1)
  return
 build.cpu = catalog.get_item("cpu_i5_12400f")
 build.motherboard = catalog.get_item("mb_b660_d4")
 build.ram = [catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4")]
 if not _check(compatibility.validate(build).compatible,"Expected two compatible RAM modules to pass"):
  quit(1)
  return
 build.ram = [catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4")]
 if not _check(not compatibility.validate(build).compatible,"Expected more than four RAM modules to fail"):
  quit(1)
  return
 build.ram = catalog.get_item("ram_16_ddr4")
 if not _check(compatibility.validate(build).compatible,"Expected single DDR4 module to remain compatible"):
  quit(1)
  return
 build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("hdd_4tb")]
 if not _check(compatibility.validate(build).compatible,"Expected multiple storage drives to pass"):
  quit(1)
  return
 build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("ssd_2tb"),catalog.get_item("hdd_4tb"),catalog.get_item("ssd_sata_2tb"),catalog.get_item("ssd_mx500_2tb"),catalog.get_item("hdd_16tb_exos")]
 if not _check(compatibility.validate(build).compatible,"Two M.2 drives and four SATA drives should use all six available motherboard storage slots"):
  quit(1)
  return
 build.storage.append(catalog.get_item("hdd_12tb_ironwolf"))
 if not _check(not compatibility.validate(build).compatible and _has_compatibility_error(compatibility.validate(build),"Недостаточно портов SATA"),"A seventh drive must fail when it exceeds the board SATA port count"):
  quit(1)
  return
 build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("ssd_2tb"),catalog.get_item("ssd_500gb"),catalog.get_item("hdd_4tb")]
 if not _check(not compatibility.validate(build).compatible,"Expected three NVMe drives to exceed two M.2 slots"):
  quit(1)
  return
 build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("ssd_2tb"),catalog.get_item("hdd_4tb")]
 if not _check(compatibility.validate(build).compatible,"Expected two NVMe drives and one SATA drive to pass"):
  quit(1)
  return
 var limited_board: Dictionary = catalog.get_item("mb_b660_d4").duplicate(true)
 limited_board.m2_slots = 1
 if not _check(not compatibility.storage_slot_errors(limited_board,build.storage).is_empty(),"Expected installation to reject a full M.2 slot layout"):
  quit(1)
  return
 limited_board.m2_slots = 2
 limited_board.sata_ports = 0
 if not _check(not compatibility.storage_slot_errors(limited_board,build.storage).is_empty(),"Expected installation to reject a missing SATA port"):
  quit(1)
  return
 var slot_summary: String = compatibility.storage_slot_summary(catalog.get_item("mb_b660_d4"),build.storage)
 if not _check(slot_summary == "M.2 2/2 • SATA 1/4","Expected live M.2 and SATA slot summary"):
  quit(1)
  return
 var expanded_board: Dictionary = catalog.get_item("mb_b660_d4").duplicate(true)
 expanded_board.m2_slots = 5
 expanded_board.sata_ports = 6
 var expanded_storage: Array[Dictionary] = []
 for nvme_test_index in range(5):
  expanded_storage.append(catalog.get_item("ssd_1tb"))
 for sata_test_index in range(6):
  expanded_storage.append(catalog.get_item("hdd_4tb"))
 var expanded_build: Dictionary = build.duplicate(true)
 expanded_build.motherboard = expanded_board
 expanded_build.storage = expanded_storage
 if not _check(compatibility.validate(expanded_build).compatible,"Boards with five M.2 and six SATA connectors should support all eleven drives"):
  quit(1)
  return
 expanded_build.storage.append(catalog.get_item("hdd_12tb_ironwolf"))
 if not _check(not compatibility.validate(expanded_build).compatible,"Storage compatibility must reject a drive beyond the motherboard's actual connector count"):
  quit(1)
  return
 build.storage = catalog.get_item("ssd_1tb")
 var one_drive_score = benchmark.run_benchmark(build).productivity
 build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("ssd_2tb")]
 if not _check(benchmark.run_benchmark(build).productivity > one_drive_score,"Additional storage should improve productivity score"):
  quit(1)
  return
 build.storage = catalog.get_item("ssd_1tb")
 build.cpu = catalog.get_item("cpu_r5_5600")
 build.motherboard = catalog.get_item("mb_b550")
 build.ram = catalog.get_item("ram_16_ddr4")
 build.case = {"form":"mATX","max_gpu":500}
 if not _check(not compatibility.validate(build).compatible,"Expected ATX board not to fit mATX case"):
   quit(1)
   return
 build.cpu = catalog.get_item("cpu_i5_12400f")
 build.motherboard = catalog.get_item("mb_b660_d4")
 build.case = {"form":"mATX","max_gpu":500}
 if not _check(compatibility.validate(build).compatible,"Expected mATX board to fit mATX case"):
  quit(1)
  return
 build.case = catalog.get_item("case_4000d")
 build.gpu = {"length":400,"tdp":115,"performance":7600}
 if not _check(not compatibility.validate(build).compatible,"Expected GPU clearance mismatch"):
   quit(1)
   return
 build.gpu = catalog.get_item("gpu_rtx4060")
 var no_pcie_board: Dictionary = catalog.get_item("mb_b660_d4").duplicate(true)
 no_pcie_board.pcie_x16_slots = 0
 build.motherboard = no_pcie_board
 if not _check(not compatibility.validate(build).compatible,"Expected GPU to require a PCIe x16 slot"):
  quit(1)
  return
 build.motherboard = catalog.get_item("mb_b660_d4")
 build.cpu = catalog.get_item("cpu_r9_7950x")
 build.motherboard = catalog.get_item("mb_b650")
 build.ram = catalog.get_item("ram_32_ddr5")
 build.gpu = catalog.get_item("gpu_rtx4090")
 build.psu = catalog.get_item("psu_650")
 if not _check(not compatibility.validate(build).compatible,"Expected insufficient PSU wattage"):
   quit(1)
   return
 build.psu = catalog.get_item("psu_1200")
 build.cooler = catalog.get_item("cooler_darkrock4")
 if not _check(compatibility.validate(build).compatible,"Expected cooler rated for 170W CPU to pass"):
   quit(1)
   return
 build.cooler = {"id":"cooler_test","category":"cooler","max_tdp":100}
 if not _check(not compatibility.validate(build).compatible,"Expected insufficient cooler thermal capacity"):
   quit(1)
   return
 build.cooler = {}
 var no_cooler_result = compatibility.validate(build)
 if not _check(no_cooler_result.compatible and no_cooler_result.warnings.size() > 0,"High-TDP CPU without cooler should show a warning"):
   quit(1)
   return
 var thermal_build := {"cpu":catalog.get_item("cpu_r9_7950x"),"gpu":catalog.get_item("gpu_rtx4090"),"cooler":{},"fan":{}}
 var no_cooling = benchmark.run_benchmark(thermal_build)
 thermal_build.cooler = catalog.get_item("cooler_darkrock4")
 var adequate_cooling = benchmark.run_benchmark(thermal_build)
 if not _check(adequate_cooling.estimated_cpu_temp < no_cooling.estimated_cpu_temp,"Adequate CPU cooler should reduce estimated CPU temperature"):
  quit(1)
  return
 thermal_build.cooler = {"id":"cooler_test","max_tdp":100}
 var weak_cooling = benchmark.run_benchmark(thermal_build)
 if not _check(weak_cooling.estimated_cpu_temp > adequate_cooling.estimated_cpu_temp,"Insufficient cooler capacity should increase estimated CPU temperature"):
  quit(1)
  return
 if not _check(_has_fault(weak_cooling,"кулер слабее"),"Weak cooler diagnosis should recommend a higher-capacity cooler"):
  quit(1)
  return
 var missing_cooler_result = benchmark.run_benchmark({"cpu":thermal_build.cpu,"gpu":thermal_build.gpu,"fan":[]})
 if not _check(_has_fault(missing_cooler_result,"кулер не установлен"),"Missing cooler diagnosis should explain the required action"):
  quit(1)
  return
 thermal_build.cooler = catalog.get_item("cooler_darkrock4")
 var no_fan_result = benchmark.run_benchmark(thermal_build)
 thermal_build.fan = [catalog.get_item("fan_af120"),catalog.get_item("fan_af120"),catalog.get_item("fan_af120")]
 var fan_result = benchmark.run_benchmark(thermal_build)
 if not _check(fan_result.estimated_cpu_temp < no_fan_result.estimated_cpu_temp,"Case fan should improve CPU airflow temperature estimate"):
  quit(1)
  return
 if not _check(fan_result.estimated_gpu_temp < no_fan_result.estimated_gpu_temp,"Case fan should improve GPU airflow temperature estimate"):
  quit(1)
  return
 if not _check(_has_fault(no_fan_result,"вентиляторы не установлены"),"Missing case airflow diagnosis should recommend intake and exhaust fans"):
  quit(1)
  return
 if not _check(fan_result.case_fan_count == 3 and fan_result.cooler_capacity_watts == 200,"Benchmark should expose cooling hardware details for diagnostics"):
  quit(1)
  return
 var single_fan_result = benchmark.run_benchmark({"cpu":thermal_build.cpu,"gpu":thermal_build.gpu,"cooler":thermal_build.cooler,"fan":[catalog.get_item("fan_af120")]})
 if not _check(fan_result.estimated_cpu_temp < single_fan_result.estimated_cpu_temp,"Additional case fans should improve CPU cooling"):
  quit(1)
  return
 thermal_build.gpu = {}
 var no_gpu_result = benchmark.run_benchmark(thermal_build)
 if not _check(no_gpu_result.estimated_gpu_temp >= 35 and no_gpu_result.estimated_gpu_temp <= 100,"Missing GPU should keep a sensible default temperature"):
  quit(1)
  return
 if not _check(no_gpu_result.estimated_cpu_temp >= 35 and no_gpu_result.estimated_cpu_temp <= 105,"CPU temperature estimate must stay within safe display bounds"):
  quit(1)
  return

 var seen_ids := {}
 for product in catalog.all_items():
  if not _check(not seen_ids.has(product.id),"Duplicate catalogue id: " + str(product.id)):
    quit(1)
    return
  if not _check(int(product.get("price",0)) > 0,"Every catalogue item needs a price"):
    quit(1)
    return
  seen_ids[product.id] = true
 if not _check(catalog.all_items().size() >= 75,"Expected expanded catalogue"):
   quit(1)
   return
 var workshop_script = load("res://scripts/workshop/workshop.gd")
 var workshop_guard = workshop_script.new()
 if not _check(workshop_guard._quality_msaa_mode("low") == Viewport.MSAA_DISABLED and workshop_guard._quality_msaa_mode("medium") == Viewport.MSAA_2X and workshop_guard._quality_msaa_mode("high") == Viewport.MSAA_4X and workshop_guard._quality_msaa_mode("ultra") == Viewport.MSAA_8X,"Graphics presets should map to progressively stronger 3D anti-aliasing modes"):
  quit(1)
  return
 var save_manager_autoload: Node = root.get_node("SaveManager")
 var original_workbench_save: Dictionary = save_manager_autoload.get("data").duplicate(true)
 var test_workbench_save: Dictionary = original_workbench_save.duplicate(true)
 test_workbench_save["inventory"] = ["gpu_rtx4090","gpu_rtx4090","invalid_catalogue_id"]
 save_manager_autoload.set("data",test_workbench_save)
 var sandbox_workbench_ids: Array[String] = workshop_guard._workbench_item_ids()
 var duplicate_gpu_count := 0
 for workbench_item_id in sandbox_workbench_ids:
  if workbench_item_id == "gpu_rtx4090":
   duplicate_gpu_count += 1
 save_manager_autoload.set("data",original_workbench_save)
 if not _check(sandbox_workbench_ids.size() == 9 and duplicate_gpu_count == 2 and sandbox_workbench_ids.size() < catalog.all_items().size(),"Sandbox should keep the workbench lightweight and spawn only starter plus purchased items while preserving duplicate purchases"):
  quit(1)
  return
 if not _check(not workshop_guard._has_installed_component("invalid") and not workshop_guard._has_installed_component(42),"Repair helpers must reject malformed component slots"):
  quit(1)
  return
 if not _check(workshop_guard._has_installed_component(catalog.get_item("cpu_i5_12400f")) and workshop_guard._has_installed_component([catalog.get_item("ram_16_ddr4")]),"Repair helpers must accept installed component dictionaries and arrays"):
  quit(1)
  return
 var game_state = load("res://scripts/systems/game_state.gd").new()
 game_state.active_order = {"type":"build","title":"Temporary order"}
 game_state.new_build()
 if not _check(game_state.active_order.is_empty(),"Starting a fresh workshop build should clear any previous active customer order"):
  quit(1)
  return
 game_state.current_build["cpu"] = catalog.get_item("cpu_i5_12400f")
 var accepted_build_order: Dictionary = {"type":"build","title":"Test customer build","budget":1200}
 game_state.prepare_build_order(accepted_build_order)
 if not _check(str(game_state.active_order.get("title","")) == "Test customer build" and game_state.current_build.get("cpu",{}).is_empty(),"Accepting a build contract should clear old PC parts while preserving the newly accepted customer order"):
  quit(1)
  return
 var career_profiles: Dictionary = {}
 for order_template in game_state.ORDER_TEMPLATES:
  var selected_profile: String = game_state.order_benchmark_profile(order_template)
  career_profiles[selected_profile] = true
  if not _check(not game_state.order_benchmark_profile_label(order_template).is_empty(),"Every generated career contract should explain its benchmark workload"):
   quit(1)
   return
 if not _check(game_state.ORDER_TEMPLATES.size() >= 8 and career_profiles.has("gaming") and career_profiles.has("render") and career_profiles.has("balanced") and career_profiles.has("stress"),"Career should offer varied contracts with gaming, rendering, balanced and stress-test workloads"):
  quit(1)
  return
 if not _check(game_state.order_benchmark_profile({"benchmark_profile":"unknown"}) == "balanced","Unknown contract benchmark profiles must safely fall back to balanced"):
  quit(1)
  return
 if not _check(game_state.order_benchmark_profile({"benchmark_profile":"rendering"}) == "render","Legacy rendering profile labels must normalize to the benchmark render key"):
  quit(1)
  return
 var thermal_limits := {"max_cpu_temp":80,"max_gpu_temp":82,"max_power_watts":700}
 var within_thermal_limits: Dictionary = game_state.validate_order_thermals(thermal_limits,{"estimated_cpu_temp":75,"estimated_gpu_temp":79,"estimated_power_watts":650})
 if not _check(bool(within_thermal_limits.passed) and within_thermal_limits.errors.is_empty(),"A build inside all client thermal and power limits should pass"):
  quit(1)
  return
 var outside_thermal_limits: Dictionary = game_state.validate_order_thermals(thermal_limits,{"estimated_cpu_temp":84,"estimated_gpu_temp":88,"estimated_power_watts":760})
 if not _check(not bool(outside_thermal_limits.passed) and outside_thermal_limits.errors.size() == 3,"A build exceeding CPU, GPU and power limits should fail with all three reasons"):
  quit(1)
  return
 if not _check(game_state.order_thermal_requirements(thermal_limits).size() == 3,"Career contract briefing should expose every extra thermal and power target"):
  quit(1)
  return
 var fps_targets := {"minimum_fps_1440p":90,"minimum_fps_4k":75}
 var fps_pass: Dictionary = game_state.validate_order_frame_rate(fps_targets,{"estimated_fps_1440p":100,"estimated_fps_4k":80})
 if not _check(bool(fps_pass.passed) and fps_pass.errors.is_empty(),"A build meeting 1440p and 4K frame-rate targets should pass"):
  quit(1)
  return
 var fps_fail: Dictionary = game_state.validate_order_frame_rate(fps_targets,{"estimated_fps_1440p":80,"estimated_fps_4k":60})
 if not _check(not bool(fps_fail.passed) and fps_fail.errors.size() == 2,"A build below both frame-rate targets should fail with both details"):
  quit(1)
  return
 if not _check(game_state.order_frame_rate_requirements(fps_targets).size() == 2,"Career order briefing should list all frame-rate targets"):
  quit(1)
  return
 game_state.active_order = {"required":["cpu","motherboard"]}
 if not _check(not game_state.build_complete_for_order(),"Empty build must not pass an order"):
   quit(1)
   return
 game_state.current_build.cpu = catalog.get_item("cpu_i5_12400f")
 game_state.current_build.motherboard = catalog.get_item("mb_b660_d4")
 if not _check(game_state.build_complete_for_order(),"Required installed components should pass the order slot check"):
   quit(1)
   return
 game_state.active_order = {"required":["cpu","motherboard","ram"]}
 game_state.current_build.ram = [catalog.get_item("ram_16_ddr4"),catalog.get_item("ram_16_ddr4")]
 if not _check(game_state.build_complete_for_order(),"An array of installed RAM modules should satisfy the order slot"):
  quit(1)
  return
 var single_ram_cost := int(catalog.get_item("ram_16_ddr4").price)
 if not _check(game_state.build_cost() >= single_ram_cost * 2,"Build cost should include every RAM module"):
  quit(1)
  return
 if not _check(game_state.build_performance() >= 1800,"Build performance should include both RAM modules"):
  quit(1)
  return
 game_state.current_build.storage = catalog.get_item("ssd_1tb")
 var one_drive_build_score: int = game_state.build_performance()
 game_state.current_build.storage = [catalog.get_item("ssd_1tb"),catalog.get_item("ssd_2tb")]
 if not _check(game_state.build_performance() > one_drive_build_score,"Build performance should include additional storage drives"):
  quit(1)
  return
 if not _check(game_state.build_cost() >= single_ram_cost * 2 + int(catalog.get_item("ssd_1tb").price) + int(catalog.get_item("ssd_2tb").price),"Build cost should include all storage drives"):
  quit(1)
  return
 game_state.active_order = {"type":"maintenance","severity":"standard","task":"clean_dust","hardware_profile":"intel_ddr4"}
 game_state.prepare_maintenance_build()
 if not _check(compatibility.validate(game_state.current_build).compatible,"Prebuilt customer PC should be compatible before maintenance"):
  quit(1)
  return
 if not _check(not game_state.maintenance_task_complete("clean_dust",game_state.current_build),"Dust maintenance order should fail while the case is dusty"):
  quit(1)
  return
 if not _check(game_state.maintenance_task_status("clean_dust",game_state.current_build).contains("58%"),"Maintenance status should show current dust percentage"):
  quit(1)
  return
 game_state.current_build.maintenance.dust = 0.0
 if not _check(game_state.maintenance_task_complete("clean_dust",game_state.current_build),"Dust maintenance order should pass after cleaning"):
  quit(1)
  return
 game_state.current_build.maintenance.paste_quality = 1.0
 if not _check(game_state.maintenance_task_status("replace_paste",game_state.current_build).contains("100%"),"Thermal paste progress should show 100 percent after replacement"):
  quit(1)
  return
 if not _check(game_state.maintenance_task_complete("replace_paste",game_state.current_build),"Thermal paste order should pass after replacement"):
  quit(1)
  return
 game_state.current_build.maintenance.health.cpu = 100.0
 if not _check(game_state.maintenance_task_complete("repair_cpu",game_state.current_build),"CPU repair order should pass at full health"):
  quit(1)
  return
 game_state.current_build.maintenance.health.gpu = 64.0
 if not _check(not game_state.maintenance_task_complete("repair_gpu",game_state.current_build),"GPU repair order should fail while the GPU is worn"):
  quit(1)
  return
 game_state.current_build.maintenance.health.gpu = 100.0
 if not _check(game_state.maintenance_task_complete("repair_gpu",game_state.current_build),"GPU repair order should pass at full health"):
  quit(1)
  return
 game_state.current_build.maintenance.health.storage = 100.0
 if not _check(game_state.maintenance_task_complete("repair_storage",game_state.current_build),"Storage repair order should pass at full health"):
  quit(1)
  return
 if not _check(not game_state.maintenance_task_complete("repair_storage",{"maintenance":{"health":{"storage":100.0}}}),"Repair order must not pass when target hardware is absent"):
  quit(1)
  return
 if not _check(not game_state.maintenance_task_complete("repair_cpu",{"cpu":"invalid","maintenance":{"health":{"cpu":100.0}}}),"Repair order must reject malformed component slots"):
  quit(1)
  return
 game_state.active_order = {"type":"maintenance","severity":"light"}
 game_state.prepare_maintenance_build()
 var light_profile: Dictionary = game_state.current_build.maintenance
 if not _check(is_equal_approx(float(light_profile.dust),32.0) and is_equal_approx(float(light_profile.health.cpu),78.0),"Light maintenance contracts should generate less damaged customer PCs"):
  quit(1)
  return
 game_state.active_order = {"type":"maintenance","severity":"severe"}
 game_state.prepare_maintenance_build()
 var severe_profile: Dictionary = game_state.current_build.maintenance
 if not _check(float(severe_profile.dust) > float(light_profile.dust) and float(severe_profile.health.cpu) < float(light_profile.health.cpu) and float(severe_profile.paste_quality) < float(light_profile.paste_quality),"Severe maintenance contracts should generate more damaged customer PCs"):
  quit(1)
  return
 if not _check(compatibility.validate(game_state.current_build).compatible,"Customer PC profiles must preserve hardware compatibility"):
  quit(1)
  return
 var hardware_profile_ids: Array[String] =  game_state.maintenance_hardware_profile_options()
 var seen_customer_cpus: Array[String] = []
 for hardware_profile_id in hardware_profile_ids:
  game_state.active_order = {"type":"maintenance","severity":"standard","hardware_profile":hardware_profile_id}
  game_state.prepare_maintenance_build()
  var customer_build: Dictionary = game_state.current_build
  var customer_compatibility: Dictionary = compatibility.validate(customer_build)
  if not _check(customer_compatibility.compatible,"Every generated customer hardware platform must be compatible: " + hardware_profile_id):
   quit(1)
   return
  var customer_cpu_id := str(customer_build.cpu.get("id",""))
  if not _check(not seen_customer_cpus.has(customer_cpu_id),"Customer hardware profiles should use distinct CPU platforms"):
   quit(1)
   return
  seen_customer_cpus.append(customer_cpu_id)
  if not _check(not customer_build.storage.is_empty() and not customer_build.ram.is_empty() and not customer_build.fan.is_empty(),"Customer hardware profiles should include varied RAM, storage and cooling hardware"):
   quit(1)
   return
  var hardware_details: Dictionary = game_state.maintenance_hardware_profile(hardware_profile_id)
  if not _check(not str(hardware_details.get("label","")).is_empty(),"Every customer hardware platform should have a readable label"):
   quit(1)
   return
 if not _check(not game_state.maintenance_profile_options(1).has("severe") and game_state.maintenance_profile_options(4).has("severe"),"Severe maintenance contracts should unlock at career level four"):
  quit(1)
  return
 if not _check(game_state.maintenance_order_reward(200,"light") == 200 and game_state.maintenance_order_reward(200,"severe") == 320,"Maintenance rewards should scale with contract difficulty"):
  quit(1)
  return
 if not _check(game_state.order_reputation_reward({"type":"maintenance","severity":"light"}) == 3 and game_state.order_reputation_reward({"type":"maintenance","severity":"standard"}) == 5 and game_state.order_reputation_reward({"type":"maintenance","severity":"severe"}) == 8,"Workshop reputation should reward harder maintenance jobs more generously"):
  quit(1)
  return
 if not _check(game_state.order_reputation_reward({"type":"build"}) == 5,"Standard build contracts should grant a consistent reputation reward"):
  quit(1)
  return
 if not _check(game_state.order_quality_bonus(100,3) == 0 and game_state.order_quality_bonus(100,4) == 5 and game_state.order_quality_bonus(100,5) == 10,"Customer satisfaction should add a 5% or 10% bonus for four- and five-star work"):
  quit(1)
  return
 var review_order := {"type":"build","minimum_score":5000,"budget":1500,"reward":300}
 var review_build := {"cpu":{"price":300},"gpu":{"price":500}}
 var excellent_review: Dictionary = game_state.customer_review_for_order(review_order,review_build,{"overall":10000,"estimated_cpu_temp":55,"estimated_gpu_temp":60},{"compatible":true,"warnings":[]})
 if not _check(int(excellent_review.rating) == 5 and int(excellent_review.bonus) == 30 and str(excellent_review.review).contains("восторге"),"Excellent builds should earn five-star reviews and a ten-percent reward bonus"):
  quit(1)
  return
 var poor_review: Dictionary = game_state.customer_review_for_order(review_order,review_build,{"overall":5000,"estimated_cpu_temp":96,"estimated_gpu_temp":95},{"compatible":true,"warnings":["airflow","cooler"]})
 if not _check(int(poor_review.rating) <= 3 and int(poor_review.bonus) == 0,"Hot builds with warnings should not receive a premium customer bonus"):
  quit(1)
  return
 var service_review: Dictionary = game_state.customer_review_for_order({"type":"maintenance","reward":200},{"cpu":{}},{"estimated_cpu_temp":60,"estimated_gpu_temp":62,"thermal_throttle_percent":0,"damaged_components":[]},{"compatible":true,"warnings":[]})
 if not _check(int(service_review.rating) >= 4,"A correctly serviced customer PC should receive a positive review"):
  quit(1)
  return
 var symptom_tasks := {"clean_dust":"шуметь","replace_paste":"нагревается","repair_cpu":"зависает","repair_gpu":"артефакты","repair_storage":"загрузка"}
 for symptom_task in symptom_tasks:
  var symptom_text: String = game_state.maintenance_customer_symptom(symptom_task,"standard")
  if not _check(symptom_text.contains(str(symptom_tasks[symptom_task])),"Maintenance contract should include a task-specific customer symptom: " + symptom_task):
   quit(1)
   return
 if not _check(game_state.maintenance_customer_symptom("repair_gpu","severe").begins_with("Ситуация срочная:"),"Severe maintenance contracts should communicate customer urgency"):
  quit(1)
  return
 var dust_condition: Dictionary = game_state.maintenance_condition_for_task("standard","clean_dust")
 var paste_condition: Dictionary = game_state.maintenance_condition_for_task("standard","replace_paste")
 var cpu_condition: Dictionary = game_state.maintenance_condition_for_task("standard","repair_cpu")
 var gpu_condition: Dictionary = game_state.maintenance_condition_for_task("standard","repair_gpu")
 var storage_condition: Dictionary = game_state.maintenance_condition_for_task("standard","repair_storage")
 if not _check(is_equal_approx(float(dust_condition.dust),58.0) and is_equal_approx(float(dust_condition.paste_quality),1.0),"Dust-cleaning jobs should isolate dust as the active fault"):
  quit(1)
  return
 if not _check(is_equal_approx(float(paste_condition.dust),0.0) and is_equal_approx(float(paste_condition.paste_quality),0.25),"Thermal-paste jobs should isolate degraded paste as the active fault"):
  quit(1)
  return
 if not _check(is_equal_approx(float(cpu_condition.health.cpu),58.0) and is_equal_approx(float(cpu_condition.health.gpu),100.0) and is_equal_approx(float(cpu_condition.health.storage),100.0),"CPU repair jobs should damage only the CPU"):
  quit(1)
  return
 if not _check(is_equal_approx(float(gpu_condition.health.gpu),64.0) and is_equal_approx(float(gpu_condition.health.cpu),100.0),"GPU repair jobs should damage only the GPU"):
  quit(1)
  return
 if not _check(is_equal_approx(float(storage_condition.health.storage),72.0) and is_equal_approx(float(storage_condition.health.cpu),100.0),"Storage repair jobs should damage only the storage drive"):
  quit(1)
  return
 # Rebuilding the chassis shell must not delete installed component nodes.
 workshop_guard.case_root = Node3D.new()
 var installed_fixture := StaticBody3D.new()
 installed_fixture.name = "installed_fixture"
 workshop_guard.case_root.add_child(installed_fixture)
 workshop_guard._build_case_visual()
 workshop_guard._build_case_visual()
 var shell_count := 0
 for case_child in workshop_guard.case_root.get_children():
  if case_child.name == "CaseShell":
   shell_count += 1
 var animated_case_fans := 0
 var case_shell: Node3D = workshop_guard.case_root.get_node("CaseShell")
 var first_case_rotor: Node3D
 for shell_child in case_shell.get_children():
  if shell_child.name.begins_with("RotatingCaseFan_"):
   animated_case_fans += 1
   if first_case_rotor == null:
    first_case_rotor = shell_child
 var initial_case_rotation := first_case_rotor.rotation.x if first_case_rotor != null else 0.0
 workshop_guard._process(0.1)
 if not _check(workshop_guard.case_root.has_node("installed_fixture"),"Case rebuild must preserve installed component nodes"):
  quit(1)
  return
 if not _check(shell_count == 1,"Case rebuild must not create duplicate chassis shells"):
  quit(1)
  return
 if not _check(animated_case_fans == 3,"Case shell must contain exactly three rotating intake fans"):
  quit(1)
  return
 if not _check(first_case_rotor != null,"Case fan rotor node must be present for animation"):
  quit(1)
  return
 if not _check(not is_equal_approx(first_case_rotor.rotation.x,initial_case_rotation),"Case intake fan rotors must animate when the workshop processes a frame"):
  print("CASE_FAN_DEBUG initial=",initial_case_rotation," current=",first_case_rotor.rotation.x," rotor_count=",workshop_guard.rotating_fans.size())
  quit(1)
  return
 workshop_guard.case_root.free()
 var desk_fixture := StaticBody3D.new()
 desk_fixture.set_meta("item",{"id":"desk_basic","category":"furniture"})
 desk_fixture.set_meta("placement_id","placed_desk")
 desk_fixture.position = Vector3.ZERO
 workshop_guard.add_child(desk_fixture)
 var chair_fixture := StaticBody3D.new()
 chair_fixture.set_meta("item",{"id":"chair_basic","category":"furniture"})
 chair_fixture.set_meta("placement_id","placed_chair")
 workshop_guard.add_child(chair_fixture)
 if not _check(not workshop_guard._can_place_furniture_at({"id":"desk_basic","category":"furniture"},Vector3(0,0.48,0),0.0),"Furniture placement must reject overlapping footprints"):
  quit(1)
  return
 if not _check(workshop_guard._can_place_furniture_at({"id":"desk_basic","category":"furniture"},Vector3(3,0.48,0),0.0),"Furniture placement must allow a separate free area"):
  quit(1)
  return
 var inventory_furniture := StaticBody3D.new()
 inventory_furniture.set_meta("item",{"id":"desk_basic","category":"furniture"})
 inventory_furniture.position = Vector3(3,0.48,0)
 workshop_guard.add_child(inventory_furniture)
 if not _check(workshop_guard._can_place_furniture_at({"id":"desk_basic","category":"furniture"},Vector3(3,0.48,0),0.0),"Unplaced inventory furniture must not block workshop floor placement"):
  quit(1)
  return
 workshop_guard.remove_child(inventory_furniture)
 inventory_furniture.free()
 var free_position: Vector3 = workshop_guard._find_free_furniture_position({"id":"desk_basic","category":"furniture"},Vector3.ZERO,0.0)
 if not _check(free_position != Vector3.INF and workshop_guard._can_place_furniture_at({"id":"desk_basic","category":"furniture"},free_position,0.0),"Automatic placement should find a nearby free position"):
  quit(1)
  return
 workshop_guard.remove_child(desk_fixture)
 workshop_guard.remove_child(chair_fixture)
 desk_fixture.free()
 chair_fixture.free()
 var rotatable_fixture := StaticBody3D.new()
 rotatable_fixture.set_meta("item",{"category":"furniture","name":"Desk"})
 workshop_guard.held = rotatable_fixture
 workshop_guard.rotate_held()
 if not _check(is_equal_approx(rotatable_fixture.rotation.y,PI / 2.0),"Held furniture should rotate by 90 degrees"):
  quit(1)
  return
 workshop_guard.rotate_held()
 if not _check(is_equal_approx(rotatable_fixture.rotation.y,PI),"Held furniture should support repeated quarter-turns"):
  quit(1)
  return
 var protected_rotation := rotatable_fixture.rotation.y
 rotatable_fixture.set_meta("item",{"category":"cpu","name":"CPU"})
 workshop_guard.rotate_held()
 if not _check(is_equal_approx(rotatable_fixture.rotation.y,protected_rotation),"Internal PC components should not use furniture rotation controls"):
  quit(1)
  return
 rotatable_fixture.free()
 workshop_guard.held = null
 var game_state_autoload: Node = root.get_node("GameState")
 var original_build_for_storage_positions: Dictionary = game_state_autoload.get("current_build").duplicate(true)
 var position_test_storage: Array[Dictionary] = []
 for nvme_position_index in range(5):
  position_test_storage.append(catalog.get_item("ssd_1tb"))
 for sata_position_index in range(6):
  position_test_storage.append(catalog.get_item("hdd_4tb"))
 game_state_autoload.set("current_build",{"storage":position_test_storage})
 var unique_storage_positions: Array[Vector3] = []
 for position_index in range(position_test_storage.size()):
  var drive_position: Vector3 = workshop_guard._multi_slot_position("storage",position_index,position_test_storage[position_index])
  if not _check(not unique_storage_positions.has(drive_position),"Every installed M.2 and SATA drive must have its own visible mounting position"):
   quit(1)
   return
  unique_storage_positions.append(drive_position)
 game_state_autoload.set("current_build",original_build_for_storage_positions)
 var original_cable_build: Dictionary = game_state_autoload.get("current_build").duplicate(true)
 game_state_autoload.set("current_build",{})
 var default_cable_routes: Dictionary = workshop_guard.cable_route_settings()
 if not _check(default_cable_routes.get("24pin") == "clean" and default_cable_routes.get("eps") == "clean" and default_cable_routes.get("pcie") == "clean" and default_cable_routes.get("sata") == "clean","New builds should initialize all four power cable routes to a clean default"):
  quit(1)
  return
 var mobile_joystick_rect: Rect2 = workshop_guard._joystick_touch_rect(Vector2(803,360))
 var compact_joystick_rect: Rect2 = workshop_guard._joystick_touch_rect(Vector2(360,640))
 if not _check(mobile_joystick_rect.has_point(Vector2(300,260)) and not mobile_joystick_rect.has_point(Vector2(120,220)) and compact_joystick_rect.has_point(Vector2(300,550)),"Virtual joystick hitbox should align with its visible control on both tablet and narrow phone viewports"):
  quit(1)
  return
 if not _check(not workshop_guard._is_look_touch(Vector2(300,260),Vector2(803,360)) and not workshop_guard._is_look_touch(Vector2(120,220),Vector2(803,360)) and workshop_guard._is_look_touch(Vector2(600,220),Vector2(803,360)) and workshop_guard._is_look_touch(Vector2(355,550),Vector2(360,640)),"Touch routing should prioritize the visible joystick, ignore left-side menu taps and reserve the right side for camera look"):
  quit(1)
  return
 var game_hub_guard = load("res://scripts/ui/game_hub.gd").new()
 if not _check(game_hub_guard._joystick_inner_position(Vector2.ZERO) == Vector2(277,-108) and game_hub_guard._joystick_inner_position(Vector2(1,0)) == Vector2(309,-108),"Virtual joystick knob must remain centered inside the outer control and follow movement direction"):
  quit(1)
  return
 var original_active_save: Dictionary = save_manager_autoload.get("data").duplicate(true)
 var original_active_build: Dictionary = game_state_autoload.get("current_build").duplicate(true)
 var original_active_mode := str(game_state_autoload.get("current_mode"))
 var original_active_order: Dictionary = game_state_autoload.get("active_order").duplicate(true)
 var active_build_fixture: Dictionary = expanded_am5_build.duplicate(true)
 var active_order_fixture: Dictionary = {"type":"maintenance","task":"repair_cpu","title":"Resume CPU repair"}
 game_state_autoload.set("current_build",active_build_fixture)
 game_state_autoload.set("current_mode","career")
 game_state_autoload.set("active_order",active_order_fixture)
 game_hub_guard._save_active_workshop()
 var persisted_active_save: Dictionary = save_manager_autoload.get("data")
 if not _check(persisted_active_save.get("active_build",{}) == active_build_fixture and str(persisted_active_save.get("active_mode","")) == "career" and persisted_active_save.get("active_order",{}) == active_order_fixture,"Workshop changes should persist the active PC, current mode and in-progress customer order"):
  quit(1)
  return
 game_state_autoload.set("current_build",{})
 game_state_autoload.set("current_mode","free")
 game_state_autoload.set("active_order",{})
 var restored_active_mode: String = game_hub_guard._restore_active_workshop_state()
 if not _check(restored_active_mode == "career" and game_state_autoload.get("current_build") == active_build_fixture and game_state_autoload.get("active_order") == active_order_fixture,"Continue workshop should restore the saved build and unfinished customer order"):
  quit(1)
  return
 var completed_order_save: Dictionary = save_manager_autoload.get("data").duplicate(true)
 completed_order_save["active_mode"] = "orders"
 completed_order_save["active_order"] = {}
 save_manager_autoload.set("data",completed_order_save)
 if not _check(game_hub_guard._restore_active_workshop_state() == "free","Continuing after a completed order should resume in free workshop mode"):
  quit(1)
  return
 save_manager_autoload.set("data",original_active_save)
 game_state_autoload.set("current_build",original_active_build)
 game_state_autoload.set("current_mode",original_active_mode)
 game_state_autoload.set("active_order",original_active_order)
 save_manager_autoload.call("save_game")
 game_hub_guard.free()
 var cable_start := Vector3(0,0,0)
 var cable_end := Vector3(1,1,1)
 var direct_cable_path: Array = workshop_guard._make_cable_path(cable_start,cable_end,"direct")
 var clean_cable_path: Array = workshop_guard._make_cable_path(cable_start,cable_end,"clean")
 var hidden_cable_path: Array = workshop_guard._make_cable_path(cable_start,cable_end,"hidden")
 if not _check(direct_cable_path.size() == 4 and clean_cable_path.size() == 6 and hidden_cable_path.size() == 6 and is_equal_approx(float(hidden_cable_path[1].z),-0.42),"Direct, clean and hidden cable presets should generate distinct route geometry"):
  quit(1)
  return
 workshop_guard.cycle_cable_route("pcie")
 var changed_cable_routes: Dictionary = workshop_guard.cable_route_settings()
 if not _check(changed_cable_routes.get("pcie") == "hidden" and changed_cable_routes.get("24pin") == "clean","Players should be able to change one cable route without altering the others"):
  quit(1)
  return
 game_state_autoload.set("current_build",original_cable_build)
 var visual_parent := Node3D.new()
 workshop_guard._add_component_details(visual_parent,"gpu")
 var triple_gpu_rotors := 0
 var triple_gpu_blade_nodes := 0
 var first_gpu_rotor: Node3D
 for gpu_visual_child in visual_parent.get_children():
  if gpu_visual_child.name.begins_with("AnimatedGPUFanRotor_"):
   triple_gpu_rotors += 1
   triple_gpu_blade_nodes += gpu_visual_child.get_child_count()
   if first_gpu_rotor == null:
    first_gpu_rotor = gpu_visual_child
 var initial_gpu_rotation := first_gpu_rotor.rotation.y if first_gpu_rotor != null else 0.0
 workshop_guard._process(0.1)
 if not _check(triple_gpu_rotors == 3 and triple_gpu_blade_nodes == 18 and first_gpu_rotor != null,"GPU visual should include three fan rotors with five blades and a hub each"):
  quit(1)
  return
 if not _check(not is_equal_approx(first_gpu_rotor.rotation.y,initial_gpu_rotation),"GPU fan rotors must animate during workshop processing"):
  quit(1)
  return
 visual_parent.free()
 var compact_gpu_visual := Node3D.new()
 workshop_guard._add_component_details(compact_gpu_visual,"gpu",catalog.get_item("gpu_rtx4060ti_16"))
 var compact_gpu_rotors := 0
 var compact_gpu_blade_nodes := 0
 for compact_visual_child in compact_gpu_visual.get_children():
  if compact_visual_child.name.begins_with("AnimatedGPUFanRotor_"):
   compact_gpu_rotors += 1
   compact_gpu_blade_nodes += compact_visual_child.get_child_count()
 if not _check(compact_gpu_rotors == 2 and compact_gpu_blade_nodes == 12,"Short, lower-power graphics cards should use a dual-fan visual with two animated five-blade rotors"):
  quit(1)
  return
 compact_gpu_visual.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"cooler",catalog.get_item("cooler_pa120"))
 var air_cooler_detail_count := visual_parent.get_child_count()
 if not _check(air_cooler_detail_count >= 10,"Air cooler visual should include a fin stack and heat pipes"):
  quit(1)
  return
 visual_parent.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"cooler",catalog.get_item("aio_arctic_360"))
 var aio_rotor_count := 0
 for aio_child in visual_parent.get_children():
  if aio_child.name.begins_with("AnimatedAIOFanRotor_"):
   aio_rotor_count += 1
 if not _check(visual_parent.get_child_count() > air_cooler_detail_count and aio_rotor_count == 3,"AIO cooler visuals should include a pump, radiator fins, hoses and three animated radiator fans"):
  quit(1)
  return
 visual_parent.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"psu",catalog.get_item("psu_rm850e"))
 var psu_rotor_count := 0
 for psu_child in visual_parent.get_children():
  if psu_child.name == "AnimatedPSUFanRotor":
   psu_rotor_count += 1
 if not _check(psu_rotor_count == 1,"Power supplies should include a nine-blade animated cooling fan"):
  quit(1)
  return
 visual_parent.free()
 var nvme_visual := Node3D.new()
 workshop_guard._add_component_details(nvme_visual,"storage",catalog.get_item("ssd_1tb"))
 var nvme_detail_count := nvme_visual.get_child_count()
 nvme_visual.free()
 var sata_visual := Node3D.new()
 workshop_guard._add_component_details(sata_visual,"storage",catalog.get_item("ssd_mx500_1tb"))
 if not _check(sata_visual.get_child_count() > nvme_detail_count,"SATA drives should have a distinct enclosure, connector and mounting-screw visual"):
  quit(1)
  return
 sata_visual.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"cpu")
 if not _check(visual_parent.get_child_count() >= 12,"CPU visual should include visible contact pads"):
  quit(1)
  return
 visual_parent.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"ram")
 if not _check(visual_parent.get_child_count() >= 6,"RAM visual should include RGB heat spreader and memory chips"):
  quit(1)
  return
 visual_parent.free()
 visual_parent = Node3D.new()
 workshop_guard._add_component_details(visual_parent,"psu")
 if not _check(visual_parent.get_child_count() >= 10,"PSU visual should include fan vent details"):
  quit(1)
  return
 visual_parent.free()
 workshop_guard.free()
 game_state.free()
 compatibility.free()
 catalog.free()
 benchmark.free()
 print("PC Build Simulator smoke tests passed")
 quit()
