extends Node
## Headless tests for the zombie specials (slime trail, Hexagon Host splitting).
## Run from the project folder:
##   godot --headless res://tests/test_zombie_specials.tscn
## Prints PASS/FAIL per check and exits with code 1 if anything failed.
## OWNER: Member 2.

var _failures: int = 0
var _path: Path2D
var _spawner: WaveSpawner
var _kills: int = 0
var _cleared: Array[int] = []


func _ready() -> void:
	GameEvents.zombie_killed.connect(func(_z, _r): _kills += 1)
	GameEvents.wave_cleared.connect(func(w): _cleared.append(w))
	await _run_all()
	print("\n%s" % ("ALL TESTS PASSED" if _failures == 0 else "%d CHECK(S) FAILED" % _failures))
	get_tree().quit(1 if _failures > 0 else 0)


func _run_all() -> void:
	await _test_slime_drops_and_expires()
	await _test_slime_multiplier_range_and_no_stacking()
	await _test_slimed_tower_fires_slower()
	await _test_hexagon_splits_where_it_died()
	await _test_wave_waits_for_split_children()
	await _test_double_hit_counts_one_kill()


# ---------- helpers ----------


func _check(ok: bool, what: String) -> void:
	print(("  PASS  " if ok else "  FAIL  ") + what)
	if not ok:
		_failures += 1


## Fresh straight 1000 px path and spawner for each test, so tests do not share state.
func _reset() -> void:
	for n in get_children():
		n.free()
	for s in get_tree().get_nodes_in_group("slime"):
		s.free()
	_kills = 0
	_cleared.clear()
	_path = Path2D.new()
	_path.curve = Curve2D.new()
	_path.curve.add_point(Vector2(0, 100))
	_path.curve.add_point(Vector2(1000, 100))
	add_child(_path)
	_spawner = WaveSpawner.new()
	_spawner.path = _path
	_spawner.zombie_scene = load("res://scenes/zombie.tscn")
	add_child(_spawner)  # spawner puts zombies on its parent, i.e. this node
	await get_tree().process_frame


func _make_puddle(pos: Vector2, radius: float, mult: float) -> SlimePuddle:
	var p := SlimePuddle.new()
	p.setup({"slime_radius": radius, "slime_lifetime": 100.0, "slime_fire_rate_mult": mult})
	add_child(p)
	p.global_position = pos
	return p


func _zombies() -> Array:
	return get_tree().get_nodes_in_group("zombies")


# ---------- slime ----------


func _test_slime_drops_and_expires() -> void:
	print("Slime: Melting Circle drops puddles that expire")
	await _reset()
	var stats: Dictionary = GameData.zombies["melting_circle"]
	var z := _spawner.spawn_zombie("melting_circle")
	await get_tree().create_timer(float(stats["slime_interval"]) * 3.5).timeout
	var count := get_tree().get_nodes_in_group("slime").size()
	_check(count >= 3, "drops about one puddle per slime_interval (got %d)" % count)
	var first: SlimePuddle = get_tree().get_nodes_in_group("slime")[0]
	_check(first.global_position.y == 100.0, "puddles land on the path")
	z.take_damage(9999.0)
	await get_tree().process_frame
	_check(get_tree().get_nodes_in_group("slime").size() >= 3, "puddles stay after the circle dies")
	await get_tree().create_timer(float(stats["slime_lifetime"]) + 0.2).timeout
	_check(get_tree().get_nodes_in_group("slime").is_empty(), "puddles vanish after lifetime")


func _test_slime_multiplier_range_and_no_stacking() -> void:
	print("Slime: fire rate multiplier")
	await _reset()
	var tree := get_tree()
	var spot := Vector2(500, 100)
	_check(SlimePuddle.fire_rate_multiplier_at(spot, tree) == 1.0, "no slime means 1.0")
	_make_puddle(spot, 56.0, 0.6)
	_check(
		is_equal_approx(SlimePuddle.fire_rate_multiplier_at(spot + Vector2(0, 48), tree), 0.6),
		"tower in the cell next to the path is slowed"
	)
	_check(
		SlimePuddle.fire_rate_multiplier_at(spot + Vector2(0, 80), tree) == 1.0,
		"tower two cells away is not slowed"
	)
	_make_puddle(spot + Vector2(10, 0), 56.0, 0.6)
	_make_puddle(spot - Vector2(10, 0), 56.0, 0.6)
	_check(
		is_equal_approx(SlimePuddle.fire_rate_multiplier_at(spot, tree), 0.6),
		"three overlapping puddles do not stack (still 0.6, not 0.216)"
	)
	_make_puddle(spot, 56.0, 0.3)
	_check(
		is_equal_approx(SlimePuddle.fire_rate_multiplier_at(spot, tree), 0.3),
		"the strongest puddle wins"
	)


func _test_slimed_tower_fires_slower() -> void:
	print("Slime: a tower in slime reloads slower")
	await _reset()
	var t: Tower = load("res://scenes/tower.tscn").instantiate()
	t.setup("triangle")
	add_child(t)
	t.global_position = Vector2(500, 148)
	var target := _spawner.spawn_zombie("cracked_square", 500.0)
	target.path_follow = null  # hold it still
	target.global_position = Vector2(500, 100)
	await get_tree().process_frame
	var clean_cd := t.fire_cooldown
	t.fire_cooldown = 0.0
	_make_puddle(Vector2(500, 100), 56.0, 0.6)
	await get_tree().process_frame
	var slimed_cd := t.fire_cooldown
	_check(
		absf(slimed_cd * 0.6 - clean_cd) < 0.03,
		"cooldown is 1/0.6 times longer (%.3f vs %.3f)" % [slimed_cd, clean_cd]
	)


# ---------- split ----------


func _test_hexagon_splits_where_it_died() -> void:
	print("Split: Hexagon Host splits on death")
	await _reset()
	var stats: Dictionary = GameData.zombies["hexagon_host"]
	var hex := _spawner.spawn_zombie("hexagon_host", 400.0)
	await get_tree().process_frame
	var died_at: float = hex.path_follow.progress
	hex.take_damage(9999.0)
	await get_tree().process_frame
	var kids := _zombies()
	_check(kids.size() == int(stats["split_count"]), "spawns split_count children")
	var all_right_type := true
	var near := true
	for k in kids:
		all_right_type = all_right_type and k.zombie_id == stats["split_into"]
		near = near and absf(k.path_follow.progress - died_at) <= float(stats["split_spread"])
	_check(all_right_type, "children are split_into (%s)" % stats["split_into"])
	_check(near, "children appear on the path where the host died, not at the entrance")
	if kids.size() == 2:
		_check(kids[0].path_follow.progress != kids[1].path_follow.progress, "children spread out")
	_check(_spawner.alive_in_wave == int(stats["split_count"]), "spawner counts the children")


func _test_wave_waits_for_split_children() -> void:
	print("Split: wave does not clear until the children die")
	await _reset()
	var hex := _spawner.spawn_zombie("hexagon_host", 300.0)
	await get_tree().process_frame
	hex.take_damage(9999.0)
	await get_tree().process_frame
	_check(_cleared.is_empty(), "killing the last host does not clear the wave")
	for k in _zombies():
		k.take_damage(9999.0)
	await get_tree().process_frame
	_check(_cleared.size() == 1, "wave clears once the children are dead")
	_check(_spawner.alive_in_wave == 0, "alive count ends at 0")


func _test_double_hit_counts_one_kill() -> void:
	print("Death guard: two hits in one frame")
	await _reset()
	var hex := _spawner.spawn_zombie("hexagon_host", 300.0)
	await get_tree().process_frame
	hex.take_damage(9999.0)
	hex.take_damage(9999.0)  # second tower firing the same frame
	await get_tree().process_frame
	_check(_kills == 1, "one kill reward, not two (got %d)" % _kills)
	_check(_zombies().size() == 2, "splits once, not twice (got %d)" % _zombies().size())
