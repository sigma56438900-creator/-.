extends Node3D

# Procedural room kit for BLACK INK.
# Every prop is native Godot mesh geometry; no external asset or paid API required.

func _mat(color: Color, roughness: float = 0.82, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, color: Color, roughness: float = 0.82) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = _mat(color, roughness)
	node.position = pos
	parent.add_child(node)
	return node


func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	node.mesh = mesh
	node.material_override = _mat(color, 0.48, 0.12)
	node.position = pos
	parent.add_child(node)
	return node


func build_room() -> void:
	name = "GeneratedArchiveClassroom"
	_build_shell()
	_build_windows()
	_build_board_and_door()
	_build_student_desks()
	_build_wall_details()


func _build_shell() -> void:
	var plaster := Color("#39312d")
	var trim := Color("#211b1a")
	_box(self, "RoomLeftWall", Vector3(0.18, 3.7, 11.0), Vector3(-4.0, 1.65, -3.2), plaster)
	_box(self, "RoomRightWall", Vector3(0.18, 3.7, 11.0), Vector3(4.0, 1.65, -3.2), plaster)
	_box(self, "RoomBackWall", Vector3(8.0, 3.7, 0.18), Vector3(0.0, 1.65, -8.65), plaster)
	_box(self, "Ceiling", Vector3(8.0, 0.16, 11.0), Vector3(0.0, 3.52, -3.2), trim)
	_box(self, "BackWallWainscot", Vector3(7.85, 0.62, 0.06), Vector3(0.0, 0.30, -8.53), Color("#30231f"))
	_box(self, "BackWallCornice", Vector3(7.9, 0.12, 0.12), Vector3(0.0, 3.30, -8.50), Color("#5b4032"))


func _build_windows() -> void:
	var glass := _mat(Color("#52616a", 0.62), 0.2, 0.18)
	for i in range(3):
		var z := -1.15 - float(i) * 2.45
		_box(self, "WindowFrameLeft", Vector3(0.08, 1.35, 1.55), Vector3(-3.88, 2.05, z), Color("#6a4b38"))
		_box(self, "WindowGlassLeft", Vector3(0.025, 1.18, 1.38), Vector3(-3.82, 2.05, z), Color("#52616a"))
		_box(self, "WindowMullionLeft", Vector3(0.04, 1.18, 0.045), Vector3(-3.79, 2.05, z), Color("#9b7958"))
		_box(self, "WindowSillLeft", Vector3(0.30, 0.10, 1.65), Vector3(-3.78, 1.35, z), Color("#604333"))
		_box(self, "WindowFrameRight", Vector3(0.08, 1.35, 1.55), Vector3(3.88, 2.05, z), Color("#6a4b38"))
		_box(self, "WindowGlassRight", Vector3(0.025, 1.18, 1.38), Vector3(3.82, 2.05, z), Color("#414d58"))
		_box(self, "WindowMullionRight", Vector3(0.04, 1.18, 0.045), Vector3(3.79, 2.05, z), Color("#9b7958"))
		_box(self, "WindowSillRight", Vector3(0.30, 0.10, 1.65), Vector3(3.78, 1.35, z), Color("#604333"))


func _build_board_and_door() -> void:
	_box(self, "ChalkboardFrame", Vector3(3.2, 1.45, 0.12), Vector3(-0.75, 2.05, -8.48), Color("#654735"))
	_box(self, "Chalkboard", Vector3(3.02, 1.28, 0.035), Vector3(-0.75, 2.05, -8.39), Color("#182b27"), 0.96)
	_box(self, "ChalkTray", Vector3(2.85, 0.055, 0.16), Vector3(-0.75, 1.31, -8.35), Color("#806044"))
	_box(self, "ArchiveDoor", Vector3(1.15, 2.45, 0.13), Vector3(2.55, 1.18, -8.48), Color("#39251e"), 0.62)
	_box(self, "DoorInset", Vector3(0.82, 1.75, 0.035), Vector3(2.55, 1.28, -8.39), Color("#51362a"))
	_cylinder(self, "DoorHandle", 0.045, 0.10, Vector3(2.95, 1.18, -8.30), Color("#b38a4e"))


func _spawn_glb(path: String, node_name: String, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> bool:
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
	add_child(instance)
	return true


func _build_student_desks() -> void:
	for row in range(3):
		for column in range(3):
			var x := -2.15 + float(column) * 2.15
			var z := -3.25 - float(row) * 1.55
			var desk_ok := _spawn_glb("res://generated/school_desk.glb", "BlenderSchoolDesk", Vector3(x, 0.0, z))
			if not desk_ok:
				var wood := Color("#493126")
				var dark_wood := Color("#30221d")
				var metal := Color("#34383a")
				_box(self, "StudentDeskTop", Vector3(1.18, 0.10, 0.72), Vector3(x, 0.92, z), wood, 0.56)
				_box(self, "StudentDeskFront", Vector3(1.02, 0.30, 0.055), Vector3(x, 0.70, z + 0.30), dark_wood)
				for leg_x in [-0.48, 0.48]:
					for leg_z in [-0.26, 0.26]:
						_box(self, "StudentDeskLeg", Vector3(0.055, 0.82, 0.055), Vector3(x + leg_x, 0.43, z + leg_z), metal, 0.48)

			var chair_ok := _spawn_glb("res://generated/school_chair.glb", "BlenderSchoolChair", Vector3(x, 0.0, z + 0.92))
			if not chair_ok:
				var wood_fallback := Color("#493126")
				var dark_fallback := Color("#30221d")
				var metal_fallback := Color("#34383a")
				_box(self, "StudentChairSeat", Vector3(0.72, 0.10, 0.62), Vector3(x, 0.48, z + 0.82), dark_fallback)
				_box(self, "StudentChairBack", Vector3(0.72, 0.62, 0.09), Vector3(x, 0.82, z + 1.10), wood_fallback)
				for leg_x in [-0.29, 0.29]:
					_box(self, "StudentChairLeg", Vector3(0.045, 0.46, 0.045), Vector3(x + leg_x, 0.23, z + 0.82), metal_fallback)

	_spawn_glb("res://generated/archive_cabinet.glb", "GeneratedArchiveCabinet", Vector3(-3.15, 0.0, -7.0), Vector3(0.9, 0.9, 0.9))


func _build_wall_details() -> void:
	_box(self, "NoticeBoardFrame", Vector3(1.35, 1.05, 0.09), Vector3(3.87, 2.25, -5.95), Color("#654735"))
	_box(self, "NoticeBoard", Vector3(1.22, 0.92, 0.035), Vector3(3.80, 2.25, -5.95), Color("#76533e"))
	_box(self, "NoticePaperA", Vector3(0.34, 0.48, 0.018), Vector3(3.77, 2.32, -5.65), Color("#d5c6a5"))
	_box(self, "NoticePaperB", Vector3(0.34, 0.48, 0.018), Vector3(3.77, 2.25, -6.12), Color("#c7b28d"))
	_cylinder(self, "WallClockBody", 0.34, 0.10, Vector3(0.15, 2.82, -8.34), Color("#2a2421"))
