class_name SlimePuddle
extends Node2D
## A blob of slime dropped by a Melting Circle. While it lasts, towers within
## `radius` fire slower (their fire rate is multiplied by `fire_rate_mult`).
## Puddles do not stack: a tower standing in three puddles is slowed as much as
## the strongest one, so a crowd of circles cannot freeze a tower completely.
## OWNER: Member 2.

const SLIME_COLOR := Color("#7dff4a")

var radius: float = 56.0
var lifetime: float = 4.0
var fire_rate_mult: float = 1.0

var _age: float = 0.0
var _blob := PackedVector2Array()


## Returns the fire rate multiplier for a tower at `pos`: 1.0 if no puddle reaches it,
## otherwise the strongest (lowest) multiplier among the puddles in range.
## Towers call this when they reload, so the slime code stays in one file.
static func fire_rate_multiplier_at(pos: Vector2, tree: SceneTree) -> float:
	var mult: float = 1.0
	for p in tree.get_nodes_in_group("slime"):
		var puddle := p as SlimePuddle
		if puddle and pos.distance_to(puddle.global_position) <= puddle.radius:
			mult = minf(mult, puddle.fire_rate_mult)
	return mult


func setup(stats: Dictionary) -> void:
	radius = float(stats["slime_radius"])
	lifetime = float(stats["slime_lifetime"])
	fire_rate_mult = float(stats["slime_fire_rate_mult"])


func _ready() -> void:
	add_to_group("slime")
	z_index = -1  # under towers, zombies, and grid lines
	# Irregular blob so the trail does not look like a row of circles.
	var n := 10
	for i in n:
		var a := TAU * float(i) / float(n)
		_blob.append(Vector2(cos(a), sin(a)) * randf_range(7.0, 12.0))
	rotation = randf() * TAU


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var fade: float = 1.0 - _age / lifetime
	draw_colored_polygon(_blob, Color(SLIME_COLOR, 0.45 * fade))
	# Faint ring shows the area that slows towers.
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(SLIME_COLOR, 0.06 * fade), 1.0, true)
