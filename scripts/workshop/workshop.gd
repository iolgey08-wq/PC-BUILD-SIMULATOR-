extends Node3D
signal build_changed
signal toast(message: String)
const SPEED := 4.0
const JUMP_VELOCITY := 6.5
const LOOK := 0.0035
var player: CharacterBody3D
var camera: Camera3D
var pitch := 0.0
var move_axis := Vector2.ZERO
var joystick_id := -1
var look_id := -1
var joystick_origin := Vector2.ZERO
var held: StaticBody3D
var held_rotation_offset := 0.0
var parts: Array[StaticBody3D] = []
var case_root: Node3D
var furniture_count := 0
var equipment_counts := {"monitor":0,"keyboard":0,"mouse":0}
var look_sensitivity := 1.0
var cable_node: MeshInstance3D
var installed_nodes: Dictionary = {}
var rotating_fans: Array[Node3D] = []
var slots := {"cpu":Vector3(0,0.65,0),"motherboard":Vector3(0,0.35,0),"gpu":Vector3(0,-0.05,0.12),"ram":Vector3(0.34,0.3,0),"storage":Vector3(-0.3,0.3,0),"psu":Vector3(0,-0.55,0),"cooler":Vector3(0,0.85,0),"fan":Vector3(0.42,-0.45,0)}
func _setting(key: String, fallback: Variant) -> Variant:
 var save_data: Dictionary = SaveManager.data if SaveManager.data is Dictionary else {}
 var settings: Variant = save_data.get("settings",{})
 if settings is Dictionary:
  return settings.get(key,fallback)
 return fallback

func _quality_msaa_mode(quality: String) -> int:
 match quality:
  "medium": return Viewport.MSAA_2X
  "high": return Viewport.MSAA_4X
  "ultra": return Viewport.MSAA_8X
  _: return Viewport.MSAA_DISABLED
func _ready() -> void:
 look_sensitivity = float(_setting("sensitivity",1.0))
 get_viewport().msaa_3d = _quality_msaa_mode(str(_setting("quality","medium")))
 if GameState.current_build.is_empty():
  GameState.new_build()
 if GameState.current_build.case.is_empty():
  GameState.current_build.case = Catalog.get_item("case_4000d")
 _build_room()
 _build_player()
 _spawn_parts()
 _restore_workshop_placements()
func _build_room() -> void:
 var env_node := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color(0.025,0.035,0.06)
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(0.55,0.65,0.85)
 env.ambient_light_energy = 0.8
 env_node.environment = env
 add_child(env_node)
 var light := DirectionalLight3D.new()
 light.rotation_degrees = Vector3(-55,-25,0)
 var quality := str(_setting("quality","medium"))
 var quality_rank := ["low","medium","high","ultra"].find(quality)
 if quality_rank < 0:
  quality_rank = 1
 light.light_energy = [1.0,1.05,1.1,1.2][quality_rank]
 light.shadow_enabled = quality_rank >= 1
 light.directional_shadow_max_distance = [0.0,18.0,32.0,48.0][quality_rank]
 light.shadow_bias = [0.08,0.06,0.045,0.035][quality_rank]
 light.shadow_normal_bias = [2.0,1.6,1.2,0.9][quality_rank]
 add_child(light)
 var extent := 9.0 + float(int(SaveManager.data.get("unlocked_workshop",1)) - 1) * 2.5
 _box(Vector3(0,-0.15,0),Vector3(extent * 2,0.3,extent * 2),Color(0.09,0.12,0.18),true)
 _box(Vector3(0,2.4,-extent),Vector3(extent * 2,4.8,0.25),Color(0.04,0.06,0.11),true)
 _box(Vector3(-extent,2.4,0),Vector3(0.25,4.8,extent * 2),Color(0.04,0.06,0.11),true)
 _box(Vector3(0,1.0,-2.1),Vector3(4.8,0.18,1.7),Color(0.17,0.2,0.29),false)
 _box(Vector3(0,0.48,-2.1),Vector3(4.5,0.9,1.4),Color(0.06,0.08,0.13),false)
 _box(Vector3(0,2.1,-2.9),Vector3(4.5,0.035,0.035),_rgb_color(),false,true)
 case_root = Node3D.new()
 case_root.name = "PC Case"
 case_root.position = Vector3(3,1.15,-3)
 add_child(case_root)
 _build_case_visual()

func _build_case_visual() -> void:
 for child in case_root.get_children():
  if child.name == "CaseShell":
   child.free()
 var shell := Node3D.new()
 shell.name = "CaseShell"
 case_root.add_child(shell)
 # Main chassis and tempered-glass side panel.
 _local_box(shell,Vector3.ZERO,Vector3(1.05,1.8,0.85),Color(0.055,0.07,0.11))
 _local_box(shell,Vector3(0,0,0.44),Vector3(0.88,1.55,0.025),Color(0.045,0.16,0.22),true)
 # Reinforced glass-panel rails and corner fasteners.
 for rail_x in [-0.46,0.46]:
  _detail_box(shell,Vector3(rail_x,0,0.46),Vector3(0.035,1.64,0.045),Color(0.18,0.22,0.3))
 for rail_y in [-0.82,0.82]:
  _detail_box(shell,Vector3(0,rail_y,0.46),Vector3(0.94,0.035,0.045),Color(0.18,0.22,0.3))
 for screw_x in [-0.41,0.41]:
  for screw_y in [-0.73,0.73]:
   _detail_cylinder(shell,Vector3(screw_x,screw_y,0.49),0.018,0.012,Color(0.72,0.78,0.86))
 # Three front intake fans with illuminated hubs and dark fan frames.
 for fan_index in range(3):
  var fan_y := 0.52 - float(fan_index) * 0.52
  _detail_box(shell,Vector3(0.535,fan_y,0.12),Vector3(0.035,0.43,0.43),Color(0.035,0.045,0.065))
  var fan_ring := MeshInstance3D.new()
  var ring_mesh := TorusMesh.new()
  ring_mesh.inner_radius = 0.145
  ring_mesh.outer_radius = 0.17
  fan_ring.mesh = ring_mesh
  fan_ring.position = Vector3(0.558,fan_y,0.12)
  fan_ring.rotation.y = PI / 2.0
  var ring_material := StandardMaterial3D.new()
  ring_material.albedo_color = _rgb_color()
  ring_material.emission_enabled = true
  ring_material.emission = _rgb_color()
  ring_material.emission_energy_multiplier = 1.4
  fan_ring.material_override = ring_material
  shell.add_child(fan_ring)
  var fan_rotor := Node3D.new()
  fan_rotor.name = "RotatingCaseFan_%d" % fan_index
  fan_rotor.position = Vector3(0.56,fan_y,0.12)
  fan_rotor.set_meta("spin_axis",Vector3.RIGHT)
  fan_rotor.set_meta("spin_speed",4.2)
  shell.add_child(fan_rotor)
  rotating_fans.append(fan_rotor)
  var fan_hub := MeshInstance3D.new()
  var hub_mesh := CylinderMesh.new()
  hub_mesh.top_radius = 0.055
  hub_mesh.bottom_radius = 0.055
  hub_mesh.height = 0.025
  fan_hub.mesh = hub_mesh
  fan_hub.rotation.z = PI / 2.0
  var hub_material := StandardMaterial3D.new()
  hub_material.albedo_color = Color(0.12,0.15,0.2)
  fan_hub.material_override = hub_material
  fan_rotor.add_child(fan_hub)
  for blade_index in range(7):
   var blade_angle := TAU * float(blade_index) / 7.0
   var blade := MeshInstance3D.new()
   var blade_mesh := BoxMesh.new()
   blade_mesh.size = Vector3(0.012,0.09,0.026)
   blade.mesh = blade_mesh
   blade.position = Vector3(0,cos(blade_angle) * 0.09,sin(blade_angle) * 0.09)
   blade.rotation.x = blade_angle
   fan_rotor.add_child(blade)
 # Front intake mesh, top ventilation and rear exhaust grille.
 for grille_index in range(9):
  var grille_y := -0.68 + float(grille_index) * 0.17
  _detail_box(shell,Vector3(0.56,grille_y,0.12),Vector3(0.012,0.012,0.72),Color(0.16,0.2,0.27))
 for vent_index in range(7):
  var vent_x := -0.38 + float(vent_index) * 0.126
  _detail_box(shell,Vector3(vent_x,0.91,0.0),Vector3(0.045,0.012,0.55),Color(0.12,0.15,0.21))
 # Power button, I/O accent strip and sturdy feet.
 _detail_cylinder(shell,Vector3(0.36,0.91,0.25),0.035,0.018,_rgb_color())
 _detail_box(shell,Vector3(0.0,0.88,0.45),Vector3(0.3,0.018,0.018),_rgb_color())
 for foot_x in [-0.38,0.38]:
  for foot_z in [-0.28,0.28]:
   _detail_box(shell,Vector3(foot_x,-0.94,foot_z),Vector3(0.22,0.08,0.22),Color(0.025,0.03,0.045))
func _build_player() -> void:
 player = CharacterBody3D.new()
 player.position = Vector3(0,0.1,3.8)
 add_child(player)
 var collision := CollisionShape3D.new()
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.3
 capsule.height = 1.7
 collision.shape = capsule
 collision.position.y = 0.85
 player.add_child(collision)
 camera = Camera3D.new()
 camera.position.y = 1.55
 var quality := str(_setting("quality","medium"))
 camera.far = 60.0 if quality == "low" else 100.0 if quality == "medium" else 180.0 if quality == "high" else 260.0
 player.add_child(camera)
 camera.current = true
func _workbench_item_ids() -> Array[String]:
 var ids: Array[String] = ["mb_b660_d4","cpu_i5_12400f","gpu_rtx4060","ram_16_ddr4","ssd_1tb","psu_650","cooler_pa120"]
 var inventory: Variant = SaveManager.data.get("inventory",[])
 if inventory is Array:
  for purchased_id in inventory:
   var item_id := str(purchased_id)
   if not Catalog.get_item(item_id).is_empty():
    ids.append(item_id)
 return ids

func _spawn_parts() -> void:
 var ids: Array[String] = _workbench_item_ids()
 var x := -7.0
 var z := -5.5
 for id in ids:
  var item: Dictionary = Catalog.get_item(id)
  var part := _make_part(item)
  part.position = Vector3(x,1.22,z)
  x += 0.78
  if x > -1.5:
   x = -7.0
   z += 0.82
  parts.append(part)
 for category in slots:
  var installed_value = GameState.current_build.get(category,{})
  if category in ["ram","fan","storage"]:
   var multi_items: Array = _component_array(installed_value)
   var multi_nodes: Array = []
   for item_index in range(multi_items.size()):
    var multi_item = multi_items[item_index]
    if multi_item is Dictionary and not multi_item.is_empty():
     var multi_part := _make_part(multi_item)
     multi_part.reparent(case_root)
     multi_part.position = _multi_slot_position(category,item_index,multi_item)
     multi_nodes.append(multi_part)
   if not multi_nodes.is_empty():
    installed_nodes[category] = multi_nodes
  elif installed_value is Dictionary and not installed_value.is_empty():
   var installed_part := _make_part(installed_value)
   installed_part.reparent(case_root)
   installed_part.position = slots[category]
   installed_nodes[category] = installed_part
 _refresh_cables()
func _make_part(item: Dictionary) -> StaticBody3D:
 var body := StaticBody3D.new()
 body.name = str(item.get("id","part")) + "_" + str(body.get_instance_id())
 body.set_meta("item",item)
 add_child(body)
 var size := Vector3(0.42,0.12,0.35)
 match item.get("category",""):
  "gpu": size = Vector3(0.68,0.14,0.22)
  "motherboard": size = Vector3(0.55,0.06,0.48)
  "case": size = Vector3(0.55,0.75,0.42)
  "ram": size = Vector3(0.12,0.28,0.08)
  "storage":
   size = Vector3(0.3,0.08,0.42) if str(item.get("id","")).begins_with("hdd") else Vector3(0.28,0.035,0.08)
  "fan": size = Vector3(0.35,0.35,0.08)
  "cpu": size = Vector3(0.2,0.07,0.2)
  "monitor": size = Vector3(0.68,0.43,0.08)
  "keyboard": size = Vector3(0.52,0.045,0.19)
  "mouse": size = Vector3(0.12,0.055,0.19)
  "furniture": size = Vector3(1.15,0.72,0.72) if str(item.get("id","")).begins_with("desk") else Vector3(0.58,0.95,0.58)
 var mesh := MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = size
 mesh.mesh = box
 var mat := StandardMaterial3D.new()
 mat.albedo_color = _color(str(item.get("category","")))
 mat.metallic = 0.35
 mat.roughness = 0.3
 mesh.material_override = mat
 body.add_child(mesh)
 _add_component_details(body,str(item.get("category","")),item)
 var collision := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 shape.size = size
 collision.shape = shape
 body.add_child(collision)
 return body
func _color(category: String) -> Color:
 match category:
  "cpu": return Color(0.72,0.75,0.82)
  "gpu": return Color(0.12,0.38,0.78)
  "motherboard": return Color(0.08,0.48,0.32)
  "ram": return Color(0.55,0.18,0.8)
  "storage": return Color(0.1,0.65,0.72)
  "psu": return Color(0.3,0.32,0.38)
  "case": return Color(0.12,0.14,0.2)
  "cooler","fan": return _rgb_color()
  _: return Color(0.4,0.48,0.62)
func _rgb_color() -> Color:
 var hue := float(_setting("rgb_hue",0.52))
 return Color.from_hsv(hue,0.88,1.0)

func _box(pos: Vector3,size: Vector3,color: Color,collide: bool,emissive := false) -> void:
 var parent: Node3D = StaticBody3D.new() if collide else Node3D.new()
 parent.position = pos
 add_child(parent)
 _mesh_box(parent,size,color,emissive)
 if collide:
  var collision := CollisionShape3D.new()
  var shape := BoxShape3D.new()
  shape.size = size
  collision.shape = shape
  parent.add_child(collision)
func _local_box(parent: Node3D,pos: Vector3,size: Vector3,color: Color,emissive := false) -> void:
 var node := Node3D.new()
 node.name = "CaseVisual"
 node.position = pos
 parent.add_child(node)
 _mesh_box(node,size,color,emissive)
func _mesh_box(parent: Node3D,size: Vector3,color: Color,emissive: bool) -> void:
 var mesh := MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = size
 mesh.mesh = box
 var mat := StandardMaterial3D.new()
 mat.albedo_color = color
 mat.metallic = 0.25
 mat.roughness = 0.45
 if emissive:
  mat.emission_enabled = true
  mat.emission = color
  mat.emission_energy_multiplier = 1.8
 mesh.material_override = mat
 parent.add_child(mesh)
func _process(delta: float) -> void:
 var active_rotors: Array[Node3D] = []
 var fan_multiplier: float = GameState.bios_fan_speed_multiplier(GameState.current_build)
 for rotor in rotating_fans:
  if not is_instance_valid(rotor):
   continue
  var spin_axis: Vector3 = rotor.get_meta("spin_axis",Vector3.UP)
  var spin_speed: float = float(rotor.get_meta("spin_speed",5.0))
  spin_speed *= fan_multiplier
  var rotor_rotation: Vector3 = rotor.rotation
  if spin_axis == Vector3.RIGHT:
   rotor_rotation.x += spin_speed * delta
  elif spin_axis == Vector3.UP:
   rotor_rotation.y += spin_speed * delta
  else:
   rotor.rotate(spin_axis,spin_speed * delta)
  if spin_axis == Vector3.RIGHT or spin_axis == Vector3.UP:
   rotor.rotation = rotor_rotation
  active_rotors.append(rotor)
 rotating_fans = active_rotors

func _physics_process(delta: float) -> void:
 var axis := move_axis
 if axis.length() < 0.05:
  axis = Vector2.ZERO
  if Input.is_key_pressed(KEY_A): axis.x -= 1.0
  if Input.is_key_pressed(KEY_D): axis.x += 1.0
  if Input.is_key_pressed(KEY_W): axis.y -= 1.0
  if Input.is_key_pressed(KEY_S): axis.y += 1.0
 var direction := player.global_transform.basis * Vector3(axis.x,0,axis.y)
 direction.y = 0
 if direction.length() > 1.0: direction = direction.normalized()
 player.velocity.x = direction.x * SPEED
 player.velocity.z = direction.z * SPEED
 if not player.is_on_floor(): player.velocity.y -= 18.0 * delta
 else: player.velocity.y = 0
 player.move_and_slide()
func _input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.pressed:
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
 elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
 elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
  _rotate_view(event.relative)
 elif event is InputEventScreenTouch:
  if event.pressed:
   var viewport_size := get_viewport().get_visible_rect().size
   if _joystick_touch_rect(viewport_size).has_point(event.position):
    joystick_id = event.index
    joystick_origin = event.position
   elif _is_look_touch(event.position,viewport_size):
    look_id = event.index
   else:
    return
  else:
   if event.index == joystick_id:
    joystick_id = -1
    move_axis = Vector2.ZERO
   if event.index == look_id: look_id = -1
 elif event is InputEventScreenDrag:
  if event.index == joystick_id:
   move_axis = ((event.position - joystick_origin) / 70.0).limit_length(1.0)
  elif event.index == look_id:
   _rotate_view(event.relative)
func _joystick_touch_rect(viewport_size: Vector2) -> Rect2:
 return Rect2(Vector2(245.0,viewport_size.y - 140.0),Vector2(108.0,108.0))

func _is_look_touch(position: Vector2, viewport_size: Vector2) -> bool:
 return not _joystick_touch_rect(viewport_size).has_point(position) and position.x >= maxf(viewport_size.x * 0.45,245.0)

func _rotate_view(relative: Vector2) -> void:
 player.rotate_y(-relative.x * LOOK * look_sensitivity)
 pitch = clampf(pitch - relative.y * LOOK * look_sensitivity,-1.2,1.2)
 camera.rotation.x = pitch
func rotate_held() -> void:
 if held == null or not is_instance_valid(held):
  toast.emit("Сначала возьми предмет")
  return
 var item: Dictionary = held.get_meta("item",{})
 var category := str(item.get("category",""))
 if category not in ["furniture","monitor","keyboard","mouse"]:
  toast.emit("Поворачивать можно мебель и периферию")
  return
 held_rotation_offset = fposmod(held_rotation_offset + PI / 2.0,TAU)
 held.rotation.y += PI / 2.0
 toast.emit("Поворот предмета: %d°" % int(round(rad_to_deg(held_rotation_offset))))

func interact() -> void:
 if held != null:
  _install_held()
  return
 var query := PhysicsRayQueryParameters3D.create(camera.global_position,camera.global_position + -camera.global_transform.basis.z * 3.2)
 query.exclude = [player.get_rid()]
 var hit := get_world_3d().direct_space_state.intersect_ray(query)
 if hit.is_empty():
  toast.emit("Подойди ближе и посмотри на деталь")
  return
 var collider = hit.collider
 if collider is StaticBody3D and _remove_installed_component(collider):
  return
 if collider is StaticBody3D and collider.has_meta("item"):
  held = collider
  held_rotation_offset = 0.0
  held.get_parent().remove_child(held)
  camera.add_child(held)
  held.position = Vector3(0.35,-0.25,-0.9)
  held.rotation = Vector3(0.15,0.25,0)
  toast.emit("Взято: " + str(held.get_meta("item").name))
 else:
  toast.emit("Это нельзя взять")

func _remove_installed_component(target: StaticBody3D) -> bool:
 for category in installed_nodes.keys():
  var installed_value = installed_nodes[category]
  if category in ["ram","fan","storage"]:
   var nodes: Array = installed_value
   var node_index := nodes.find(target)
   if node_index < 0:
    continue
   var components := _component_array(GameState.current_build.get(category,[]))
   if node_index >= components.size():
    toast.emit("Не удалось определить установленную деталь")
    return true
   var removed_item: Dictionary = components[node_index]
   components.remove_at(node_index)
   nodes.remove_at(node_index)
   GameState.current_build[category] = components
   installed_nodes[category] = nodes
   target.reparent(self)
   target.position = Vector3(-3.2 + float(parts.size() % 5) * 0.65,1.2,-4.2)
   target.rotation = Vector3.ZERO
   parts.append(target)
   _refresh_cables()
   build_changed.emit()
   toast.emit("Снято: " + str(removed_item.get("name","компонент")) + " • возвращено на стол")
   return true
  elif installed_value == target:
   var removed_single: Dictionary = GameState.current_build.get(category,{})
   GameState.current_build[category] = {}
   installed_nodes.erase(category)
   target.reparent(self)
   target.position = Vector3(-3.2 + float(parts.size() % 5) * 0.65,1.2,-4.2)
   target.rotation = Vector3.ZERO
   parts.append(target)
   _refresh_cables()
   build_changed.emit()
   toast.emit("Снято: " + str(removed_single.get("name","компонент")) + " • возвращено на стол")
   return true
 return false

func _install_held() -> void:
 var item: Dictionary = held.get_meta("item")
 var category := str(item.get("category",""))
 if category in ["monitor","keyboard","mouse"]:
  var equipment_index := int(equipment_counts.get(category,0))
  equipment_counts[category] = equipment_index + 1
  held.reparent(self)
  var equipment_x := -0.9 + float(equipment_index % 4) * 0.9
  var equipment_position := Vector3(equipment_x,1.48,-2.62)
  if category == "keyboard":
   equipment_position = Vector3(equipment_x,1.12,-1.92)
  elif category == "mouse":
   equipment_position = Vector3(equipment_x,1.12,-1.55)
  held.position = equipment_position
  held.rotation = Vector3(0.0,player.rotation.y + held_rotation_offset,0.0)
  _save_workshop_placement(item,equipment_position,held.rotation.y,held)
  held = null
  toast.emit("Периферия установлена на рабочем столе")
  return
 if category == "furniture":
  furniture_count += 1
  held.reparent(self)
  var room_extent := 9.0 + float(int(SaveManager.data.get("unlocked_workshop",1)) - 1) * 2.5
  var desired_position := to_local(player.global_position + (-player.global_transform.basis.z * 2.0))
  desired_position.x = clampf(desired_position.x,-room_extent + 1.0,room_extent - 1.0)
  desired_position.z = clampf(desired_position.z,-room_extent + 1.0,room_extent - 1.0)
  desired_position.y = 0.48
  var furniture_position := _find_free_furniture_position(item,desired_position,player.rotation.y + held_rotation_offset)
  if furniture_position == Vector3.INF:
   toast.emit("Нет свободного места для этой мебели")
   return
  held.position = furniture_position
  held.rotation = Vector3(0.0,player.rotation.y + held_rotation_offset,0.0)
  _save_workshop_placement(item,furniture_position,held.rotation.y,held)
  held = null
  toast.emit("Мебель размещена в мастерской")
  return
 if not slots.has(category) and category != "case":
  toast.emit("Эта вещь пока не устанавливается в корпус")
  return
 var candidate: Dictionary = GameState.current_build.duplicate(true)
 if category == "case":
  var installed_gpu: Dictionary = candidate.get("gpu",{})
  if not installed_gpu.is_empty() and int(installed_gpu.get("length",0)) > int(item.get("max_gpu",0)):
   toast.emit("Видеокарта не помещается в новый корпус")
   return
  var installed_board: Dictionary = candidate.get("motherboard",{})
  if not installed_board.is_empty() and str(item.get("form","ATX")) == "mATX" and str(installed_board.get("form","ATX")) == "ATX":
   toast.emit("Материнская плата ATX не помещается в этот корпус")
   return
  GameState.current_build.case = item
  held.queue_free()
  held = null
  _build_case_visual()
  _refresh_cables()
  build_changed.emit()
  toast.emit("Корпус заменён: " + str(item.get("name","")))
  return
 candidate[category] = item
 if category == "cpu" and not candidate.motherboard.is_empty():
  if candidate.motherboard.socket != item.socket:
   toast.emit("Несовместимый сокет CPU и платы")
   return
  if item.get("ram","") != "" and candidate.motherboard.get("ram","") != item.get("ram"):
   toast.emit("Контроллер памяти CPU не поддерживает RAM платы")
   return
 if category == "motherboard":
  if not candidate.cpu.is_empty():
   if candidate.cpu.socket != item.socket:
    toast.emit("Несовместимый сокет CPU и платы")
    return
   if candidate.cpu.get("ram","") != "" and candidate.cpu.get("ram") != item.get("ram"):
    toast.emit("Эта плата не поддерживает память данного CPU")
    return
  for installed_ram in _component_array(GameState.current_build.get("ram",{})):
   if installed_ram is Dictionary and installed_ram.get("ram","") != item.get("ram",""):
    toast.emit("Новая плата не поддерживает установленную память")
    return
  var installed_ram_count := _component_array(GameState.current_build.get("ram",[])).size()
  if installed_ram_count > int(item.get("ram_slots",4)):
   toast.emit("На новой плате недостаточно слотов RAM")
   return
  var storage_errors := Compatibility.storage_slot_errors(item,_component_array(GameState.current_build.get("storage",[])))
  if not storage_errors.is_empty():
   toast.emit(storage_errors[0])
   return
 if category == "ram" and not candidate.motherboard.is_empty():
  if candidate.motherboard.ram != item.ram:
   toast.emit("Не подходит тип оперативной памяти")
   return
  var installed_ram_count := _component_array(GameState.current_build.get("ram",[])).size()
  if installed_ram_count >= int(candidate.motherboard.get("ram_slots",4)):
   toast.emit("На материнской плате закончились слоты RAM")
   return
 if category == "gpu" and not candidate.case.is_empty() and int(item.get("length",0)) > int(candidate.case.get("max_gpu",0)):
  toast.emit("Видеокарта не помещается в корпус")
  return
 if category == "motherboard" and not candidate.case.is_empty() and str(candidate.case.get("form","ATX")) == "mATX" and str(item.get("form","ATX")) == "ATX":
  toast.emit("Материнская плата ATX не помещается в корпус mATX")
  return
 if category == "cooler" and not candidate.cpu.is_empty() and int(item.get("max_tdp",0)) > 0 and int(candidate.cpu.get("tdp",0)) > int(item.get("max_tdp",0)):
  toast.emit("Этот кулер не справится с теплопакетом процессора")
  return
 if category == "cpu" and not candidate.cooler.is_empty() and int(candidate.cooler.get("max_tdp",0)) > 0 and int(item.get("tdp",0)) > int(candidate.cooler.get("max_tdp",0)):
  toast.emit("Сначала установи более мощный кулер")
  return
 if category in ["cpu","gpu"] and not candidate.psu.is_empty() and int(candidate.psu.get("wattage",0)) < Compatibility.estimate_power(candidate):
  toast.emit("Текущий блок питания не потянет эту конфигурацию")
  return
 if category == "psu" and int(item.get("wattage",0)) < Compatibility.estimate_power(candidate):
  toast.emit("Блок питания слишком слабый")
  return
 if category in ["ram","fan","storage"]:
  var multi_items: Array = _component_array(GameState.current_build.get(category,[]))
  var maximum_slots := 6
  if category == "ram":
   maximum_slots = 4
  elif category == "storage":
   var storage_board: Dictionary = candidate.get("motherboard",{})
   maximum_slots = 4 if storage_board.is_empty() else maxi(0,int(storage_board.get("m2_slots",2)) + int(storage_board.get("sata_ports",4)))
  if category == "storage":
   multi_items.append(item)
   var storage_errors := Compatibility.storage_slot_errors(candidate.get("motherboard",{}),multi_items)
   multi_items.pop_back()
   if not storage_errors.is_empty():
    toast.emit(storage_errors[0])
    return
  if multi_items.size() >= maximum_slots:
   var slot_label := "RAM" if category == "ram" else "накопителей" if category == "storage" else "вентиляторов"
   toast.emit("Все слоты %s уже заняты" % slot_label)
   return
  if category == "storage" and multi_items.is_empty():
   _reset_component_health("storage")
  multi_items.append(item)
  GameState.current_build[category] = multi_items
  held.reparent(case_root)
  var multi_target := _multi_slot_position(category,multi_items.size() - 1,item)
  _animate_component_install(held,multi_target)
  var multi_nodes: Array = installed_nodes.get(category,[])
  multi_nodes.append(held)
  installed_nodes[category] = multi_nodes
  held = null
  _refresh_cables()
  build_changed.emit()
  var installed_label := "Модуль RAM" if category == "ram" else "Накопитель" if category == "storage" else "Вентилятор"
  if category == "storage":
   var board: Dictionary = GameState.current_build.get("motherboard",{})
   var slot_summary := Compatibility.storage_slot_summary(board,multi_items)
   toast.emit("%s установлен • %s" % [installed_label,slot_summary])
  else:
   toast.emit("%s установлен • %d / %d" % [installed_label,multi_items.size(),maximum_slots])
  return
 if installed_nodes.has(category) and is_instance_valid(installed_nodes[category]):
  var previous: StaticBody3D = installed_nodes[category]
  previous.reparent(self)
  previous.position = Vector3(-3.2 + float(parts.size() % 5) * 0.65,1.2,-4.2)
  parts.append(previous)
 if category in ["cpu","gpu"]:
  _reset_component_health(category)
 GameState.current_build[category] = item
 held.reparent(case_root)
 _animate_component_install(held,slots.get(category,Vector3.ZERO))
 installed_nodes[category] = held
 held = null
 _refresh_cables()
 build_changed.emit()
 toast.emit("Компонент установлен")

func _animate_component_install(part: StaticBody3D, target_position: Vector3) -> void:
 # A short insertion motion makes component placement readable on touch screens.
 part.position = target_position + Vector3(0.0,0.28,0.42)
 part.rotation = Vector3(0.0,-0.45,0.0)
 var tween := create_tween()
 tween.set_trans(Tween.TRANS_BACK)
 tween.set_ease(Tween.EASE_OUT)
 tween.tween_property(part,"position",target_position,0.34)
 tween.parallel().tween_property(part,"rotation",Vector3(0.0,TAU,0.0),0.34)
 tween.tween_callback(func():
  if is_instance_valid(part):
   part.rotation = Vector3.ZERO
 )

func _furniture_half_extents(item: Dictionary, rotation_y: float = 0.0) -> Vector2:
 var half := Vector2(0.34,0.34)
 if str(item.get("id","")).begins_with("desk"):
  half = Vector2(0.62,0.42)
 elif str(item.get("id","")).begins_with("chair"):
  half = Vector2(0.34,0.34)
 var cosine := absf(cos(rotation_y))
 var sine := absf(sin(rotation_y))
 return Vector2(half.x * cosine + half.y * sine,half.x * sine + half.y * cosine)

func _can_place_furniture_at(item: Dictionary, position: Vector3, rotation_y: float, ignore_node: Node = null) -> bool:
 var candidate_half := _furniture_half_extents(item,rotation_y)
 var margin := 0.12
 for child in get_children():
  if child == ignore_node or not (child is StaticBody3D) or not child.has_meta("item") or not child.has_meta("placement_id"):
   continue
  var other_item: Dictionary = child.get_meta("item",{})
  if str(other_item.get("category","")) != "furniture":
   continue
  var other_position: Vector3 = child.position
  var other_rotation := float(child.rotation.y)
  var other_half := _furniture_half_extents(other_item,other_rotation)
  if absf(position.x - other_position.x) < candidate_half.x + other_half.x + margin and absf(position.z - other_position.z) < candidate_half.y + other_half.y + margin:
   return false
 return true

func _find_free_furniture_position(item: Dictionary, desired: Vector3, rotation_y: float) -> Vector3:
 var room_extent := 9.0 + float(int(SaveManager.data.get("unlocked_workshop",1)) - 1) * 2.5
 var snapped := Vector3(roundf(desired.x * 2.0) / 2.0,0.48,roundf(desired.z * 2.0) / 2.0)
 for ring in range(9):
  for x_step in range(-ring,ring + 1):
   for z_step in range(-ring,ring + 1):
    if ring > 0 and abs(x_step) != ring and abs(z_step) != ring:
     continue
    var candidate := snapped + Vector3(float(x_step) * 0.5,0.0,float(z_step) * 0.5)
    var half := _furniture_half_extents(item,rotation_y)
    if absf(candidate.x) + half.x > room_extent - 0.35 or absf(candidate.z) + half.y > room_extent - 0.35:
     continue
    if _can_place_furniture_at(item,candidate,rotation_y):
     return candidate
 return Vector3.INF

func _save_workshop_placement(item: Dictionary, world_position: Vector3, rotation_y: float = 0.0, placed_node: StaticBody3D = null) -> void:
 var layout: Array = SaveManager.data.get("workshop_layout",[])
 var placement_id := str(placed_node.get_meta("placement_id","")) if is_instance_valid(placed_node) else ""
 if placement_id.is_empty():
  placement_id = str(Time.get_unix_time_from_system()) + "_" + str(placed_node.get_instance_id()) if is_instance_valid(placed_node) else str(Time.get_unix_time_from_system())
  if is_instance_valid(placed_node):
   placed_node.set_meta("placement_id",placement_id)
 var entry := {
  "placement_id":placement_id,
  "id":str(item.get("id","")),
  "position":[world_position.x,world_position.y,world_position.z],
  "rotation_y":rotation_y
 }
 var updated := false
 for index in range(layout.size()):
  if layout[index] is Dictionary and str(layout[index].get("placement_id","")) == placement_id:
   layout[index] = entry
   updated = true
   break
 if not updated:
  layout.append(entry)
 SaveManager.data.workshop_layout = layout
 SaveManager.save_game()

func _restore_workshop_placements() -> void:
 var layout: Array = SaveManager.data.get("workshop_layout",[])
 for index in range(layout.size()):
  var entry = layout[index]
  if not (entry is Dictionary):
   continue
  var item: Dictionary = Catalog.get_item(str(entry.get("id","")))
  var saved_position = entry.get("position",[])
  if item.is_empty() or not (saved_position is Array) or saved_position.size() < 3:
   continue
  var placed := _make_part(item)
  placed.position = Vector3(float(saved_position[0]),float(saved_position[1]),float(saved_position[2]))
  placed.rotation = Vector3(0.0,float(entry.get("rotation_y",0.0)),0.0)
  var placement_id := str(entry.get("placement_id","legacy_" + str(index)))
  placed.set_meta("placement_id",placement_id)
  var category := str(item.get("category",""))
  if equipment_counts.has(category):
   equipment_counts[category] = int(equipment_counts[category]) + 1

func _component_array(value: Variant) -> Array:
 if value is Array:
  return value.duplicate()
 if value is Dictionary and not value.is_empty():
  return [value]
 return []

func _multi_slot_position(category: String, index: int, item: Dictionary = {}) -> Vector3:
 if category == "ram":
  return Vector3(0.23,0.3,-0.15 + float(index % 4) * 0.1)
 if category == "storage":
  var drive_interface := str(item.get("interface",""))
  if drive_interface.is_empty():
   drive_interface = "SATA" if str(item.get("id","")).begins_with("hdd") else "NVMe"
  var interface_index := 0
  var installed_drives := _component_array(GameState.current_build.get("storage",[]))
  for previous_index in range(mini(index,installed_drives.size())):
   var previous_drive = installed_drives[previous_index]
   if previous_drive is Dictionary:
    var previous_interface := str(previous_drive.get("interface",""))
    if previous_interface.is_empty():
     previous_interface = "SATA" if str(previous_drive.get("id","")).begins_with("hdd") else "NVMe"
    if previous_interface == drive_interface:
     interface_index += 1
  if drive_interface == "NVMe":
   var nvme_positions := [
    Vector3(0.05,0.405,-0.2),
    Vector3(0.05,0.405,0.02),
    Vector3(-0.15,0.405,0.22),
    Vector3(0.15,0.405,0.22),
    Vector3(-0.15,0.405,-0.2)
   ]
   return nvme_positions[interface_index % nvme_positions.size()]
  var sata_positions := [
   Vector3(-0.3,-0.39,-0.28),
   Vector3(-0.3,-0.47,-0.28),
   Vector3(-0.3,-0.55,-0.28),
   Vector3(-0.3,-0.63,-0.28),
   Vector3(-0.3,-0.39,0.28),
   Vector3(-0.3,-0.47,0.28),
   Vector3(-0.3,-0.55,0.28),
   Vector3(-0.3,-0.63,0.28)
  ]
  return sata_positions[interface_index % sata_positions.size()]
 var fan_positions := [
  Vector3(-0.4,0.72,0.2),
  Vector3(0.4,0.72,0.2),
  Vector3(-0.4,-0.65,0.2),
  Vector3(0.4,-0.65,0.2),
  Vector3(-0.42,0.0,-0.32),
  Vector3(0.42,0.0,-0.32)
 ]
 return fan_positions[index % fan_positions.size()]

func cable_route_settings() -> Dictionary:
 var routes := {"24pin":"clean","eps":"clean","pcie":"clean","sata":"clean"}
 var saved_routes: Variant = GameState.current_build.get("cable_routes",{})
 if saved_routes is Dictionary:
  for route_key in routes:
   var saved_mode := str(saved_routes.get(route_key,"clean"))
   if ["direct","clean","hidden"].has(saved_mode):
    routes[route_key] = saved_mode
 return routes

func cycle_cable_route(route_key: String) -> void:
 if not ["24pin","eps","pcie","sata"].has(route_key):
  return
 var routes := cable_route_settings()
 var modes := ["direct","clean","hidden"]
 var current_index := modes.find(str(routes.get(route_key,"clean")))
 routes[route_key] = modes[(current_index + 1) % modes.size()] if current_index >= 0 else "clean"
 GameState.current_build["cable_routes"] = routes
 if is_instance_valid(case_root):
  _refresh_cables()
 build_changed.emit()

func _make_cable_path(start: Vector3, finish: Vector3, route: String) -> Array:
 var points: Array[Vector3] = [start]
 match route:
  "direct":
   points.append(start.lerp(finish,0.5) + Vector3(0,0.025,0))
  "hidden":
   points.append(Vector3(start.x,start.y,-0.42))
   points.append(Vector3(finish.x,finish.y,-0.42))
  _:
   points.append(Vector3(start.x,0.16,0.34))
   points.append(Vector3(finish.x,0.16,0.34))
 points.append(finish)
 var segments: Array = []
 for point_index in range(points.size() - 1):
  segments.append(points[point_index])
  segments.append(points[point_index + 1])
 return segments

func _refresh_cables() -> void:
 if is_instance_valid(cable_node):
  cable_node.queue_free()
 cable_node = null
 var installed_psu = GameState.current_build.get("psu",{})
 if not (installed_psu is Dictionary) or installed_psu.is_empty():
  return
 var mesh := ImmediateMesh.new()
 var material := StandardMaterial3D.new()
 material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 material.albedo_color = Color(0.08,0.82,1.0)
 material.emission_enabled = true
 material.emission = Color(0.02,0.45,0.85)
 material.emission_energy_multiplier = 1.2
 var cable_paths: Array[Array] = []
 var routes: Dictionary = cable_route_settings()
 var board = GameState.current_build.get("motherboard",{})
 var cpu = GameState.current_build.get("cpu",{})
 var gpu = GameState.current_build.get("gpu",{})
 if board is Dictionary and not board.is_empty():
  # 24-pin motherboard power and CPU EPS power use independent player-selected routes.
  cable_paths.append(_make_cable_path(slots.psu + Vector3(0.18,0.08,0.08),Vector3(0.23,0.35,0.12),str(routes.get("24pin","clean"))))
  if cpu is Dictionary and not cpu.is_empty():
   cable_paths.append(_make_cable_path(slots.psu + Vector3(0.12,0.08,0.08),slots.cpu + Vector3(-0.12,0.08,-0.12),str(routes.get("eps","clean"))))
   if int(cpu.get("cpu_eps_8pin_required",1)) >= 2:
    cable_paths.append(_make_cable_path(slots.psu + Vector3(0.16,0.1,0.08),slots.cpu + Vector3(-0.04,0.08,-0.12),str(routes.get("eps","clean"))))
 if gpu is Dictionary and not gpu.is_empty() and int(gpu.get("tdp",0)) >= 150:
  # Dedicated PCIe power lead to the outer edge of the graphics card.
  cable_paths.append(_make_cable_path(slots.psu + Vector3(0.2,0.1,0.08),slots.gpu + Vector3(0.28,0.06,0.0),str(routes.get("pcie","clean"))))
 var storage_value = GameState.current_build.get("storage",[])
 var storage_items: Array = _component_array(storage_value)
 for storage_index in range(storage_items.size()):
  var drive = storage_items[storage_index]
  if not (drive is Dictionary):
   continue
  var drive_interface := str(drive.get("interface",""))
  if drive_interface.is_empty():
   drive_interface = "SATA" if str(drive.get("id","")).begins_with("hdd") else "NVMe"
  if drive_interface == "SATA":
   var drive_position := _multi_slot_position("storage",storage_index,drive)
   cable_paths.append(_make_cable_path(slots.psu + Vector3(0.18,0.06,0.08),drive_position + Vector3(0.0,0.04,0.08),str(routes.get("sata","clean"))))
 mesh.surface_begin(Mesh.PRIMITIVE_LINES,material)
 for path in cable_paths:
  for segment in range(0,path.size()-1,2):
   mesh.surface_add_vertex(path[segment])
   mesh.surface_add_vertex(path[segment+1])
 mesh.surface_end()
 if cable_paths.is_empty():
  return
 cable_node = MeshInstance3D.new()
 cable_node.name = "Power Cable Routing"
 cable_node.mesh = mesh
 case_root.add_child(cable_node)

func jump() -> void:
 if player.is_on_floor():
  player.velocity.y = 5.5

func _add_animated_fan_rotor(parent: Node3D, rotor_name: String, position: Vector3, radius: float, blade_count: int, spin_speed: float) -> Node3D:
 var rotor := Node3D.new()
 rotor.name = rotor_name
 rotor.position = position
 rotor.set_meta("spin_axis",Vector3.UP)
 rotor.set_meta("spin_speed",spin_speed)
 parent.add_child(rotor)
 var hub := MeshInstance3D.new()
 var hub_mesh := CylinderMesh.new()
 hub_mesh.top_radius = radius * 0.30
 hub_mesh.bottom_radius = radius * 0.30
 hub_mesh.height = 0.008
 hub.mesh = hub_mesh
 var hub_material := StandardMaterial3D.new()
 hub_material.albedo_color = _rgb_color()
 hub_material.emission_enabled = true
 hub_material.emission = _rgb_color()
 hub_material.emission_energy_multiplier = 1.1
 hub.material_override = hub_material
 rotor.add_child(hub)
 for blade_index in range(blade_count):
  var angle := TAU * float(blade_index) / float(blade_count)
  var blade := MeshInstance3D.new()
  var blade_mesh := BoxMesh.new()
  blade_mesh.size = Vector3(radius * 0.18,0.006,radius * 0.62)
  blade.mesh = blade_mesh
  blade.position = Vector3(cos(angle) * radius * 0.48,0,sin(angle) * radius * 0.48)
  blade.rotation.y = -angle
  rotor.add_child(blade)
 rotating_fans.append(rotor)
 return rotor

func _add_component_details(parent: Node3D, category: String, item: Dictionary = {}) -> void:
 match category:
  "motherboard":
   # CPU socket and VRM heatsinks.
   _detail_box(parent,Vector3(-0.08,0.045,0),Vector3(0.16,0.025,0.16),Color(0.55,0.58,0.62))
   _detail_box(parent,Vector3(-0.08,0.061,0),Vector3(0.105,0.008,0.105),Color(0.18,0.22,0.29))
   _detail_box(parent,Vector3(-0.2,0.045,-0.14),Vector3(0.12,0.025,0.18),Color(0.18,0.2,0.24))
   _detail_box(parent,Vector3(-0.2,0.045,0.14),Vector3(0.12,0.025,0.18),Color(0.18,0.2,0.24))
   # Four DIMM slots along the right edge of the CPU socket.
   for dimm_index in range(4):
    _detail_box(parent,Vector3(0.105,0.047,-0.16 + float(dimm_index) * 0.095),Vector3(0.018,0.012,0.078),Color(0.08,0.1,0.14))
    _detail_box(parent,Vector3(0.105,0.055,-0.16 + float(dimm_index) * 0.095),Vector3(0.009,0.004,0.06),Color(0.78,0.62,0.22))
   # PCI Express x16 and auxiliary expansion slots.
   _detail_box(parent,Vector3(0.0,0.047,0.105),Vector3(0.43,0.012,0.025),Color(0.08,0.1,0.14))
   _detail_box(parent,Vector3(0.0,0.055,0.105),Vector3(0.37,0.004,0.012),Color(0.78,0.62,0.22))
   _detail_box(parent,Vector3(0.0,0.047,0.17),Vector3(0.31,0.01,0.014),Color(0.12,0.14,0.18))
   _detail_box(parent,Vector3(0.0,0.047,0.205),Vector3(0.31,0.01,0.014),Color(0.12,0.14,0.18))
   # M.2 storage sockets, chipset heatsink and SATA connectors.
   _detail_box(parent,Vector3(-0.02,0.048,-0.2),Vector3(0.2,0.012,0.035),Color(0.12,0.15,0.2))
   _detail_box(parent,Vector3(-0.02,0.056,-0.2),Vector3(0.13,0.004,0.018),Color(0.78,0.62,0.22))
   _detail_box(parent,Vector3(0.15,0.047,0.21),Vector3(0.075,0.018,0.07),Color(0.18,0.2,0.25))
   _detail_box(parent,Vector3(0.2,0.047,-0.04),Vector3(0.025,0.025,0.13),Color(0.72,0.55,0.18))
   # 24-pin power header and rear I/O shroud.
   _detail_box(parent,Vector3(0.235,0.045,0.12),Vector3(0.025,0.03,0.12),Color(0.12,0.14,0.18))
   _detail_box(parent,Vector3(-0.22,0.045,-0.2),Vector3(0.09,0.045,0.055),Color(0.24,0.28,0.34))
  "gpu":
   # Fan count, shroud finish and lighting adapt to the selected card.
   var gpu_length := int(item.get("length",320))
   var gpu_tdp := int(item.get("tdp",250))
   var fan_count := 2 if gpu_length < 285 or gpu_tdp < 200 else 3
   var fan_start := -0.22 if fan_count == 3 else -0.12
   var fan_step := 0.22 if fan_count == 3 else 0.24
   var fan_radius := 0.078 if fan_count == 3 else 0.084
   var gpu_brand := str(item.get("brand","")).to_lower()
   var shroud_color := Color(0.13,0.16,0.22)
   if gpu_brand.contains("asus"):
    shroud_color = Color(0.17,0.19,0.25)
   elif gpu_brand.contains("msi"):
    shroud_color = Color(0.2,0.12,0.14)
   elif gpu_brand.contains("sapphire") or gpu_brand.contains("powercolor"):
    shroud_color = Color(0.12,0.18,0.2)
   elif gpu_brand.contains("intel"):
    shroud_color = Color(0.1,0.2,0.28)
   for fan_index in range(fan_count):
    var fan_x := fan_start + float(fan_index) * fan_step
    _detail_cylinder(parent,Vector3(fan_x,0.085,0),fan_radius,0.025,Color(0.035,0.045,0.065))
    var fan_rotor := Node3D.new()
    fan_rotor.name = "AnimatedGPUFanRotor_%d" % fan_index
    fan_rotor.position = Vector3(fan_x,0.101,0)
    fan_rotor.set_meta("spin_axis",Vector3.UP)
    fan_rotor.set_meta("spin_speed",7.5)
    parent.add_child(fan_rotor)
    rotating_fans.append(fan_rotor)
    var fan_hub := MeshInstance3D.new()
    var hub_mesh := CylinderMesh.new()
    hub_mesh.top_radius = 0.027
    hub_mesh.bottom_radius = 0.027
    hub_mesh.height = 0.008
    fan_hub.mesh = hub_mesh
    var hub_material := StandardMaterial3D.new()
    hub_material.albedo_color = _rgb_color()
    hub_material.emission_enabled = true
    hub_material.emission = _rgb_color()
    hub_material.emission_energy_multiplier = 1.2
    fan_hub.material_override = hub_material
    fan_rotor.add_child(fan_hub)
    for blade_index in range(5):
     var blade_angle := TAU * float(blade_index) / 5.0
     var blade := MeshInstance3D.new()
     var blade_mesh := BoxMesh.new()
     blade_mesh.size = Vector3(0.012,0.006,0.052)
     blade.mesh = blade_mesh
     blade.position = Vector3(cos(blade_angle) * fan_radius * 0.48,0,sin(blade_angle) * fan_radius * 0.48)
     blade.rotation.y = -blade_angle
     fan_rotor.add_child(blade)
   _detail_box(parent,Vector3(0,0.08,0),Vector3(0.18,0.025,0.19),shroud_color)
   _detail_box(parent,Vector3(0,0.096,0.096),Vector3(0.42,0.006,0.012),_rgb_color())
   # Backplate, PCIe edge connector and display-output bracket.
   _detail_box(parent,Vector3(0,0.025,0),Vector3(0.62,0.018,0.19),Color(0.16,0.18,0.22))
   _detail_box(parent,Vector3(0,0.045,-0.108),Vector3(0.48,0.008,0.012),Color(0.78,0.62,0.22))
   _detail_box(parent,Vector3(-0.32,0.08,0),Vector3(0.018,0.11,0.2),Color(0.72,0.75,0.8))
   # Two mounting screws and a discreet anti-sag support rail.
   _detail_cylinder(parent,Vector3(-0.285,0.09,-0.09),0.012,0.012,Color(0.72,0.75,0.8))
   _detail_cylinder(parent,Vector3(-0.285,0.09,0.09),0.012,0.012,Color(0.72,0.75,0.8))
   _detail_box(parent,Vector3(0.12,-0.025,0.12),Vector3(0.035,0.09,0.035),Color(0.22,0.25,0.31))
   _detail_box(parent,Vector3(0.12,-0.07,0.12),Vector3(0.12,0.018,0.08),Color(0.72,0.75,0.8))
  "cpu":
   _detail_box(parent,Vector3(0,0.04,0),Vector3(0.15,0.018,0.15),Color(0.72,0.76,0.82))
   _detail_box(parent,Vector3(0,0.051,0),Vector3(0.08,0.004,0.08),Color(0.18,0.22,0.29))
   # Gold contact pads visible along the processor substrate edges.
   for contact_index in range(5):
    var contact_offset := -0.052 + float(contact_index) * 0.026
    _detail_box(parent,Vector3(contact_offset,0.035,0.083),Vector3(0.012,0.004,0.008),Color(0.88,0.68,0.24))
    _detail_box(parent,Vector3(contact_offset,0.035,-0.083),Vector3(0.012,0.004,0.008),Color(0.88,0.68,0.24))
  "ram":
   _detail_box(parent,Vector3(0,0.145,0),Vector3(0.1,0.015,0.07),Color(0.1,0.12,0.18))
   _detail_box(parent,Vector3(0,-0.145,0),Vector3(0.1,0.018,0.075),Color(0.78,0.62,0.22))
   _detail_box(parent,Vector3(0.061,0.02,0),Vector3(0.008,0.2,0.055),_rgb_color())
   for chip_index in range(4):
    _detail_box(parent,Vector3(-0.045 + float(chip_index) * 0.03,0.015,0.041),Vector3(0.018,0.035,0.006),Color(0.13,0.15,0.19))
  "storage":
   var drive_interface := str(item.get("interface","NVMe"))
   if drive_interface == "NVMe":
    _detail_box(parent,Vector3(0,0.065,0),Vector3(0.16,0.012,0.13),Color(0.08,0.1,0.15))
    for chip_index in range(2):
     _detail_box(parent,Vector3(-0.035 + float(chip_index) * 0.07,0.074,0),Vector3(0.045,0.008,0.055),Color(0.16,0.75,0.82))
    _detail_box(parent,Vector3(0.105,0.064,0),Vector3(0.018,0.01,0.12),Color(0.78,0.62,0.22))
   else:
    var is_hdd := str(item.get("form_factor","")).begins_with("3.5")
    var drive_size := Vector3(0.2,0.06,0.16) if is_hdd else Vector3(0.18,0.035,0.13)
    _detail_box(parent,Vector3(0,0.06,0),drive_size,Color(0.12,0.15,0.2) if is_hdd else Color(0.16,0.18,0.22))
    _detail_box(parent,Vector3(0,0.06 + drive_size.y * 0.52,0),Vector3(0.1,0.006,0.035),Color(0.16,0.75,0.82))
    _detail_box(parent,Vector3(0.105,0.06,0),Vector3(0.018,0.02,0.1),Color(0.78,0.62,0.22))
    for screw_index in range(4):
     var screw_x := -0.08 if screw_index < 2 else 0.08
     var screw_z := -0.055 if screw_index % 2 == 0 else 0.055
     _detail_cylinder(parent,Vector3(screw_x,0.06 + drive_size.y * 0.55,screw_z),0.008,0.006,Color(0.72,0.75,0.8))
  "cooler":
   if str(item.get("cooler_type","air")) == "aio":
    # AIO pump head, illuminated cap, braided hose connectors and radiator fins.
    _detail_box(parent,Vector3(0,0.105,0),Vector3(0.31,0.045,0.24),Color(0.12,0.15,0.2))
    for fin_index in range(10):
     var fin_x := -0.14 + float(fin_index) * 0.031
     _detail_box(parent,Vector3(fin_x,0.135,0),Vector3(0.008,0.012,0.21),Color(0.58,0.62,0.68))
    var radiator_fan_count := 3 if int(item.get("radiator_mm",240)) >= 360 else 2
     for radiator_fan_index in range(radiator_fan_count):
      var radiator_fan_x := -0.1 + float(radiator_fan_index) * 0.1 if radiator_fan_count == 3 else -0.055 + float(radiator_fan_index) * 0.11
      _add_animated_fan_rotor(parent,"AnimatedAIOFanRotor_%d" % radiator_fan_index,Vector3(radiator_fan_x,0.151,0),0.043,7,6.8)
     _detail_cylinder(parent,Vector3(0,0.075,0),0.075,0.04,Color(0.08,0.1,0.15))
    _detail_cylinder(parent,Vector3(0,0.1,0),0.042,0.012,_rgb_color())
    _detail_cylinder(parent,Vector3(-0.1,0.06,0.1),0.012,0.12,Color(0.08,0.1,0.14))
    _detail_cylinder(parent,Vector3(0.1,0.06,0.1),0.012,0.12,Color(0.08,0.1,0.14))
    _detail_box(parent,Vector3(0,0.15,-0.09),Vector3(0.12,0.008,0.018),Color(0.78,0.62,0.22))
   else:
    # Tower heatsink fins, heat pipes and an illuminated fan hub.
    _detail_box(parent,Vector3(0,0.105,0),Vector3(0.3,0.08,0.24),Color(0.24,0.27,0.32))
    for fin_index in range(7):
     var fin_x := -0.13 + float(fin_index) * 0.043
     _detail_box(parent,Vector3(fin_x,0.16,0),Vector3(0.012,0.035,0.22),Color(0.58,0.62,0.68))
    for pipe_index in range(3):
     _detail_cylinder(parent,Vector3(-0.07 + float(pipe_index) * 0.07,0.06,0.13),0.012,0.22,Color(0.72,0.55,0.24))
    var air_cooler_fan_count := 2 if int(item.get("max_tdp",150)) >= 200 else 1
     for air_fan_index in range(air_cooler_fan_count):
      var air_fan_x := -0.075 if air_cooler_fan_count == 2 and air_fan_index == 0 else 0.075 if air_cooler_fan_count == 2 else 0.0
      _add_animated_fan_rotor(parent,"AnimatedAirCoolerFanRotor_%d" % air_fan_index,Vector3(air_fan_x,0.105,0.13),0.065,7,6.2)
     _detail_cylinder(parent,Vector3(0,0.08,0),0.15,0.04,Color(0.12,0.15,0.2))
    _detail_cylinder(parent,Vector3(0,0.105,0),0.045,0.012,_rgb_color())
  "fan":
   _detail_cylinder(parent,Vector3(0,0.08,0),0.15,0.04,Color(0.08,0.1,0.16))
   _detail_cylinder(parent,Vector3(0,0.105,0),0.045,0.012,_rgb_color())
  "psu":
   _detail_cylinder(parent,Vector3(0,0.065,0),0.13,0.02,Color(0.07,0.09,0.13))
   _add_animated_fan_rotor(parent,"AnimatedPSUFanRotor",Vector3(0,0.083,0),0.105,9,5.4)
   for vent_index in range(8):
    var vent_angle := TAU * float(vent_index) / 8.0
    _detail_box(parent,Vector3(cos(vent_angle) * 0.085,0.08,sin(vent_angle) * 0.085),Vector3(0.012,0.004,0.035),Color(0.28,0.32,0.38))
  "monitor":
   _detail_box(parent,Vector3(0,0,0.046),Vector3(0.62,0.37,0.012),Color(0.025,0.12,0.2))
   _detail_box(parent,Vector3(0,-0.27,0),Vector3(0.07,0.16,0.07),Color(0.24,0.28,0.34))
   _detail_box(parent,Vector3(0,-0.36,0),Vector3(0.28,0.025,0.16),Color(0.18,0.22,0.29))
  "keyboard":
   for row in range(4):
    for col in range(12):
     _detail_box(parent,Vector3(-0.22 + float(col) * 0.04,0.03,-0.07 + float(row) * 0.045),Vector3(0.027,0.018,0.027),Color(0.18,0.22,0.29))
  "mouse":
   _detail_box(parent,Vector3(0,0.03,0.035),Vector3(0.012,0.008,0.07),Color(0.08,0.1,0.14))
   _detail_cylinder(parent,Vector3(0,0.033,0.005),0.014,0.012,_rgb_color())




func _reset_component_health(category: String) -> void:
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{}).duplicate(true)
 var health: Dictionary = maintenance.get("health",{}).duplicate(true)
 health[category] = 100.0
 maintenance["health"] = health
 GameState.current_build["maintenance"] = maintenance

func simulate_usage() -> void:
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{"dust":0.0,"paste_quality":1.0,"health":{}}).duplicate(true)
 maintenance["dust"] = minf(100.0,float(maintenance.get("dust",0.0)) + 10.0)
 maintenance["paste_quality"] = maxf(0.0,float(maintenance.get("paste_quality",1.0)) - 0.1)
 var health: Dictionary = maintenance.get("health",{}).duplicate(true)
 for category in ["cpu","gpu"]:
  if not GameState.current_build.get(category,{}).is_empty():
   health[category] = maxf(0.0,float(health.get(category,100.0)) - 3.0)
 if not _component_array(GameState.current_build.get("storage",[])).is_empty():
  health["storage"] = maxf(0.0,float(health.get("storage",100.0)) - 1.5)
 maintenance["health"] = health
 GameState.current_build["maintenance"] = maintenance
 var thermal := Benchmark.run_benchmark(GameState.current_build)
 build_changed.emit()
 toast.emit("Износ смоделирован • CPU %d°C / GPU %d°C • состояние CPU/GPU: %d%%/%d%%" % [thermal.estimated_cpu_temp,thermal.estimated_gpu_temp,int(thermal.cpu_health),int(thermal.gpu_health)])

func _has_installed_component(value: Variant) -> bool:
 if value is Dictionary:
  return not value.is_empty()
 if value is Array:
  return not value.is_empty()
 return false

func get_repair_options() -> Array[Dictionary]:
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{})
 var health: Dictionary = maintenance.get("health",{})
 var options: Array[Dictionary] = []
 for category in ["cpu","gpu","storage"]:
  var installed = GameState.current_build.get(category,{})
  if not _has_installed_component(installed):
   continue
  var condition := clampf(float(health.get(category,100.0)),0.0,100.0)
  var cost := int(ceil((100.0 - condition) * 0.8))
  options.append({"category":category,"health":condition,"cost":cost})
 return options

func repair_component(category: String) -> void:
 if not ["cpu","gpu","storage"].has(category):
  toast.emit("Неизвестная категория ремонта")
  return
 var installed = GameState.current_build.get(category,{})
 if not _has_installed_component(installed):
  toast.emit("Эта деталь не установлена")
  return
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{"dust":0.0,"paste_quality":1.0,"health":{}}).duplicate(true)
 var health: Dictionary = maintenance.get("health",{}).duplicate(true)
 var condition := clampf(float(health.get(category,100.0)),0.0,100.0)
 if condition >= 99.99:
  toast.emit("Этот компонент исправен и не нуждается в ремонте")
  return
 var repair_cost := int(ceil((100.0 - condition) * 0.8))
 if GameState.current_mode != "sandbox" and not SaveManager.spend_money(repair_cost):
  toast.emit("Недостаточно средств: ремонт стоит €%d" % repair_cost)
  return
 health[category] = 100.0
 maintenance["health"] = health
 GameState.current_build["maintenance"] = maintenance
 build_changed.emit()
 toast.emit("Ремонт завершён: %s • ресурс восстановлен • €%d" % [category.to_upper(),repair_cost])

func clean_dust() -> void:
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{"dust":0.0,"paste_quality":1.0}).duplicate(true)
 var dust_level := clampf(float(maintenance.get("dust",0.0)),0.0,100.0)
 if dust_level <= 0.0:
  toast.emit("Система охлаждения уже очищена")
  return
 if GameState.current_mode != "sandbox" and not SaveManager.spend_money(15):
  toast.emit("Недостаточно средств: очистка стоит €15")
  return
 maintenance["dust"] = 0.0
 GameState.current_build["maintenance"] = maintenance
 toast.emit("Очистка завершена • пыль удалена • температуры улучшены")
 build_changed.emit()

func replace_thermal_paste() -> void:
 var cpu: Dictionary = GameState.current_build.get("cpu",{})
 var cooler: Dictionary = GameState.current_build.get("cooler",{})
 if cpu.is_empty() or cooler.is_empty():
  toast.emit("Для замены термопасты установи процессор и кулер")
  return
 var maintenance: Dictionary = GameState.current_build.get("maintenance",{"dust":0.0,"paste_quality":1.0}).duplicate(true)
 var quality := clampf(float(maintenance.get("paste_quality",1.0)),0.0,1.0)
 if quality >= 0.999:
  toast.emit("Термопаста в хорошем состоянии")
  return
 if GameState.current_mode != "sandbox" and not SaveManager.spend_money(25):
  toast.emit("Недостаточно средств: термопаста стоит €25")
  return
 maintenance["paste_quality"] = 1.0
 GameState.current_build["maintenance"] = maintenance
 toast.emit("Термопаста заменена • эффективность охлаждения восстановлена")
 build_changed.emit()

func _detail_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
 var detail := MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = size
 detail.mesh = box
 detail.position = pos
 var material := StandardMaterial3D.new()
 material.albedo_color = color
 material.metallic = 0.45
 material.roughness = 0.32
 detail.material_override = material
 parent.add_child(detail)

func _detail_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color) -> void:
 var detail := MeshInstance3D.new()
 var cylinder := CylinderMesh.new()
 cylinder.top_radius = radius
 cylinder.bottom_radius = radius
 cylinder.height = height
 detail.mesh = cylinder
 detail.position = pos
 var material := StandardMaterial3D.new()
 material.albedo_color = color
 material.metallic = 0.35
 material.roughness = 0.35
 detail.material_override = material
 parent.add_child(detail)
