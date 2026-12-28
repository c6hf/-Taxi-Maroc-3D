extends Node3D

# TAXI MAROC 3D — Godot 4.8 project foundation.
# Real licensed vehicle/building assets will be added in the next production pass.

var taxi: CharacterBody3D
var camera_rig: Node3D
var speed := 0.0
var steering := 0.0
var money := 0
var mission_active := false
var mission_target := Vector3(0, 0, -80)
var hud_label: Label
var drive_buttons := {}

func _ready() -> void:
	_build_world()
	_build_taxi()
	_build_camera()
	_build_hud()
	_update_hud()

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.53, 0.72, 0.88)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.82)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.2
	add_child(sun)

	_add_box("Road", Vector3(0, -0.12, -45), Vector3(18, 0.2, 150), Color(0.12, 0.13, 0.14))
	_add_box("Sidewalk_L", Vector3(-10, 0, -45), Vector3(2, 0.35, 150), Color(0.68, 0.65, 0.58))
	_add_box("Sidewalk_R", Vector3(10, 0, -45), Vector3(2, 0.35, 150), Color(0.68, 0.65, 0.58))
	for z in range(-110, 25, 12):
		_add_box("LaneMark", Vector3(0, 0.005, z), Vector3(0.18, 0.025, 5), Color(0.92, 0.88, 0.68))
	for side in [-1, 1]:
		for i in range(10):
			var z := -i * 13.0 - 5.0
			var h := 7.0 + float((i * 7) % 5)
			var w := 7.0 + float((i * 3) % 4)
			_add_building(Vector3(side * (15.0 + w * 0.5), h * 0.5, z), Vector3(w, h, 9.0), i, side)
	for z in range(-100, 15, 22):
		_add_palm(Vector3(-11.5, 0, z))
		_add_palm(Vector3(11.5, 0, z - 8))

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	node.material_override = mat
	add_child(node)
	return node

func _add_building(pos: Vector3, size: Vector3, idx: int, side: int) -> void:
	var palette := [Color("#d9b98d"), Color("#e7d5b6"), Color("#c99c72"), Color("#eee0c8"), Color("#bfa184")]
	var body := _add_box("RabatBlock_%02d" % idx, pos, size, palette[idx % palette.size()])
	body.position.y = pos.y
	for floor_index in range(int(size.y / 2.6)):
		for column in range(2):
			var x := pos.x - side * (size.x * 0.24) + side * column * (size.x * 0.48)
			var z := pos.z - size.z * 0.5 - 0.03
			_add_box("Window", Vector3(x, 1.5 + floor_index * 2.5, z), Vector3(0.85, 1.15, 0.08), Color("#6e8790"))
	_add_box("RoofRim", Vector3(pos.x, size.y + 0.12, pos.z), Vector3(size.x + 0.25, 0.25, size.z + 0.25), Color("#eee5d5"))

func _add_palm(pos: Vector3) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.25
	trunk.height = 4.2
	var t := MeshInstance3D.new()
	t.mesh = trunk
	t.position = pos + Vector3(0, 2.1, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("#79563b")
	t.material_override = bark
	add_child(t)
	for n in range(7):
		var leaf := _add_box("PalmLeaf", pos + Vector3(cos(n * TAU / 7.0) * 1.0, 4.2, sin(n * TAU / 7.0) * 1.0), Vector3(2.4, 0.12, 0.48), Color("#397448"))
		leaf.rotation.y = n * TAU / 7.0
		leaf.rotation.z = -0.18

func _build_taxi() -> void:
	taxi = CharacterBody3D.new()
	taxi.name = "Taxi"
	add_child(taxi)
	var body := _mesh_box(Vector3(1.95, 0.65, 3.9), Color("#c51f2b"))
	body.position.y = 0.85
	taxi.add_child(body)
	var cabin := _mesh_box(Vector3(1.55, 0.72, 1.85), Color("#b9d2d8"))
	cabin.position = Vector3(0, 1.5, -0.15)
	taxi.add_child(cabin)
	var roof := _mesh_box(Vector3(0.7, 0.2, 0.45), Color("#f5e6bd"))
	roof.position = Vector3(0, 2.0, -0.1)
	taxi.add_child(roof)
	for x in [-0.98, 0.98]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wm := CylinderMesh.new()
			wm.top_radius = 0.36
			wm.bottom_radius = 0.36
			wm.height = 0.22
			wheel.mesh = wm
			wheel.rotation.z = PI / 2
			wheel.position = Vector3(x, 0.42, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color("#171717")
			wheel.material_override = rubber
			taxi.add_child(wheel)
	taxi.position = Vector3(0, 0, 6)

func _mesh_box(size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
	node.material_override = mat
	return node

func _build_camera() -> void:
	camera_rig = Node3D.new()
	add_child(camera_rig)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.5, 10)
	camera.rotation_degrees = Vector3(-18, 0, 0)
	camera.current = true
	camera_rig.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_label = Label.new()
	hud_label.position = Vector2(24, 20)
	hud_label.add_theme_font_size_override("font_size", 25)
	layer.add_child(hud_label)
	var controls := HBoxContainer.new()
	controls.anchor_left = 0.0
	controls.anchor_top = 1.0
	controls.anchor_right = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_top = -105
	controls.offset_bottom = -18
	controls.add_theme_constant_override("separation", 14)
	layer.add_child(controls)
	for item in ["◀", "▼", "▲", "▶", "مهمة"]:
		var b := Button.new()
		b.text = item
		b.custom_minimum_size = Vector2(100, 78)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 25)
		controls.add_child(b)
		if item == "مهمة":
			b.pressed.connect(_start_mission)
		else:
			b.button_down.connect(func(): _set_control(item, true))
			b.button_up.connect(func(): _set_control(item, false))

func _set_control(key: String, pressed: bool) -> void:
	drive_buttons[key] = pressed

func _start_mission() -> void:
	mission_active = true
	mission_target = taxi.position + Vector3(0, 0, -80)
	_update_hud()

func _physics_process(delta: float) -> void:
	var throttle := float(drive_buttons.get("▲", false)) - float(drive_buttons.get("▼", false))
	var turn := float(drive_buttons.get("▶", false)) - float(drive_buttons.get("◀", false))
	speed = move_toward(speed, throttle * 17.0, delta * 9.0)
	taxi.rotation.y -= turn * delta * clamp(abs(speed) / 8.0, 0.2, 1.0)
	var forward := -taxi.global_transform.basis.z
	taxi.velocity = forward * speed
	taxi.move_and_slide()
	camera_rig.global_position = taxi.global_position
	camera_rig.rotation.y = taxi.rotation.y
	if mission_active and taxi.global_position.distance_to(mission_target) < 8.0:
		mission_active = false
		money += 50
		_update_hud()

func _update_hud() -> void:
	if is_instance_valid(hud_label):
		hud_label.text = "🇲🇦 TAXI MAROC 3D     |     الرباط     |     %d DH%s" % [money, "     |     توصيل الزبون" if mission_active else "     |     ابحث عن طلب"]
