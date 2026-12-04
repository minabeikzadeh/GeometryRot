class_name InfectionSystem
extends Node
## Zombies touching towers fill an infection timer. When full, the tower becomes a zombie.
## OWNER: Member 2.
## SKELETON ONLY: build this in weeks 7 (see docs/TASKS.md). Cut first if schedule slips.

@export var grid: GridManager
@export var touch_distance: float = 56.0


func _process(_delta: float) -> void:
	if grid == null or spawner == null:
		return

	var zombies := get_tree().get_nodes_in_group("zombies")
	for occupant in grid.occupied.values():
		if not is_instance_valid(occupant):
			continue
		var tower := occupant as Tower
		if tower == null or tower.is_queued_for_deletion() or tower.health <= 0.0:
			continue

		var infect_time := _contact_infect_time(tower.global_position, zombies)
		var progress := tower.infect_progress
		if infect_time > 0.0:
			progress = minf(1.0, progress + delta / (infect_time * _infection_resistance(tower)))
		else:
			#infection meter starts going down
			progress = maxf(0.0, progress - delta * decay_per_second)

		if progress != tower.infect_progress:
			tower.infect_progress = progress
			tower.queue_redraw()
	pass

#checks if 
func _contact_infect_time(tower_pos: Vector2, zombies: Array[Node]) -> float:
	var best_distance := INF
	var infect_time := 0.0
	for node in zombies:
		var zombie := node as Zombie
		if zombie == null or zombie.is_queued_for_deletion() or zombie.health <= 0.0:
			continue
		var distance := tower_pos.distance_to(zombie.global_position)
		if distance > touch_distance or distance >= best_distance:
			continue
		var duration := float(zombie.stats.get("infect_time", 0.0))
		if duration > 0.0:
			best_distance = distance
			infect_time = duration
	return infect_time
