extends Control

var sides: int = 3
var shape_color: Color = Color.WHITE
var icon_radius: float = 28.0


func _init(side_count: int = 3, color: Color = Color.WHITE) -> void:
	sides = side_count
	shape_color = color
	custom_minimum_size = Vector2(72, 72)


func _draw() -> void:
	var count := maxi(sides, 3)
	var pts := PackedVector2Array()
	for i in count:
		var a := TAU * float(i) / float(count) - PI / 2.0
		pts.append(size / 2.0 + Vector2(cos(a), sin(a)) * icon_radius)
	var fill := shape_color.darkened(0.55)
	fill.a = 0.85
	draw_colored_polygon(pts, fill)
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, shape_color, 3.0, true)
