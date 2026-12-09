extends Control

var hand_motion := 0.0
var page_glow := 0.0

func _ready() -> void:
	set_process(true)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	hand_motion += delta
	page_glow += delta * 0.7
	queue_redraw()

func _poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func _draw() -> void:
	var sx := size.x / 720.0
	var sy := size.y / 1280.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))

	# Dark wooden desk and subtle grain.
	draw_rect(Rect2(0, 0, 720, 1280), Color("#17100f"))
	for i in range(18):
		var y := float(i) * 78.0
		draw_line(Vector2(0, y), Vector2(720, y + 9.0), Color(0.31, 0.19, 0.15, 0.18), 2.0)
		draw_line(Vector2(0, y + 31.0), Vector2(720, y + 39.0), Color(0.02, 0.015, 0.015, 0.22), 1.0)
	# Warm pool of light behind the book.
	for i in range(9):
		var r := 470.0 - float(i) * 34.0
		draw_circle(Vector2(360, 710), r, Color(0.68, 0.39, 0.20, 0.012))

	# Book shadow, leather cover and page block.
	_poly([Vector2(63, 404), Vector2(655, 427), Vector2(675, 1054), Vector2(54, 1031)], Color("#080606"))
	_poly([Vector2(76, 385), Vector2(648, 405), Vector2(659, 1034), Vector2(61, 1012)], Color("#35201b"))
	_poly([Vector2(88, 400), Vector2(365, 416), Vector2(358, 1018), Vector2(73, 1002)], Color("#d5c4a4"))
	_poly([Vector2(365, 416), Vector2(637, 427), Vector2(648, 1030), Vector2(358, 1018)], Color("#cbbb9d"))
	# Page edges and central binding.
	_poly([Vector2(350, 416), Vector2(374, 417), Vector2(368, 1019), Vector2(350, 1018)], Color("#75604b"))
	draw_line(Vector2(357, 425), Vector2(359, 1008), Color("#4b382d"), 4.0)
	draw_line(Vector2(365, 426), Vector2(367, 1009), Color("#eee0c2"), 2.0)
	# Page texture and ruled lines.
	for i in range(19):
		var y := 488.0 + float(i) * 25.0
		draw_line(Vector2(115, y), Vector2(332, y + 7.0), Color(0.39, 0.28, 0.21, 0.23), 1.0)
		draw_line(Vector2(391, y + 8.0), Vector2(610, y + 15.0), Color(0.39, 0.28, 0.21, 0.20), 1.0)
	# Decorative page corners and ink marks.
	draw_line(Vector2(111, 451), Vector2(327, 462), Color("#a18b6e"), 2.0)
	draw_line(Vector2(394, 469), Vector2(614, 478), Color("#a18b6e"), 2.0)
	_poly([Vector2(122, 462), Vector2(130, 458), Vector2(137, 464), Vector2(130, 471)], Color("#5b3029"))
	draw_circle(Vector2(586, 965), 3.0, Color("#6a332d"))
	# A few handwritten-looking ink strokes.
	for j in range(4):
		var yy := 555.0 + float(j) * 53.0
		draw_polyline(PackedVector2Array([Vector2(145, yy), Vector2(159, yy - 5), Vector2(171, yy + 2), Vector2(184, yy - 7), Vector2(198, yy + 1), Vector2(215, yy - 3)]), Color(0.20, 0.12, 0.11, 0.58), 2.2, true)
		draw_polyline(PackedVector2Array([Vector2(417, yy + 8), Vector2(430, yy + 2), Vector2(442, yy + 11), Vector2(456, yy + 1), Vector2(472, yy + 8)]), Color(0.20, 0.12, 0.11, 0.52), 2.0, true)

	# Left hand resting on the lower corner of the notebook.
	var bob := sin(hand_motion * 1.7) * 3.0
	_poly([Vector2(0, 1085), Vector2(52, 1038), Vector2(101, 1018), Vector2(144, 1034), Vector2(172, 1080), Vector2(163, 1167), Vector2(113, 1225), Vector2(0, 1237)], Color("#5a3027"))
	_poly([Vector2(8, 1092), Vector2(58, 1054), Vector2(103, 1036), Vector2(140, 1050), Vector2(160, 1090), Vector2(146, 1157), Vector2(105, 1207), Vector2(15, 1218)], Color("#bd8064"))
	_poly([Vector2(65, 1060), Vector2(91, 1035), Vector2(120, 1039), Vector2(140, 1060), Vector2(129, 1090), Vector2(99, 1101), Vector2(72, 1088)], Color("#d69a7a"))
	draw_line(Vector2(74, 1072), Vector2(117, 1079), Color("#e6b397", 0.65), 3.0)

	# Right hand holding a fountain pen; subtle idle movement.
	var pen_shift := bob
	_poly([Vector2(720, 1024), Vector2(670, 1000), Vector2(622, 1015), Vector2(585, 1064), Vector2(570, 1120), Vector2(596, 1172), Vector2(664, 1214), Vector2(720, 1227)], Color("#512a24"))
	_poly([Vector2(720, 1040), Vector2(675, 1020), Vector2(633, 1035), Vector2(600, 1074), Vector2(589, 1122), Vector2(612, 1160), Vector2(675, 1198), Vector2(720, 1208)], Color("#c48769"))
	_poly([Vector2(617, 1050 + pen_shift), Vector2(591, 1016 + pen_shift), Vector2(574, 978 + pen_shift), Vector2(562, 936 + pen_shift), Vector2(574, 918 + pen_shift), Vector2(596, 949 + pen_shift), Vector2(624, 1000 + pen_shift), Vector2(648, 1034 + pen_shift)], Color("#d49a7b"))
	# Fountain pen barrel, nib and highlights.
	_poly([Vector2(579, 952 + pen_shift), Vector2(597, 943 + pen_shift), Vector2(455, 653 + pen_shift), Vector2(438, 662 + pen_shift)], Color("#171719"))
	_poly([Vector2(582, 950 + pen_shift), Vector2(589, 946 + pen_shift), Vector2(448, 657 + pen_shift), Vector2(441, 661 + pen_shift)], Color("#b38a50"))
	_poly([Vector2(438, 662 + pen_shift), Vector2(455, 653 + pen_shift), Vector2(425, 625 + pen_shift)], Color("#d6bd8b"))
	draw_line(Vector2(584, 950 + pen_shift), Vector2(447, 661 + pen_shift), Color("#e1c48b"), 2.0)
	draw_line(Vector2(617, 1052), Vector2(650, 1084), Color("#edb99b", 0.55), 3.0)

	# Soft vignette.
	for i in range(7):
		var alpha := 0.025 + float(i) * 0.012
		draw_rect(Rect2(0, 0, 720, 24 + i * 18), Color(0.02, 0.01, 0.01, alpha))
		draw_rect(Rect2(0, 1230 - i * 18, 720, 50 + i * 18), Color(0.02, 0.01, 0.01, alpha))
