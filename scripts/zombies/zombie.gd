class_name Zombie
extends Shape
## Infected shape. Follows a Path2D toward the Core.
## Looks like a decayed version of its shape: dented edges, spikes or drips,
## cracks, wobble, and glitch flicker.
## OWNER: Member 2.

const CRACK_GLOW := Color("#a6ff3a")
const GLITCH_COLOR := Color("#ff3bd4")
const EAT_GAP := 4.0
const MAX_SIDE_SHIFT := 26.0
const SLOW_TINT := Color("#7fb8ff")

var zombie_id: String = ""
var stats: Dictionary = {}
var path_follow: PathFollow2D = null  # set by WaveSpawner when spawned
var eat_target: Node2D = null
var speed_multiplier: float = 1.0  # slowed by Oval, slime, etc.

# Visual deformation (random per zombie, so no two look the same)
var _vert_scale := PackedFloat32Array()
var _vert_angle := PackedFloat32Array()
var _crack_idx: Array[int] = []
var _time: float = 0.0
var _glitch: float = 0.0
var _slow_time: float = 0.0
var _slime_timer: float = 0.0
var _gone: bool = false  # killed or reached the Core; waiting for queue_free


func _ready() -> void:
	is_zombie = true
	add_to_group("zombies")
	_time = randf() * 10.0


func setup(id: String) -> void:
	zombie_id = id
	stats = GameData.zombies[id]
	radius = 12.0
	sides = stats["sides"]
	shape_color = Color(stats["color"])
	max_health = stats["health"]
	health = max_health
	_build_deformation()
	queue_redraw()


## Builds a damaged outline: twice as many points as sides, so edges can dent inward.
func _build_deformation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_vert_scale.clear()
	_vert_angle.clear()
	_crack_idx.clear()
	var round_shape: bool = sides > 8
	var n: int = 16 if round_shape else sides * 2
	for i in n:
		var corner: bool = round_shape or i % 2 == 0
		var s: float
		match zombie_id:
			"jagged_triangle":
				# long spikes at the corners, deep notches between them
				s = rng.randf_range(1.15, 1.45) if corner else rng.randf_range(0.35, 0.6)
			"melting_circle":
				s = rng.randf_range(0.8, 1.05)
				var a := TAU * float(i) / float(n) - PI / 2.0
				if sin(a) > 0.3:
					s *= rng.randf_range(1.15, 1.55)  # drips hang off the bottom
			_:
				# cracked square, hexagon host: lumpy and dented
				s = rng.randf_range(0.85, 1.15) if corner else rng.randf_range(0.55, 0.95)
		_vert_scale.append(s)
		_vert_angle.append(rng.randf_range(-0.1, 0.1))
	for i in 3:
		_crack_idx.append(rng.randi_range(0, n - 1))


## Called by Oval splash. Jagged Triangles (ignore_slow) shrug it off.
func apply_slow(mult: float, duration: float) -> void:
	if stats["special"] == "ignore_slow":
		return
	speed_multiplier = minf(speed_multiplier, mult)
	_slow_time = maxf(_slow_time, duration)


## Ignore hits after death. queue_free only happens at the end of the frame, so without
## this a second tower (or a splash) hitting the same frame would count the kill twice.
func take_damage(amount: float) -> void:
	if _gone or health <= 0.0:
		return
	super.take_damage(amount)


func _process(delta: float) -> void:
	if _gone:
		return
	_time += delta
	_glitch = maxf(0.0, _glitch - delta)
	if randf() < delta * 0.4:
		_glitch = 0.12
	if _slow_time > 0.0:
		_slow_time -= delta
		if _slow_time <= 0.0:
			speed_multiplier = 1.0
	queue_redraw()

	if path_follow == null:
		return
	var step := float(stats["speed"]) * speed_multiplier * delta
	if is_instance_valid(eat_target):
		var side := (eat_target.global_position - path_follow.global_position).limit_length(
			MAX_SIDE_SHIFT
		)
		global_position = global_position.move_toward(path_follow.global_position + side, step)
		return
	if global_position.distance_to(path_follow.global_position) > 1.0:
		global_position = global_position.move_toward(path_follow.global_position, step)
		return
	path_follow.progress += step
	global_position = path_follow.global_position
	if stats.get("special", "") == "slime_trail":
		_update_slime(delta)
	if path_follow.progress_ratio >= 1.0:
		_cleanup()
		GameEvents.zombie_reached_core.emit(self)


func eat_reach() -> float:
	if not is_instance_valid(eat_target):
		return 0.0
	return radius + float(eat_target.radius) + EAT_GAP


func is_eating() -> bool:
	if not is_instance_valid(eat_target):
		return false
	return global_position.distance_to(eat_target.global_position) <= eat_reach() + 1.0


## Drops a SlimePuddle every slime_interval seconds. The puddle goes on our parent
## (the level), not on us, so the trail stays behind after this zombie dies.
func _update_slime(delta: float) -> void:
	_slime_timer -= delta
	if _slime_timer > 0.0:
		return
	_slime_timer = float(stats["slime_interval"])
	var puddle := SlimePuddle.new()
	puddle.setup(stats)
	get_parent().add_child(puddle)
	puddle.global_position = global_position


func _draw() -> void:
	var n := _vert_scale.size()
	if n == 0:
		return
	var eating := is_eating()
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n) - PI / 2.0 + _vert_angle[i]
		var wobble := 1.0 + 0.04 * sin(_time * 6.0 + float(i) * 1.7)
		if eating:
			wobble = 1.0 + 0.12 * sin(_time * 16.0 + float(i) * 1.7)
		pts.append(Vector2(cos(a), sin(a)) * radius * _vert_scale[i] * wobble)

	var frac: float = clampf(health / max_health, 0.0, 1.0)
	var fill := shape_color.darkened(0.6)
	fill.a = lerpf(0.3, 0.85, frac)
	draw_colored_polygon(pts, fill)

	var outline := pts.duplicate()
	outline.append(pts[0])
	var edge := shape_color.lightened(0.25)
	if _slow_time > 0.0:
		edge = edge.lerp(SLOW_TINT, 0.6)
	draw_polyline(outline, edge, 2.5, true)

	# Cracks: dark line with a thin toxic-green glow beside it
	for idx in _crack_idx:
		var tip: Vector2 = pts[idx]
		draw_line(tip * 0.15, tip * 0.85, Color(0, 0, 0, 0.8), 2.0)
		draw_line(
			tip * 0.15 + Vector2(1, 1), tip * 0.85 + Vector2(1, 1), Color(CRACK_GLOW, 0.6), 1.0
		)

	# Occasional glitch flicker: offset magenta copy of the outline
	if _glitch > 0.0:
		var off := Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0))
		var ghost := PackedVector2Array()
		for p in outline:
			ghost.append(p + off)
		draw_polyline(ghost, Color(GLITCH_COLOR, 0.6), 1.5, true)


func _on_death() -> void:
	# Split first: see the comment on GameEvents.zombie_split for why the order matters.
	if stats.get("special", "") == "split_on_death":
		GameEvents.zombie_split.emit(self, stats["split_into"], int(stats["split_count"]))
	GameEvents.zombie_killed.emit(self, int(stats["reward"]))
	_cleanup()


## Grow from small to full size, so split children visibly burst out of their parent.
func pop_in() -> void:
	scale = Vector2(0.3, 0.3)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


func _cleanup() -> void:
	_gone = true
	remove_from_group("zombies")  # towers stop targeting us this frame
	if path_follow:
		path_follow.queue_free()
	queue_free()
