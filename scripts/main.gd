extends Node3D

const JOYSTICK_RADIUS := 76.0
const MOVE_SPEED := 4.2
const LOOK_SENSITIVITY := 0.004

var camera: Camera3D
var player: CharacterBody3D
var pitch := 0.0
var move_input := Vector2.ZERO
var joystick_touch := -1
var look_touch := -1
var joystick_origin := Vector2.ZERO
var interact_label: Label
var status_label: Label
var held_part: Node3D
var parts: Array[Node3D] = []
var placed_count := 0
var touch_points := {}

func _ready() -> void:
	_build_world()
	_build_player()
	_build_ui()
	_spawn_parts()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.63, 0.82)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)

	_box("Workshop floor", Vector3(0, -0.15, 0), Vector3(18, 0.3, 18), Color(0.10, 0.13, 0.19))
	var floor_body := StaticBody3D.new()
	floor_body.position = Vector3(0, -0.15, 0)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(18, 0.3, 18)
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	add_child(floor_body)
	_box("Back wall", Vector3(0, 2.4, -8.8), Vector3(18, 4.8, 0.25), Color(0.055, 0.07, 0.12))
	_box("Left wall", Vector3(-8.8, 2.4, 0), Vector3(0.25, 4.8, 18), Color(0.055, 0.07, 0.12))
	_box("Workbench", Vector3(0, 1.0, -2.0), Vector3(4.8, 0.18, 1.6), Color(0.16, 0.19, 0.27))
	_box("Workbench legs", Vector3(0, 0.48, -2.0), Vector3(4.5, 0.9, 1.35), Color(0.07, 0.09, 0.14))
	_box("Neon strip", Vector3(0, 2.05, -2.82), Vector3(4.5, 0.035, 0.035), Color(0.05, 0.75, 1.0), true)
	_box("Shelf", Vector3(-5.4, 1.8, -4.7), Vector3(2.4, 0.12, 0.8), Color(0.12, 0.15, 0.22))
	_box("Shelf upper", Vector3(-5.4, 3.0, -4.7), Vector3(2.4, 0.12, 0.8), Color(0.12, 0.15, 0.22))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.1, 3.6)
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	player.add_child(collision)

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.55, 0)
	camera.current = true
	player.add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 30)
	crosshair.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-8, -19)
	layer.add_child(crosshair)

	status_label = Label.new()
	status_label.text = "МАСТЕРСКАЯ  •  УРОВЕНЬ 1"
	status_label.position = Vector2(24, 20)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	layer.add_child(status_label)

	interact_label = Label.new()
	interact_label.text = "Коснись предмета и нажми ВЗЯТЬ"
	interact_label.position = Vector2(24, 54)
	interact_label.add_theme_font_size_override("font_size", 15)
	interact_label.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	layer.add_child(interact_label)

	var joystick_hint := Label.new()
	joystick_hint.text = "ДВИЖЕНИЕ"
	joystick_hint.position = Vector2(38, -54)
	joystick_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joystick_hint.add_theme_font_size_override("font_size", 12)
	joystick_hint.add_theme_color_override("font_color", Color(0.55, 0.7, 0.85))
	layer.add_child(joystick_hint)

	var action := Button.new()
	action.text = "ВЗЯТЬ / УСТАНОВИТЬ"
	action.position = Vector2(-190, -105)
	action.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	action.size = Vector2(174, 62)
	action.add_theme_font_size_override("font_size", 14)
	action.pressed.connect(_interact)
	layer.add_child(action)

	var hint := Label.new()
	hint.text = "ЛЕВАЯ СТОРОНА — ХОДЬБА   •   ПРАВАЯ — ОБЗОР"
	hint.position = Vector2(0, -28)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.55, 0.65, 0.78))
	layer.add_child(hint)

func _spawn_parts() -> void:
	_make_part("Материнская плата", Vector3(-1.35, 1.24, -2.0), Vector3(0.72, 0.06, 0.9), Color(0.08, 0.48, 0.32))
	_make_part("Видеокарта", Vector3(-0.25, 1.24, -2.0), Vector3(0.95, 0.13, 0.32), Color(0.12, 0.42, 0.8))
	_make_part("Процессор", Vector3(0.8, 1.24, -2.0), Vector3(0.32, 0.08, 0.32), Color(0.7, 0.72, 0.78))
	_make_part("Оперативная память", Vector3(1.55, 1.24, -2.0), Vector3(0.18, 0.3, 0.12), Color(0.55, 0.18, 0.8))
	_make_part("Корпус ПК", Vector3(2.4, 1.15, -3.2), Vector3(0.9, 1.7, 0.75), Color(0.09, 0.12, 0.19))

func _make_part(part_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var part := Node3D.new()
	part.name = part_name
	part.position = pos
	add_child(part)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.35
	material.roughness = 0.32
	mesh.material_override = material
	part.add_child(mesh)
	var outline := MeshInstance3D.new()
	var glow := BoxMesh.new()
	glow.size = size * 1.035
	outline.mesh = glow
	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = Color(color.r, color.g, color.b, 0.18)
	glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outline.material_override = glow_mat
	part.add_child(outline)
	part.set_meta("part_name", part_name)
	parts.append(part)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, emissive := false) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = label
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.25
	mat.roughness = 0.55
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.2
	mesh.material_override = mat
	add_child(mesh)

func _physics_process(_delta: float) -> void:
	var direction := Vector3(move_input.x, 0, move_input.y)
	direction = player.global_transform.basis * direction
	direction.y = 0
	if direction.length() > 1.0:
		direction = direction.normalized()
	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * _delta
	else:
		player.velocity.y = 0
	player.move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.45 and event.position.y > get_viewport().get_visible_rect().size.y * 0.48:
				joystick_touch = event.index
				joystick_origin = event.position
			else:
				look_touch = event.index
		else:
			touch_points.erase(event.index)
			if event.index == joystick_touch:
				joystick_touch = -1
				move_input = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch:
			var delta := event.position - joystick_origin
			move_input = (delta / JOYSTICK_RADIUS).limit_length(1.0)
		elif event.index == look_touch:
			_rotate_view(event.relative)

func _rotate_view(relative: Vector2) -> void:
	player.rotate_y(-relative.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - relative.y * LOOK_SENSITIVITY, -1.25, 1.25)
	camera.rotation.x = pitch

func _interact() -> void:
	if held_part != null:
		var target := Vector3(0, 1.4, -1.3)
		held_part.reparent(self)
		held_part.global_position = player.global_position + (-player.global_transform.basis.z * 1.35) + Vector3(0, 0.2, 0)
		held_part.rotation = Vector3.ZERO
		held_part = null
		placed_count += 1
		status_label.text = "УСТАНОВЛЕНО: %d / 5" % placed_count
		interact_label.text = "Деталь размещена. Можно взять следующую."
		return
	var nearest: Node3D
	var best_distance := 3.0
	for part in parts:
		if not is_instance_valid(part):
			continue
		var distance := camera.global_position.distance_to(part.global_position)
		var to_part := (part.global_position - camera.global_position).normalized()
		var facing := -camera.global_transform.basis.z.dot(to_part)
		if facing > 0.82 and distance < best_distance:
			best_distance = distance
			nearest = part
	if nearest != null:
		held_part = nearest
		held_part.reparent(camera)
		held_part.position = Vector3(0.35, -0.25, -0.9)
		held_part.rotation = Vector3(0.15, 0.25, 0)
		interact_label.text = "В руках: " + str(held_part.get_meta("part_name"))
	else:
		interact_label.text = "Подойди ближе и посмотри на деталь."
