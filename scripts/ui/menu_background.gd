extends Control

const COLORS := ["#4fd1ff", "#ffd24f", "#7dff7d", "#ff7de1", "#8fe6ff", "#ffb0ee", "#ff8a4f"]
const SIDES := [3, 4, 5, 6, 24, 4, 3, 24]
const SHAPE_COUNT := 26

var _shapes: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in SHAPE_COUNT:
		(
			_shapes
			. append(
				{
					"pos": Vector2(rng.randf_range(0.0, 1280.0), rng.randf_range(0.0, 720.0)),
					"vel": Vector2(rng.randf_range(-14.0, 14.0), rng.randf_range(-26.0, -6.0)),
					"rot": rng.randf_range(0.0, TAU),
					"spin": rng.randf_range(-0.4, 0.4),
					"size": rng.randf_range(20.0, 52.0),
					"sides": SIDES[rng.randi() % SIDES.size()],
					"color": Color(COLORS[rng.randi() % COLORS.size()]),
					"phase": rng.randf_range(0.0, TAU),
				}
			)
		)


func _process(delta: float) -> void:
	for s in _shapes:
		s["pos"] += s["vel"] * delta
		s["rot"] += s["spin"] * delta
		s["phase"] += delta * 2.0
		var r: float = s["size"] * 1.5
		if s["pos"].y < -r:
			s["pos"].y = size.y + r
		if s["pos"].x < -r:
			s["pos"].x = size.x + r
		if s["pos"].x > size.x + r:
			s["pos"].x = -r
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080a18"))
	for i in 12:
		var t := float(i) / 12.0
		draw_rect(
			Rect2(Vector2(0, size.y * t), Vector2(size.x, size.y / 12.0 + 1.0)),
			Color("#1a1040").lerp(Color("#080a18"), t) * Color(1, 1, 1, 0.55)
		)
	for s in _shapes:
		_draw_cute_shape(s)


func _draw_cute_shape(s: Dictionary) -> void:
	var radius: float = s["size"]
	var col: Color = s["color"]
	var count: int = s["sides"]
	draw_set_transform(s["pos"], 0.0, Vector2.ONE)
	var pts := PackedVector2Array()
	for i in count:
		var a: float = TAU * float(i) / float(count) - PI / 2.0 + float(s["rot"])
		pts.append(Vector2(cos(a), sin(a)) * radius)
	var fill := col.darkened(0.6)
	fill.a = 0.55
	draw_colored_polygon(pts, fill)
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, Color(col, 0.75), 2.5, true)

	var bob: float = sin(float(s["phase"])) * radius * 0.04
	var eye_off := radius * 0.28
	var eye_r := maxf(2.5, radius * 0.1)
	for sign_x in [-1.0, 1.0]:
		var eye := Vector2(sign_x * eye_off, -radius * 0.1 + bob)
		draw_circle(eye, eye_r, Color(1, 1, 1, 0.9))
		draw_circle(eye + Vector2(eye_r * 0.2, eye_r * 0.2), eye_r * 0.5, Color("#0a0a1a"))
	draw_arc(
		Vector2(0, radius * 0.12 + bob),
		radius * 0.22,
		0.15 * PI,
		0.85 * PI,
		12,
		Color(1, 1, 1, 0.85),
		2.0,
		true
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
