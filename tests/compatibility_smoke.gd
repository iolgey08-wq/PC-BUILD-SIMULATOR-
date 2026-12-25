extends SceneTree
func _initialize() -> void:
 var compatibility = load("res://scripts/systems/compatibility.gd").new()
 var catalog = load("res://scripts/data/catalog.gd").new()
 var build := {"cpu":catalog.get_item("cpu_i5_12400f"),"motherboard":catalog.get_item("mb_b660_d4"),"gpu":catalog.get_item("gpu_rtx4060"),"ram":catalog.get_item("ram_16_ddr4"),"storage":catalog.get_item("ssd_1tb"),"case":catalog.get_item("case_4000d"),"psu":catalog.get_item("psu_650")}
 assert(compatibility.validate(build).compatible,"Expected compatible starter PC")
 build.motherboard = catalog.get_item("mb_b650")
 assert(not compatibility.validate(build).compatible,"Expected socket mismatch")
 print("Compatibility smoke test passed")
 quit()
