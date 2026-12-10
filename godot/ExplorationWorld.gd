extends Node3D

const ROOM_CENTERS := [-32.0, -19.2, -6.4, 6.4, 19.2, 32.0]
const ROOM_NAMES := ["КАБИНЕТ 01", "БИБЛИОТЕКА", "УЧИТЕЛЬСКАЯ", "КАБИНЕТ ДИРЕКТОРА", "ЛАБОРАТОРИЯ", "АРХИВ", "КАБИНЕТ 07", "МЕДКАБИНЕТ", "КОМПЬЮТЕРНЫЙ КЛАСС", "СТОЛОВАЯ", "ХУДОЖЕСТВЕННЫЙ КЛАСС", "СКЛАД"]
const ROOM_TYPES := ["class", "library", "staff", "director", "science", "archive", "class", "medical", "computer", "cafeteria", "art", "storage"]

var player: CharacterBody3D
var camera: Camera3D
var player_spawn := Vector3(0.0, 0.05, 0.0)
var npc_data: Array[Dictionary] = []
var pickup_data: Array[Dictionary] = []
var notebook_found := false
var pen_found := false
var alert_level := 0.0
var crouching := false
var status_label: Label
var objective_label: Label
var alert_bar: ProgressBar
var alert_caption: Label
var gravity := 18.0
var look_sensitivity := 0.0032
var joystick_vector := Vector2.ZERO
var joystick_touch_index := -1
var joystick_base: Panel
var joystick_knob: Panel


func _ready() -> void:
	randomize()
	_setup_input()
	_build_environment()
	_build_school()
	_build_player()
	_spawn_npcs()
	_spawn_pickups()
	_build_hud()


func _process(delta: float) -> void:
	_update_npcs(delta)
	_update_detection(delta)
	if alert_bar:
		alert_bar.value = alert_level


func _physics_process(delta: float) -> void:
	if not player:
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back") + joystick_vector
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	var forward := -camera.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var direction := right * input_vector.x + forward * -input_vector.y
	if direction.length() > 1.0:
		direction = direction.normalized()
	var speed := 2.0 if crouching else 4.2
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= gravity * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()


func _input(event: InputEvent) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and joystick_touch_index == -1 and touch.position.x < viewport_size.x * 0.42 and touch.position.y > viewport_size.y * 0.48:
			joystick_touch_index = touch.index
			_update_joystick(touch.position)
		elif not touch.pressed and touch.index == joystick_touch_index:
			joystick_touch_index = -1
			joystick_vector = Vector2.ZERO
			_update_joystick_visual()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == joystick_touch_index:
			_update_joystick(drag.position)
		elif drag.position.x > viewport_size.x * 0.38 and drag.position.y < viewport_size.y * 0.78:
			_rotate_camera(drag.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_rotate_camera((event as InputEventMouseMotion).relative)


func _update_joystick(screen_position: Vector2) -> void:
	if not joystick_base:
		return
	var center := joystick_base.position + joystick_base.size * 0.5
	var offset := screen_position - center
	var radius := 52.0
	if offset.length() > radius:
		offset = offset.normalized() * radius
	joystick_vector = offset / radius
	_update_joystick_visual(offset)


func _update_joystick_visual(offset := Vector2.ZERO) -> void:
	if joystick_knob:
		joystick_knob.position = Vector2(43.0, 43.0) + offset - Vector2(29.0, 29.0)


func _rotate_camera(relative: Vector2) -> void:
	if not camera:
		return
	player.rotate_y(-relative.x * look_sensitivity)
	camera.rotation.x = clampf(camera.rotation.x - relative.y * look_sensitivity, deg_to_rad(-78.0), deg_to_rad(78.0))


func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("interact", KEY_E)
	_add_key_action("crouch", KEY_C)


func _add_key_action(action_name: String, keycode: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = keycode
	InputMap.action_add_event(action_name, key_event)


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#100f12")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a49aa0")
	environment.ambient_light_energy = 0.78
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("#252027")
	environment.fog_density = 0.0038
	environment.fog_sky_affect = 0.0
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.04
	environment.adjustment_saturation = 0.94
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -22.0, 0.0)
	sun.light_color = Color("#c7b5a0")
	sun.light_energy = 0.52
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42.0
	add_child(sun)


func _build_school() -> void:
	var plaster := Color("#39343a")
	var dark_trim := Color("#211d22")
	var floor_color := Color("#342d2b")
	_solid_box("MainCorridorFloor", Vector3(84.0, 0.2, 5.6), Vector3(0.0, -0.1, 0.0), floor_color)
	_solid_box("MainCorridorCeiling", Vector3(84.0, 0.18, 5.6), Vector3(0.0, 3.85, 0.0), dark_trim)
	_solid_box("CorridorEndWest", Vector3(0.2, 3.8, 5.6), Vector3(-42.0, 1.8, 0.0), plaster)
	_solid_box("CorridorEndEast", Vector3(0.2, 3.8, 5.6), Vector3(42.0, 1.8, 0.0), plaster)

	for side in [-1, 1]:
		for i in range(ROOM_CENTERS.size()):
			var center_x: float = ROOM_CENTERS[i]
			var room_z := float(side) * 7.7
			var room_name: String = ROOM_NAMES[i + (6 if side == 1 else 0)]
			var room_type: String = ROOM_TYPES[i + (6 if side == 1 else 0)]
			_build_room(center_x, side, room_z, room_name, room_type, plaster, dark_trim, floor_color)
			if i == 0:
				_solid_box("CorridorWallStart", Vector3(5.0, 3.8, 0.2), Vector3(-39.5, 1.8, float(side) * 2.72), plaster)
			if i == ROOM_CENTERS.size() - 1:
				_solid_box("CorridorWallEnd", Vector3(5.0, 3.8, 0.2), Vector3(39.5, 1.8, float(side) * 2.72), plaster)
			if i < ROOM_CENTERS.size() - 1:
				var gap_center := (center_x + float(ROOM_CENTERS[i + 1])) * 0.5
				_solid_box("CorridorWallBetweenRooms", Vector3(2.8, 3.8, 0.2), Vector3(gap_center, 1.8, float(side) * 2.72), plaster)

	# Corridor lamps and wall details.
	for lamp_index in range(9):
		var x := -36.0 + float(lamp_index) * 9.0
		_box("CeilingLampHousing", Vector3(1.35, 0.10, 0.52), Vector3(x, 3.72, 0.0), Color("#403b3a"))
		var diffuser := MeshInstance3D.new()
		var diffuser_mesh := BoxMesh.new()
		diffuser_mesh.size = Vector3(1.12, 0.025, 0.34)
		diffuser.mesh = diffuser_mesh
		var diffuser_material := StandardMaterial3D.new()
		diffuser_material.albedo_color = Color("#d8cbb1")
		diffuser_material.emission_enabled = true
		diffuser_material.emission = Color("#bca98b")
		diffuser_material.emission_energy_multiplier = 1.15
		diffuser.material_override = diffuser_material
		diffuser.position = Vector3(x, 3.655, 0.0)
		add_child(diffuser)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 3.30, 0.0)
		lamp.light_color = Color("#d8c6a5")
		lamp.light_energy = 1.4
		lamp.omni_range = 14.0
		lamp.shadow_enabled = false
		add_child(lamp)


func _build_room(center_x: float, side: int, center_z: float, room_name: String, room_type: String, plaster: Color, trim: Color, floor_color: Color) -> void:
	var sign_z := float(side) * 2.72
	_solid_box("RoomFloor_" + room_name, Vector3(10.0, 0.2, 10.0), Vector3(center_x, -0.1, center_z), floor_color)
	_solid_box("RoomCeiling_" + room_name, Vector3(10.0, 0.18, 10.0), Vector3(center_x, 3.85, center_z), trim)
	_solid_box("RoomOuterWall_" + room_name, Vector3(10.0, 3.8, 0.2), Vector3(center_x, 1.8, float(side) * 12.7), plaster)
	_solid_box("RoomPartitionA_" + room_name, Vector3(0.18, 3.8, 10.0), Vector3(center_x - 5.0, 1.8, center_z), plaster)
	_solid_box("RoomPartitionB_" + room_name, Vector3(0.18, 3.8, 10.0), Vector3(center_x + 5.0, 1.8, center_z), plaster)

	# Two wall sections leave a real doorway open to the corridor.
	_solid_box("DoorWallLeft_" + room_name, Vector3(3.8, 3.8, 0.2), Vector3(center_x - 3.1, 1.8, sign_z), plaster)
	_solid_box("DoorWallRight_" + room_name, Vector3(3.8, 3.8, 0.2), Vector3(center_x + 3.1, 1.8, sign_z), plaster)
	_solid_box("DoorHeader_" + room_name, Vector3(2.4, 0.55, 0.2), Vector3(center_x, 3.52, sign_z), trim)
	_box("DoorFrameLeft", Vector3(0.10, 2.9, 0.16), Vector3(center_x - 1.2, 1.45, sign_z), Color("#806044"))
	_box("DoorFrameRight", Vector3(0.10, 2.9, 0.16), Vector3(center_x + 1.2, 1.45, sign_z), Color("#806044"))

	# Open, detailed wooden door with inset panels and a brass handle.
	var door_pivot := Node3D.new()
	door_pivot.name = "RoomDoor_" + room_name
	door_pivot.position = Vector3(center_x - 1.1, 0.0, sign_z - float(side) * 0.08)
	door_pivot.rotation.y = -float(side) * deg_to_rad(68.0)
	add_child(door_pivot)
	_box_child(door_pivot, "DoorLeaf", Vector3(2.15, 2.72, 0.12), Vector3(1.075, 1.36, 0.0), Color("#3d2923"))
	_box_child(door_pivot, "DoorUpperPanel", Vector3(1.62, 0.82, 0.035), Vector3(1.075, 1.91, 0.078), Color("#51382c"))
	_box_child(door_pivot, "DoorLowerPanel", Vector3(1.62, 0.72, 0.035), Vector3(1.075, 0.78, 0.078), Color("#51382c"))
	_sphere_child(door_pivot, "DoorBrassHandle", Vector3(0.065, 0.065, 0.065), Vector3(1.86, 1.35, 0.12), Color("#c49a52"))

	# Worn wooden skirting makes the room geometry read less like plain blocks.
	_box("RoomOuterSkirting", Vector3(9.7, 0.18, 0.12), Vector3(center_x, 0.12, float(side) * 12.56), Color("#49342c"))
	_box("RoomLeftSkirting", Vector3(0.12, 0.18, 9.7), Vector3(center_x - 4.88, 0.12, center_z), Color("#49342c"))
	_box("RoomRightSkirting", Vector3(0.12, 0.18, 9.7), Vector3(center_x + 4.88, 0.12, center_z), Color("#49342c"))

	_box("RoomSign", Vector3(1.8, 0.42, 0.08), Vector3(center_x, 2.95, sign_z - float(side) * 0.18), Color("#654638"))
	var sign := Label3D.new()
	sign.text = room_name
	sign.font_size = 32
	sign.pixel_size = 0.006
	sign.position = Vector3(center_x, 2.98, sign_z - float(side) * 0.24)
	sign.rotation.y = PI if side == 1 else 0.0
	sign.modulate = Color("#ead9bd")
	add_child(sign)

	# Frosted windows on the outer wall.
	for window_index in range(3):
		var wx := center_x - 3.0 + float(window_index) * 3.0
		_box("WindowGlass", Vector3(1.7, 1.15, 0.035), Vector3(wx, 2.15, float(side) * 12.57), Color("#4b5964"))
		_box("WindowSill", Vector3(1.9, 0.10, 0.22), Vector3(wx, 1.48, float(side) * 12.45), Color("#70523f"))

	_build_room_furniture(center_x, side, center_z, room_type)

	# Visible ceiling diffuser plus a warmer, stronger practical light.
	_box("RoomCeilingLampHousing", Vector3(1.25, 0.10, 0.58), Vector3(center_x, 3.72, center_z), Color("#403b38"))
	var room_diffuser := MeshInstance3D.new()
	var room_diffuser_mesh := BoxMesh.new()
	room_diffuser_mesh.size = Vector3(1.04, 0.025, 0.38)
	room_diffuser.mesh = room_diffuser_mesh
	var room_diffuser_material := StandardMaterial3D.new()
	room_diffuser_material.albedo_color = Color("#e6d9c4")
	room_diffuser_material.emission_enabled = true
	room_diffuser_material.emission = Color("#d6bd94")
	room_diffuser_material.emission_energy_multiplier = 1.25
	room_diffuser.material_override = room_diffuser_material
	room_diffuser.position = Vector3(center_x, 3.655, center_z)
	add_child(room_diffuser)

	var room_light := OmniLight3D.new()
	room_light.position = Vector3(center_x, 3.2, center_z)
	room_light.light_color = Color("#c5a17b")
	room_light.light_energy = 1.25
	room_light.omni_range = 10.5
	room_light.shadow_enabled = false
	add_child(room_light)


func _build_room_furniture(center_x: float, side: int, center_z: float, room_type: String) -> void:
	var wood := Color("#4b342b")
	var metal := Color("#34383c")
	var tabletop := Vector3(2.0, 0.12, 1.0)
	_box("RoomTableTop", tabletop, Vector3(center_x, 0.82, center_z), wood)
	for x_offset in [-0.82, 0.82]:
		for z_offset in [-0.34, 0.34]:
			_box("RoomTableLeg", Vector3(0.10, 0.78, 0.10), Vector3(center_x + x_offset, 0.39, center_z + z_offset), metal)

	if room_type == "class" or room_type == "computer" or room_type == "science":
		for row in range(2):
			for column in range(2):
				var dx := -2.7 + float(column) * 5.4
				var dz := -2.2 + float(row) * 2.7
				var desk_pos := Vector3(center_x + dx, 0.0, center_z + dz)
				_build_student_desk(desk_pos)
				var chair_pos := desk_pos + Vector3(0.0, 0.0, 0.88)
				if not _spawn_generated_asset(self, "res://generated/school_chair.glb", "BlenderChair", chair_pos, Vector3(0.82, 0.82, 0.82)):
					_box("StudentChairSeat", Vector3(0.72, 0.10, 0.62), chair_pos + Vector3(0.0, 0.48, 0.0), Color("#30221d"))
					_box("StudentChairBack", Vector3(0.72, 0.62, 0.09), chair_pos + Vector3(0.0, 0.82, 0.28), wood)
	elif room_type == "library" or room_type == "archive" or room_type == "storage":
		for shelf_index in range(3):
			var shelf_x := center_x - 3.2 + float(shelf_index) * 3.2
			var cabinet_pos := Vector3(shelf_x, 0.0, center_z + float(side) * 3.4)
			if not _spawn_generated_asset(self, "res://generated/archive_cabinet.glb", "BlenderArchiveCabinet", cabinet_pos, Vector3(0.88, 0.88, 0.88)):
				_box("Bookcase", Vector3(0.28, 2.35, 1.0), cabinet_pos + Vector3(0.0, 1.2, 0.0), Color("#3d2923"))
				for level in range(4):
					_box("BookcaseShelf", Vector3(1.45, 0.07, 0.92), cabinet_pos + Vector3(0.0, 0.45 + float(level) * 0.52, 0.0), Color("#644532"))
	elif room_type == "cafeteria":
		for table_index in range(2):
			var table_x := center_x - 2.3 + float(table_index) * 4.6
			_box("CafeteriaTable", Vector3(1.9, 0.12, 1.1), Vector3(table_x, 0.78, center_z), Color("#6a5140"))
	else:
		if not _spawn_generated_asset(self, "res://generated/archive_cabinet.glb", "BlenderRoomCabinet", Vector3(center_x, 0.0, center_z + float(side) * 3.8), Vector3(0.9, 0.9, 0.9)):
			_box("WallCabinet", Vector3(2.0, 1.5, 0.5), Vector3(center_x, 1.35, center_z + float(side) * 3.8), Color("#46352e"))


func _build_student_desk(at: Vector3) -> void:
	# Build desks with native Godot materials instead of the GLB whose wood surfaces render white.
	var wood := Color("#3f2921")
	var worn_wood := Color("#56392b")
	var metal := Color("#292d31")
	_box("StudentDeskTop", Vector3(1.42, 0.12, 0.88), at + Vector3(0.0, 0.78, 0.0), wood)
	_box("StudentDeskFrontApron", Vector3(1.25, 0.30, 0.10), at + Vector3(0.0, 0.59, -0.37), worn_wood)
	_box("StudentDeskSideApron", Vector3(0.10, 0.30, 0.62), at + Vector3(-0.625, 0.59, 0.0), worn_wood)
	_box("StudentDeskSideApron", Vector3(0.10, 0.30, 0.62), at + Vector3(0.625, 0.59, 0.0), worn_wood)
	for x_offset in [-0.59, 0.59]:
		for z_offset in [-0.32, 0.32]:
			_box("StudentDeskLeg", Vector3(0.065, 0.74, 0.065), at + Vector3(x_offset, 0.37, z_offset), metal)
	_box("StudentDeskDrawer", Vector3(0.48, 0.16, 0.035), at + Vector3(0.0, 0.65, -0.425), wood)
	_box("StudentDeskDrawerPull", Vector3(0.12, 0.025, 0.025), at + Vector3(0.0, 0.65, -0.45), Color("#b18a50"))


func _spawn_generated_asset(parent: Node3D, path: String, node_name: String, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	var instance := packed.instantiate() as Node3D
	if instance == null:
		return false
	instance.name = node_name
	instance.position = at
	instance.scale = scale_value
	parent.add_child(instance)
	return true


func _solid_box(node_name: String, size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	var texture_path := ""
	if node_name.contains("Floor"):
		texture_path = "res://generated/worn_school_floor.png"
	elif node_name.contains("Wall") or node_name.contains("Partition") or node_name.contains("End") or node_name.contains("Ceiling"):
		texture_path = "res://generated/aged_plaster.png"
	mesh.material_override = _material(color, texture_path)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)


func _box(node_name: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.material_override = _material(color)
	mesh.position = pos
	add_child(mesh)
	return mesh


func _material(color: Color, texture_path: String = "") -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	if not texture_path.is_empty() and ResourceLoader.exists(texture_path):
		material.albedo_texture = load(texture_path) as Texture2D
		material.uv1_scale = Vector3(4.0, 4.0, 1.0)
	return material


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = player_spawn
	add_child(player)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)
	camera = Camera3D.new()
	camera.position = Vector3(0.0, 1.62, 0.0)
	camera.fov = 76.0
	player.add_child(camera)
	camera.current = true


func _make_person(parent: Node3D, uniform: Color, skin: Color) -> void:
	_box_child(parent, "Uniform", Vector3(0.48, 0.78, 0.28), Vector3(0.0, 1.02, 0.0), uniform)
	_sphere_child(parent, "Head", Vector3(0.34, 0.38, 0.34), Vector3(0.0, 1.62, 0.0), skin)
	_box_child(parent, "LeftArm", Vector3(0.15, 0.62, 0.17), Vector3(-0.31, 1.02, 0.0), uniform)
	_box_child(parent, "RightArm", Vector3(0.15, 0.62, 0.17), Vector3(0.31, 1.02, 0.0), uniform)
	_box_child(parent, "LeftLeg", Vector3(0.18, 0.62, 0.20), Vector3(-0.13, 0.38, 0.0), Color("#292b32"))
	_box_child(parent, "RightLeg", Vector3(0.18, 0.62, 0.20), Vector3(0.13, 0.38, 0.0), Color("#292b32"))


func _box_child(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _material(color)
	mesh.position = pos
	parent.add_child(mesh)


func _sphere_child(parent: Node3D, node_name: String, scale_value: Vector3, pos: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh.mesh = sphere
	mesh.scale = scale_value
	mesh.material_override = _material(color)
	mesh.position = pos
	parent.add_child(mesh)


func _spawn_npcs() -> void:
	var uniforms := [Color("#303c4a"), Color("#4b3737"), Color("#3d493e"), Color("#51453b")]
	for index in range(16):
		var room_index := index % 12
		var side := -1 if room_index < 6 else 1
		var local_index := room_index % 6
		var center_x: float = ROOM_CENTERS[local_index]
		var center_z := float(side) * 7.7
		var offset := 0.0 if index < 12 else (1.8 if index % 2 == 0 else -1.8)
		var points: Array[Vector3] = [
			Vector3(center_x - 3.2, 0.0, center_z - float(side) * 2.6 + offset),
			Vector3(center_x + 3.2, 0.0, center_z - float(side) * 2.6 + offset),
			Vector3(center_x + 3.2, 0.0, center_z + float(side) * 2.6 + offset),
			Vector3(center_x - 3.2, 0.0, center_z + float(side) * 2.6 + offset)
		]
		var npc := Node3D.new()
		npc.name = "SchoolNPC_%02d" % (index + 1)
		npc.position = points[(index + 1) % points.size()]
		add_child(npc)
		_make_person(npc, uniforms[index % uniforms.size()], Color("#c58e73"))
		npc_data.append({
			"node": npc,
			"points": points,
			"target": (index + 2) % points.size(),
			"speed": 0.65 + float(index % 4) * 0.12,
			"state": "patrol",
			"suspicion": 0.0,
			"last_known": npc.global_position,
			"search_timer": 0.0,
			"catch_timer": 0.0
		})


func _update_npcs(delta: float) -> void:
	for data in npc_data:
		var npc: Node3D = data["node"]
		var points: Array = data["points"]
		var state: String = str(data["state"])
		var destination := npc.global_position
		var move_speed := float(data["speed"])

		match state:
			"patrol":
				var target_index: int = int(data["target"])
				var patrol_target: Vector3 = points[target_index]
				destination = Vector3(patrol_target.x, npc.position.y, patrol_target.z)
				if npc.global_position.distance_to(destination) < 0.18:
					data["target"] = (target_index + 1) % points.size()
					continue
			"chase":
				destination = Vector3(player.global_position.x, npc.position.y, player.global_position.z)
				move_speed = 2.25
				data["last_known"] = player.global_position
				if npc.global_position.distance_to(player.global_position) < 1.35:
					data["catch_timer"] = float(data["catch_timer"]) + delta
				else:
					data["catch_timer"] = 0.0
				if float(data["catch_timer"]) >= 1.8:
					player.global_position = player_spawn
					player.velocity = Vector3.ZERO
					data["catch_timer"] = 0.0
					data["state"] = "search"
					data["search_timer"] = 4.0
					_set_status("Тебя поймали. Ты вернулся ко входу — попробуй двигаться тише.")
					continue
			"search":
				data["search_timer"] = float(data["search_timer"]) - delta
				destination = Vector3(data["last_known"].x, npc.position.y, data["last_known"].z)
				move_speed = 1.15
				data["suspicion"] = maxf(0.0, float(data["suspicion"]) - 14.0 * delta)
				if float(data["search_timer"]) <= 0.0 or npc.global_position.distance_to(destination) < 0.45:
					data["state"] = "patrol"
					data["catch_timer"] = 0.0
					continue

		if state == "suspicious":
			var last_known: Vector3 = data["last_known"]
			var look_target := Vector3(last_known.x, npc.position.y, last_known.z)
			if npc.global_position.distance_to(look_target) > 0.1:
				npc.look_at(look_target, Vector3.UP)
			continue

		var direction := destination - npc.global_position
		if direction.length() > 0.12:
			npc.position = npc.position.move_toward(destination, move_speed * delta)
			if state == "patrol" or state == "chase" or state == "search":
				npc.look_at(destination, Vector3.UP)


func _update_detection(delta: float) -> void:
	if not player or not camera:
		return

	var highest_alert := 0.0
	var any_chasing := false
	var any_searching := false

	for data in npc_data:
		var npc: Node3D = data["node"]
		var to_player := player.global_position + Vector3(0.0, 1.2, 0.0) - (npc.global_position + Vector3(0.0, 1.55, 0.0))
		var distance := to_player.length()
		var state: String = str(data["state"])
		var can_see_player := false
		var detection_range := 7.5 if not crouching else 5.0

		if distance <= detection_range and distance > 0.01:
			var forward := -npc.global_transform.basis.z
			if forward.dot(to_player.normalized()) > 0.12:
				var ray := PhysicsRayQueryParameters3D.create(npc.global_position + Vector3(0.0, 1.55, 0.0), camera.global_position)
				ray.collision_mask = 1
				var hit := get_world_3d().direct_space_state.intersect_ray(ray)
				can_see_player = hit.is_empty() or hit.get("collider") == player

		if can_see_player:
			data["last_known"] = player.global_position
			if state == "patrol" or state == "search":
				data["state"] = "suspicious"
				data["suspicion"] = maxf(float(data["suspicion"]), 12.0)
				state = "suspicious"
				_set_status("Кто-то тебя заметил. Отойди из поля зрения или спрячься.")
			if state == "suspicious":
				var gain := 9.0 if crouching else (13.0 if distance < 4.0 else 8.0)
				data["suspicion"] = minf(100.0, float(data["suspicion"]) + gain * delta)
				if float(data["suspicion"]) >= 100.0:
					data["state"] = "chase"
					data["catch_timer"] = 0.0
					state = "chase"
					_set_status("Тебя раскрыли! Уходи из поля зрения и не стой на месте.")
			elif state == "chase":
				data["suspicion"] = 100.0
		else:
			if state == "chase":
				data["state"] = "search"
				data["search_timer"] = 5.5
				data["catch_timer"] = 0.0
				state = "search"
				_set_status("Преследователь потерял тебя. Он проверяет последнее место, где видел тебя.")
			elif state == "suspicious":
				data["suspicion"] = maxf(0.0, float(data["suspicion"]) - 7.5 * delta)
				if float(data["suspicion"]) <= 0.0:
					data["state"] = "patrol"
					state = "patrol"

		if state == "chase":
			any_chasing = true
			highest_alert = 100.0
		elif state == "search":
			any_searching = true
			highest_alert = maxf(highest_alert, float(data["suspicion"]) * 0.7)
		else:
			highest_alert = maxf(highest_alert, float(data["suspicion"]))

	alert_level = highest_alert
	if alert_bar:
		alert_bar.value = alert_level
	if alert_caption:
		if any_chasing:
			alert_caption.text = "ПОГОНЯ"
		elif any_searching:
			alert_caption.text = "ПОИСК"
		elif alert_level > 1.0:
			alert_caption.text = "ПОДОЗРЕНИЕ"
		else:
			alert_caption.text = "СПОКОЙНО"


func _spawn_pickups() -> void:
	var candidates: Array[int] = []
	for index in range(12):
		candidates.append(index)
	candidates.shuffle()
	var notebook_room := candidates[0]
	var pen_room := candidates[1]
	_create_pickup("notebook", _room_pickup_position(notebook_room))
	_create_pickup("pen", _room_pickup_position(pen_room))


func _room_pickup_position(room_index: int) -> Vector3:
	var side := -1 if room_index < 6 else 1
	var local_index := room_index % 6
	return Vector3(ROOM_CENTERS[local_index], 1.02, float(side) * 7.7)


func _create_pickup(kind: String, at: Vector3) -> void:
	var area := Area3D.new()
	area.name = "NotebookPickup" if kind == "notebook" else "PenPickup"
	area.position = at
	area.collision_layer = 2
	area.collision_mask = 0
	var sphere := SphereShape3D.new()
	sphere.radius = 0.85
	var collision := CollisionShape3D.new()
	collision.shape = sphere
	area.add_child(collision)
	add_child(area)

	if kind == "notebook":
		if not _spawn_generated_asset(area, "res://generated/mystery_notebook.glb", "BlenderMysteryNotebook", Vector3.ZERO, Vector3(0.55, 0.55, 0.55)):
			_box_child(area, "LeatherNotebook", Vector3(0.72, 0.08, 0.55), Vector3(0.0, 0.0, 0.0), Color("#39201d"))
			_box_child(area, "NotebookPages", Vector3(0.66, 0.035, 0.49), Vector3(0.0, 0.052, 0.0), Color("#d6c6a5"))
			_box_child(area, "NotebookEmblem", Vector3(0.12, 0.015, 0.12), Vector3(0.0, 0.075, 0.0), Color("#b38a4e"))
	else:
		var pen_mesh := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.025
		cylinder.bottom_radius = 0.025
		cylinder.height = 0.72
		pen_mesh.mesh = cylinder
		pen_mesh.rotation_degrees.z = 90.0
		pen_mesh.material_override = _material(Color("#17191c"))
		area.add_child(pen_mesh)
		_box_child(area, "PenGoldBand", Vector3(0.08, 0.035, 0.035), Vector3(0.0, 0.0, 0.0), Color("#c5a05c"))

	pickup_data.append({"kind": kind, "node": area})


func _try_interact() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 2.8
	var forward := -camera.global_transform.basis.z
	for data in pickup_data:
		var area: Area3D = data["node"]
		if not is_instance_valid(area):
			continue
		var offset := area.global_position - camera.global_position
		var distance := offset.length()
		if distance < nearest_distance and forward.dot(offset.normalized()) > 0.35:
			nearest = data
			nearest_distance = distance
	if nearest.is_empty():
		_set_status("Осмотрись внимательнее. Предмет должен быть рядом.")
		return

	var kind: String = nearest["kind"]
	var area: Area3D = nearest["node"]
	if kind == "notebook":
		notebook_found = true
		_set_status("Найдена особая тетрадь. Осталось найти ручку.")
	else:
		pen_found = true
		_set_status("Найдена волшебная ручка. Осталось найти тетрадь.")
	area.queue_free()
	if objective_label:
		if notebook_found and pen_found:
			objective_label.text = "Оба предмета найдены. Следующий этап — открыть тетрадь."
		elif notebook_found:
			objective_label.text = "Тетрадь: найдена  •  Ручка: ещё не найдена"
		else:
			objective_label.text = "Тетрадь: ещё не найдена  •  Ручка: найдена"
	if notebook_found and pen_found:
		_set_status("Оба предмета найдены. Теперь можно открыть BLACK INK.")


func _toggle_crouch() -> void:
	crouching = not crouching
	camera.position.y = 1.05 if crouching else 1.62
	_set_status("Ты присел. Теперь тебя сложнее заметить." if crouching else "Ты снова стоишь.")


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(root)

	var title := Label.new()
	title.text = "BLACK INK  •  ШКОЛА"
	title.position = Vector2(22, 18)
	title.size = Vector2(430, 34)
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#e6d7c1"))
	root.add_child(title)

	objective_label = Label.new()
	objective_label.text = "Найди особую тетрадь и волшебную ручку."
	objective_label.position = Vector2(22, 54)
	objective_label.size = Vector2(560, 44)
	objective_label.add_theme_font_size_override("font_size", 13)
	objective_label.add_theme_color_override("font_color", Color("#c3ad91"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(objective_label)

	alert_caption = Label.new()
	alert_caption.text = "ВНИМАНИЕ"
	alert_caption.position = Vector2(22, 112)
	alert_caption.size = Vector2(110, 22)
	alert_caption.add_theme_font_size_override("font_size", 11)
	alert_caption.add_theme_color_override("font_color", Color("#d68b82"))
	root.add_child(alert_caption)

	alert_bar = ProgressBar.new()
	alert_bar.position = Vector2(22, 136)
	alert_bar.size = Vector2(190, 16)
	alert_bar.max_value = 100.0
	alert_bar.value = 0.0
	root.add_child(alert_bar)

	status_label = Label.new()
	status_label.text = "Новая игра: предметы каждый раз появляются в разных комнатах."
	status_label.position = Vector2(22, 166)
	status_label.size = Vector2(620, 52)
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color("#e0c49d"))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(status_label)

	_make_joystick(root)
	_make_action_button(root, "ВЗЯТЬ", Vector2(1090, 540), Vector2(164, 62), Callable(self, "_try_interact"))
	_make_action_button(root, "ПРИСЕСТЬ", Vector2(1090, 612), Vector2(164, 58), Callable(self, "_toggle_crouch"))
	_make_action_button(root, "МЕНЮ", Vector2(1130, 22), Vector2(124, 48), Callable(self, "_return_to_menu"))


func _make_joystick(parent: Control) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	joystick_base = Panel.new()
	joystick_base.name = "MovementJoystickBase"
	joystick_base.position = Vector2(42.0, viewport_size.y - 184.0)
	joystick_base.size = Vector2(144.0, 144.0)
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.035, 0.025, 0.03, 0.52)
	base_style.border_color = Color(0.68, 0.25, 0.29, 0.78)
	base_style.set_border_width_all(2)
	base_style.set_corner_radius_all(72)
	joystick_base.add_theme_stylebox_override("panel", base_style)
	parent.add_child(joystick_base)

	joystick_knob = Panel.new()
	joystick_knob.name = "MovementJoystickKnob"
	joystick_knob.position = Vector2(43.0, 43.0)
	joystick_knob.size = Vector2(58.0, 58.0)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.48, 0.12, 0.16, 0.88)
	knob_style.border_color = Color("#d58a83")
	knob_style.set_border_width_all(2)
	knob_style.set_corner_radius_all(29)
	joystick_knob.add_theme_stylebox_override("panel", knob_style)
	joystick_base.add_child(joystick_knob)



func _make_action_button(parent: Control, caption: String, at: Vector2, dimensions: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = dimensions
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#f0dfc7"))
	button.pressed.connect(action)
	parent.add_child(button)


func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message


func _return_to_menu() -> void:
	get_tree().change_scene_to_file("res://Main.tscn")
