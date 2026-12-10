extends Node
## Measures how often Circle splash hits more than one zombie.
## Open tools/measure_splash.tscn and press F6. It places only Circle towers along the
## path, plays every wave, and prints the results to the Output panel. Nothing is saved:
## the radius below only changes this run, not data/shapes.json.

const CIRCLE_COUNT := 8
const MAX_SECONDS := 600.0  # safety stop

## 0 = use the value in data/shapes.json. Set to e.g. 120 to preview a new radius.
@export var splash_radius_override: float = 0.0
## Plays faster so a run takes about a minute. Use the same speed for every comparison.
@export var game_speed: float = 4.0

var _level: Node
var _towers: Array = []
var _last_shot: Dictionary = {}  # tower -> _shot_time last frame
var _last_health: Dictionary = {}  # zombie instance id -> health last frame
var _killed_this_frame: int = 0
var _hits_per_shot: Array[int] = []
var _ambiguous_frames: int = 0
var _radius: float = 0.0
var _elapsed: float = 0.0
var _done: bool = false


func _ready() -> void:
	if splash_radius_override > 0.0:
		GameData.shapes["circle"]["splash_radius"] = splash_radius_override
	_radius = float(GameData.shapes["circle"]["splash_radius"])
	GameEvents.zombie_killed.connect(func(_z, _r): _killed_this_frame += 1)
	_level = load("res://scenes/level.tscn").instantiate()
	add_child(_level)
	_start.call_deferred()


func _start() -> void:
	var economy: Node = _level.get_node("Economy")
	economy.add_edges(100000)
	economy.core_health = 100000  # leaks must not end the run early
	_place_circles()
	Engine.time_scale = game_speed
	_level.start_first_wave()
	print("Measuring Circle splash at %.0f px... (about a minute)" % _radius)


func _process(delta: float) -> void:
	if _done or _towers.is_empty():
		return
	_elapsed += delta
	_count_frame()
	if _level.state != 0 or _elapsed > MAX_SECONDS:
		_done = true
		Engine.time_scale = 1.0
		_report()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


## Spreads Circles evenly over the cells that touch the path.
func _place_circles() -> void:
	var grid: Node = _level.get_node("Grid")
	var candidates: Array[Vector2i] = []
	for y in range(0, 30):
		for x in range(0, 50):
			var c := Vector2i(x, y)
			if grid.can_place(c) and grid.path_cells.has(c + Vector2i(0, 1)):
				candidates.append(c)
	var step: int = maxi(1, candidates.size() / CIRCLE_COUNT)
	for i in range(0, candidates.size(), step):
		if _towers.size() >= CIRCLE_COUNT:
			break
		var t: Node = _level.place_tower("circle", candidates[i])
		if t:
			_towers.append(t)
			_last_shot[t] = 0.0


## Compares this frame with the last one: which Circles fired, which zombies lost health.
func _count_frame() -> void:
	var fired := 0
	for t in _towers:
		if not is_instance_valid(t):
			continue
		if t._shot_time > _last_shot[t]:
			fired += 1
		_last_shot[t] = t._shot_time
	var damaged := _killed_this_frame
	var now: Dictionary = {}
	for z in get_tree().get_nodes_in_group("zombies"):
		var id: int = z.get_instance_id()
		now[id] = z.health
		if _last_health.has(id) and z.health < _last_health[id]:
			damaged += 1
	_last_health = now
	_killed_this_frame = 0
	if fired == 1:
		_hits_per_shot.append(damaged)
	elif fired > 1:
		_ambiguous_frames += 1  # two Circles fired at once; skip so counts stay exact


func _report() -> void:
	var shots := _hits_per_shot.size()
	var multi := 0
	var total_hits := 0
	for h in _hits_per_shot:
		total_hits += h
		if h >= 2:
			multi += 1
	print("--- Circle splash measurement ---")
	print("splash_radius: %.0f px, Circles placed: %d" % [_radius, _towers.size()])
	print(
		"shots counted: %d (skipped %d frames where 2+ Circles fired)" % [shots, _ambiguous_frames]
	)
	if shots > 0:
		print("shots hitting 2+ zombies: %d (%.0f%%)" % [multi, 100.0 * multi / shots])
		print("average zombies hit per shot: %.2f" % (float(total_hits) / shots))
	print("waves reached: %d" % (_level.get_node("Spawner").current_wave + 1))
	print("Done. You can close the game window.")
