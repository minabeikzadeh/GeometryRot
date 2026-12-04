class_name Tower
extends Shape
## OWNER: Member 1 and Member 3.

const SHOT_DURATION := 0.12

var shape_id: String = ""
var stats: Dictionary = {}
var cell: Vector2i = Vector2i.ZERO
var fire_cooldown: float = 0.0
var buff_multiplier: float = 1.0  # set by Pentagon/Hexagon support (TODO Member 1)
var infect_progress: float = 0.0  # filled by InfectionSystem (Member 2)
var selected: bool = false

var _shot_pos: Vector2 = Vector2.ZERO
var _shot_time: float = 0.0


func setup(id: String) -> void:
	shape_id = id
	stats = GameData.shapes[id]
	radius = 13.0
	sides = stats["sides"]
	shape_color = Color(stats["color"])
	max_health = stats["health"]
	health = max_health
	queue_redraw()


func set_selected(value: bool) -> void:
	selected = value
	queue_redraw()


## Quick scale bounce, used when a tower is placed or created by a merge.
func pop() -> void:
	scale = Vector2(1.6, 1.6)
	(
		create_tween()
		. tween_property(self, "scale", Vector2.ONE, 0.25)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)


func _process(delta: float) -> void:
	if _shot_time > 0.0:
		_shot_time -= delta
		queue_redraw()
	if stats.get("fire_rate", 0.0) <= 0.0:
		return
	fire_cooldown -= delta
	if fire_cooldown > 0.0:
		return
	var target := _find_target()
	if target:
		_attack(target)
		fire_cooldown = 1.0 / (float(stats["fire_rate"]) * buff_multiplier)


func _find_target() -> Shape:
	var best: Shape = null
	var best_dist: float = float(stats["range"])
	for z in get_tree().get_nodes_in_group("zombies"):
		var d := global_position.distance_to(z.global_position)
		if d <= best_dist:
			best_dist = d
			best = z
	return best


## Zombies still alive this frame (a dying zombie is only freed at the end of the frame).
func _live_zombies() -> Array:
	return get_tree().get_nodes_in_group("zombies").filter(func(z): return z.health > 0.0)


## TODO (Member 1): handle special behaviors from stats["special"]:
## buff_adjacent, buff_and_repair, rolls_path.
func _attack(target: Shape) -> void:
	_shot_pos = target.global_position
	_shot_time = SHOT_DURATION
	queue_redraw()
	var damage := float(stats["damage"]) * buff_multiplier
	match stats["special"]:
		"splash", "splash_slow":
			_splash(target.global_position, damage)
		"pierce":
			_pierce(target.global_position, damage)
		_:
			target.take_damage(damage)


func _splash(center: Vector2, damage: float) -> void:
	var splash_radius := float(stats["splash_radius"])
	var slows: bool = stats["special"] == "splash_slow"
	for z in _live_zombies():
		if z.global_position.distance_to(center) <= splash_radius:
			z.take_damage(damage)
			if slows:
				z.apply_slow(float(stats["slow_mult"]), float(stats["slow_duration"]))


func _pierce(toward: Vector2, damage: float) -> void:
	var direction := global_position.direction_to(toward)
	var end := global_position + direction * float(stats["range"])
	_shot_pos = end  # beam is drawn across the whole line, not just to the target
	for z in _live_zombies():
		var zombie_pos: Vector2 = z.global_position
		var closest := Geometry2D.get_closest_point_to_segment(zombie_pos, global_position, end)
		if zombie_pos.distance_to(closest) <= z.radius + float(stats["pierce_width"]):
			z.take_damage(damage)


func _draw() -> void:
	super._draw()
	if selected:
		draw_arc(Vector2.ZERO, radius + 6.0, 0.0, TAU, 40, Color.WHITE, 2.0, true)
	if _shot_time > 0.0:
		var a: float = _shot_time / SHOT_DURATION
		var end: Vector2 = to_local(_shot_pos)
		draw_line(Vector2.ZERO, end, Color(shape_color, a), 3.0, true)
		draw_circle(end, 2.0 + 5.0 * a, Color(1, 1, 1, a))
		var splash_radius := float(stats.get("splash_radius", 0.0))
		if splash_radius > 0.0:
			draw_arc(end, splash_radius, 0.0, TAU, 32, Color(shape_color, 0.6 * a), 2.0, true)
