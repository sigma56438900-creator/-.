extends Node3D

# BLACK INK — procedural first-person 3D desk scene.
# All geometry is real Godot 3D mesh geometry, not a 2D drawing.

var left_hand: Node3D
var right_hand: Node3D
var pen: Node3D
var elapsed := 0.0


func _ready() -> void:
	_build_environment()
	_build_generated_room()
	_build_desk()
	_build_notebook()
	_build_hands()
	_build_lighting()


func _process(delta: float) -> void:
	elapsed += delta
	if left_hand:
		left_hand.position.y = 0.815 + sin(elapsed * 1.35) * 0.006
	if right_hand:
		right_hand.position.y = 0.815 + sin(elapsed * 1.55 + 0.7) * 0.009
	if pen:
		pen.rotation.z = deg_to_rad(-24.0) + sin(elapsed * 1.55 + 0.7) * 0.018


func _material(color: Color, roughness := 0.82, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material


func _box(parent: Node3D, node_name: String, dimensions: Vector3, at: Vector3, color: Color, roughness := 0.82) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.material_override = _material(color, roughness)
	instance.position = at
	parent.add_child(instance)
	return instance


func _sphere(parent: Node3D, node_name: String, dimensions: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	instance.mesh = mesh
	instance.scale = dimensions
	instance.material_override = _material(color, 0.72)
	instance.position = at
	parent.add_child(instance)
	return instance


func _cylinder(parent: Node3D, node_name: String, top: float, bottom: float, height: float, at: Vector3, color: Color, metallic := 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 16
	instance.mesh = mesh
	instance.material_override = _material(color, 0.34 if metallic > 0.0 else 0.7, metallic)
	instance.position = at
	parent.add_child(instance)
	return instance


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#171311")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#b69a7d")
	environment.ambient_light_energy = 0.48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	var camera := Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3(0.0, 1.62, 2.65)
	camera.fov = 54.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 0.82, -0.42), Vector3.UP)

	# Archive wall and tall wooden bookcases.
	_box(self, "ArchiveBackWall", Vector3(8.0, 4.0, 0.18), Vector3(0.0, 1.8, -2.25), Color("#211a18"))
	for side in [-1.0, 1.0]:
		var x := side * 2.15
		_box(self, "BookcaseSide", Vector3(0.12, 2.35, 0.48), Vector3(x, 1.35, -1.98), Color("#38251e"))
		_box(self, "BookcaseTop", Vector3(1.2, 0.10, 0.5), Vector3(x, 2.52, -1.98), Color("#4b3024"))
		for shelf in range(4):
			var y := 0.58 + float(shelf) * 0.55
			_box(self, "ArchiveShelf", Vector3(1.18, 0.065, 0.48), Vector3(x, y, -1.98), Color("#60402d"))
			for book_index in range(5):
				var book_color := [Color("#56302b"), Color("#34413b"), Color("#786044"), Color("#292d36"), Color("#6a4936")][(book_index + shelf) % 5]
				var book := _box(self, "OldArchiveBook", Vector3(0.13, 0.32 + float((book_index + shelf) % 3) * 0.045, 0.29), Vector3(x - 0.43 + float(book_index) * 0.19, y + 0.19, -1.99), book_color)
				book.rotation.z = deg_to_rad(float((book_index % 3) - 1) * 2.0)


func _build_generated_room() -> void:
	var room_builder := Node3D.new()
	room_builder.set_script(load("res://RoomBuilder.gd"))
	add_child(room_builder)
	room_builder.build_room()


func _build_desk() -> void:
	_box(self, "Floor", Vector3(12.0, 0.12, 12.0), Vector3(0.0, -0.18, -1.0), Color("#211916"))
	_box(self, "HeavyOakDesk", Vector3(3.8, 0.18, 2.8), Vector3(0.0, 0.66, -0.28), Color("#493025"), 0.48)
	_box(self, "DeskFrontApron", Vector3(3.5, 0.34, 0.16), Vector3(0.0, 0.39, 0.98), Color("#302019"))
	for x in [-1.55, 1.55]:
		for z in [-1.25, 0.82]:
			_box(self, "DeskLeg", Vector3(0.16, 1.05, 0.16), Vector3(x, 0.05, z), Color("#33231d"))


func _build_notebook() -> void:
	# Leather cover, thick page block and the two open pages.
	_box(self, "LeatherCover", Vector3(1.42, 0.075, 1.12), Vector3(0.0, 0.795, -0.48), Color("#35201b"), 0.58)
	_box(self, "PageBlock", Vector3(1.32, 0.035, 1.035), Vector3(0.0, 0.842, -0.48), Color("#bca987"), 0.94)
	_box(self, "LeftPage", Vector3(0.645, 0.012, 1.005), Vector3(-0.326, 0.867, -0.48), Color("#e0d1b3"), 0.98)
	_box(self, "RightPage", Vector3(0.645, 0.012, 1.005), Vector3(0.326, 0.867, -0.48), Color("#e5d7bb"), 0.98)
	_box(self, "CentralBinding", Vector3(0.045, 0.025, 1.02), Vector3(0.0, 0.873, -0.48), Color("#79604a"))
	for row in range(13):
		var z := -0.91 + float(row) * 0.072
		_box(self, "LeftPageRule", Vector3(0.48, 0.0025, 0.003), Vector3(-0.34, 0.876, z), Color("#a18b70"))
		_box(self, "RightPageRule", Vector3(0.48, 0.0025, 0.003), Vector3(0.34, 0.876, z), Color("#a18b70"))
	# Small brass corners and an embossed title plate.
	for x in [-0.64, 0.64]:
		for z in [-0.98, 0.02]:
			_box(self, "BrassBookCorner", Vector3(0.045, 0.012, 0.045), Vector3(x, 0.881, z), Color("#a9874f"), 0.3)
	_box(self, "TitlePlate", Vector3(0.34, 0.012, 0.11), Vector3(0.0, 0.883, -0.93), Color("#9b7948"), 0.32)


func _build_hands() -> void:
	var skin := Color("#b9785e")
	var skin_light := Color("#d49a7c")
	var sleeve := Color("#292b31")

	left_hand = Node3D.new()
	left_hand.name = "LeftHand3D"
	left_hand.position = Vector3(-0.73, 0.815, 0.28)
	add_child(left_hand)
	_box(left_hand, "LeftSleeve", Vector3(0.38, 0.20, 0.42), Vector3(-0.02, -0.015, 0.28), sleeve)
	_sphere(left_hand, "LeftPalm", Vector3(0.34, 0.14, 0.28), Vector3(0.0, 0.045, 0.0), skin)
	for finger in range(4):
		var fx := -0.115 + float(finger) * 0.075
		_sphere(left_hand, "LeftFinger", Vector3(0.065, 0.075, 0.19), Vector3(fx, 0.055, -0.12), skin_light)
	_sphere(left_hand, "LeftThumb", Vector3(0.10, 0.075, 0.17), Vector3(0.19, 0.06, 0.015), skin)

	right_hand = Node3D.new()
	right_hand.name = "RightHand3D"
	right_hand.position = Vector3(0.72, 0.815, 0.30)
	add_child(right_hand)
	_box(right_hand, "RightSleeve", Vector3(0.40, 0.20, 0.44), Vector3(0.04, -0.015, 0.30), sleeve)
	_sphere(right_hand, "RightPalm", Vector3(0.34, 0.14, 0.29), Vector3(0.0, 0.045, 0.0), skin)
	for finger in range(4):
		var fx := -0.12 + float(finger) * 0.075
		_sphere(right_hand, "RightFinger", Vector3(0.065, 0.075, 0.18), Vector3(fx, 0.06, -0.12), skin_light)
	_sphere(right_hand, "RightThumb", Vector3(0.11, 0.08, 0.17), Vector3(-0.18, 0.06, -0.015), skin)

	pen = Node3D.new()
	pen.name = "FountainPen3D"
	pen.position = Vector3(-0.12, 0.13, -0.10)
	pen.rotation_degrees = Vector3(22.0, 0.0, -24.0)
	right_hand.add_child(pen)
	_cylinder(pen, "BlackPenBarrel", 0.018, 0.018, 0.58, Vector3(0.0, 0.0, 0.0), Color("#17191c"), 0.18)
	_cylinder(pen, "BrassPenBand", 0.022, 0.022, 0.045, Vector3(0.0, 0.0, -0.19), Color("#c09a5e"), 0.72)
	_cylinder(pen, "GoldNib", 0.0, 0.022, 0.09, Vector3(0.0, 0.0, -0.33), Color("#d7bd85"), 0.8)


func _build_lighting() -> void:
	var key_light := DirectionalLight3D.new()
	key_light.name = "WarmArchiveKeyLight"
	key_light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	key_light.light_color = Color("#ffd7a3")
	key_light.light_energy = 1.25
	key_light.shadow_enabled = true
	key_light.directional_shadow_max_distance = 12.0
	add_child(key_light)

	var fill := OmniLight3D.new()
	fill.name = "DeskLampGlow"
	fill.position = Vector3(-1.0, 2.25, 0.1)
	fill.light_color = Color("#d99b62")
	fill.light_energy = 1.0
	fill.omni_range = 4.5
	fill.shadow_enabled = false
	add_child(fill)
