class_name InfectionSystem
extends Node

const DECAY_PER_SEC := 0.5
# Balance change: Each extra zombie on a tower adds 15% infection rate, capped at 45%
const EXTRA_EATER_RATE_BONUS := 0.15
const MAX_EATER_RATE_BONUS := 0.45
const INFECTED_TINT := Color("#7dff3a")
const ZOMBIE_FOR_SHAPE := {
	"triangle": "jagged_triangle",
	"diamond": "jagged_triangle",
	"square": "cracked_square",
	"rectangle": "cracked_square",
	"circle": "melting_circle",
	"oval": "melting_circle",
	"pentagon": "hexagon_host",
	"hexagon": "hexagon_host",
	"spike_ball": "cracked_square",
}

@export var grid: GridManager
@export var touch_distance: float = 56.0

var _spawner: WaveSpawner = null


func _ready() -> void:
	_spawner = get_parent().get_node_or_null("Spawner") as WaveSpawner


func _process(delta: float) -> void:
	if grid == null:
		return
	var zombies := get_tree().get_nodes_in_group("zombies")
	_assign_targets(zombies)
	for tower in grid.occupied.values().duplicate():
		if not is_instance_valid(tower):
			continue
		var rate := _infection_rate(tower, zombies)
		if rate > 0.0:
			tower.infect_progress = minf(1.0, tower.infect_progress + rate * delta)
		elif tower.infect_progress > 0.0:
			tower.infect_progress = maxf(0.0, tower.infect_progress - DECAY_PER_SEC * delta)
		tower.modulate = Color.WHITE.lerp(INFECTED_TINT, tower.infect_progress * 0.8)
		if tower.infect_progress >= 1.0:
			_infect(tower)


func _assign_targets(zombies: Array) -> void:
	for z in zombies:
		if z.health <= 0.0 or is_instance_valid(z.eat_target):
			continue
		var best: Tower = null
		var best_dist := touch_distance
		for tower in grid.occupied.values():
			if not is_instance_valid(tower):
				continue
			var d: float = tower.global_position.distance_to(z.path_follow.global_position)
			if d <= best_dist:
				best_dist = d
				best = tower
		z.eat_target = best

func _infection_rate(tower: Tower, zombies: Array) -> float:
	var best := 0.0
	var eater_count := 0
	for z in zombies:
		if z.health <= 0.0:
			continue
		if z.eat_target != tower or not z.is_eating():
			continue
		var rate := 1.0 / maxf(0.1, float(z.stats["infect_time"]))
		best = maxf(best, rate)
		eater_count += 1
	var crowd_bonus := minf(MAX_EATER_RATE_BONUS, maxi(0, eater_count - 1) * EXTRA_EATER_RATE_BONUS)
	# Balance change: Multiply time by the shape's resistance and adjacent support buff to get real tower infection rate
	# Shapes without a multiplier use zombie's base infection time
	var tower_time_multiplier := float(tower.stats.get("infection_time_multiplier", 1.0))
	return best * (1.0 + crowd_bonus) / (tower_time_multiplier * maxf(1.0, tower.buff_multiplier))


func _infect(tower: Tower) -> void:
	var cell := tower.cell
	var pos := tower.global_position
	grid.free_cell(cell)
	GameEvents.tower_removed.emit(tower, cell)
	GameEvents.tower_infected.emit(tower)
	for z in get_tree().get_nodes_in_group("zombies"):
		if z.eat_target == tower:
			z.eat_target = null
	tower.queue_free()
	if _spawner == null:
		return
	var zombie_id: String = ZOMBIE_FOR_SHAPE.get(tower.shape_id, "cracked_square")
	var path := _spawner.path
	var progress := path.curve.get_closest_offset(path.to_local(pos))
	_spawner.spawn_zombie(zombie_id, progress)
