class_name MergeManager
extends Node
## Finds valid merges and replaces two towers with the result. OWNER: Member 1.
## Recipes live in data/merges.json

@export var grid: GridManager
# Balance change: Use the level's Edges balance to charge merge fees
@export var economy: EconomyManager
@export var tower_scene: PackedScene


func _ready() -> void:
	GameEvents.merge_requested.connect(_on_merge_requested)


func can_merge(a: Tower, b: Tower) -> bool:
	if a == b:
		return false
	if not _are_adjacent(a, b):
		return false
	return GameData.find_merge_result(a.shape_id, b.shape_id) != ""


# Balance change: Charge 25% of both purchase prices combined
static func merge_fee(a: Tower, b: Tower) -> int:
	return ceili((int(a.stats["cost"]) + int(b.stats["cost"])) * 0.25)


func _are_adjacent(a: Tower, b: Tower) -> bool:
	var d := (a.cell - b.cell).abs()
	return d.x + d.y == 1


func _on_merge_requested(a: Node2D, b: Node2D) -> void:
	var ta := a as Tower
	var tb := b as Tower
	if ta == null or tb == null or not is_instance_valid(ta) or not is_instance_valid(tb):
		return
	if not _are_adjacent(ta, tb):
		GameEvents.merge_failed.emit("Shapes must be side by side to merge")
		return
	var result_id := GameData.find_merge_result(ta.shape_id, tb.shape_id)
	if result_id == "":
		GameEvents.merge_failed.emit("%s + %s has no recipe" % [ta.stats["name"], tb.stats["name"]])
		return
	var fee := merge_fee(ta, tb)
	if not economy.spend(fee):
		GameEvents.merge_failed.emit("Not enough Edges to merge (need %d)" % fee)
		return
	var target_cell := tb.cell  # result takes the cell of the second tower
	var combined_health_frac := (ta.health / ta.max_health + tb.health / tb.max_health) / 2.0

	grid.free_cell(ta.cell)
	grid.free_cell(tb.cell)
	ta.queue_free()
	tb.queue_free()

	var merged: Tower = tower_scene.instantiate()
	merged.setup(result_id)
	merged.cell = target_cell
	merged.health = merged.max_health * combined_health_frac
	grid.add_child(merged)
	merged.global_position = grid.cell_to_world(target_cell)
	merged.pop()
	grid.occupy(target_cell, merged)
	GameEvents.merge_completed.emit(merged)
	# TODO (Member 1): merge VFX hook, support-buff recalculation for neighbors.
