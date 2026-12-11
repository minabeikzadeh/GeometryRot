class_name GameManager
extends Node2D
## Level root script: owns the level state and ties systems together. OWNER: Member 3.
## Also owns tower placement and selection for now (PlacementController can be split out later).

enum State { PLAYING, WON, LOST }

@export var grid: GridManager
@export var economy: EconomyManager
@export var spawner: WaveSpawner
@export var tower_scene: PackedScene
@export var end_screen_delay: float = 1.2

var state: State = State.PLAYING
var selected_shape_id: String = "triangle"  # set by the HUD shape buttons
var selected_tower: Tower = null  # first tower clicked for a merge


func _ready() -> void:
	GameEvents.level_lost.connect(func(): _end(State.LOST))
	GameEvents.wave_cleared.connect(_on_wave_cleared)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _process(_delta: float) -> void:
	grid.preview_range = float(GameData.shapes[selected_shape_id]["range"])


func _unhandled_input(event: InputEvent) -> void:
	if state != State.PLAYING:
		return
	if event.is_action_pressed("place_tower"):
		_handle_click(get_global_mouse_position())
	elif event.is_action_pressed("cancel"):
		_clear_selection()


func _handle_click(world_pos: Vector2) -> void:
	var cell := grid.world_to_cell(world_pos)
	if not grid.in_bounds(cell):
		return
	if grid.occupied.has(cell):
		_handle_tower_click(grid.occupied[cell])
	elif grid.can_place(cell):
		_clear_selection()
		place_tower(selected_shape_id, cell)
	else:
		GameEvents.placement_failed.emit("Can't build on the path")


func count_towers(shape_id: String) -> int:
	var count := 0
	for tower: Tower in grid.occupied.values():
		if is_instance_valid(tower) and tower.shape_id == shape_id:
			count += 1
	return count


func place_tower(shape_id: String, cell: Vector2i) -> Tower:
	var stats: Dictionary = GameData.shapes[shape_id]
	var limit := int(stats.get("build_limit", 0))
	if limit > 0 and count_towers(shape_id) >= limit:
		GameEvents.placement_failed.emit("%s limit reached (%d)" % [stats["name"], limit])
		return null
	var cost := int(stats["cost"])
	if not economy.spend(cost):
		GameEvents.placement_failed.emit("Not enough Edges (need %d)" % cost)
		return null
	var t: Tower = tower_scene.instantiate()
	t.setup(shape_id)
	t.cell = cell
	grid.add_child(t)
	t.global_position = grid.cell_to_world(cell)
	t.pop()
	grid.occupy(cell, t)
	GameEvents.tower_placed.emit(t, cell)
	return t


func sell_selected_tower() -> void:
	var refund := selected_tower_refund()
	if refund <= 0:
		return
	var tower := selected_tower
	var cell := tower.cell
	_clear_selection()
	grid.free_cell(cell)
	tower.queue_free()
	economy.add_edges(refund)
	GameEvents.tower_removed.emit(tower, cell)


func selected_tower_refund() -> int:
	var tower := selected_tower
	if state != State.PLAYING or not is_instance_valid(tower) or tower.is_queued_for_deletion():
		return 0
	if grid.occupied.get(tower.cell) != tower:
		return 0
	var refund_fraction := float(GameData.balance["economy"]["sell_refund_fraction"])
	return floori(float(tower.stats["cost"]) * refund_fraction)


## Click one tower, then click an adjacent one to request a merge.
## Click the same tower again to cancel.
func _handle_tower_click(t: Tower) -> void:
	if not is_instance_valid(selected_tower):
		selected_tower = t
		t.set_selected(true)
		GameEvents.tower_selected.emit(t)
	elif selected_tower == t:
		_clear_selection()
	else:
		var first := selected_tower
		_clear_selection()
		GameEvents.merge_requested.emit(first, t)


func _clear_selection() -> void:
	if is_instance_valid(selected_tower):
		selected_tower.set_selected(false)
	selected_tower = null


func start_first_wave() -> void:
	spawner.start_next_wave()


func _on_wave_cleared(wave_index: int) -> void:
	if state != State.PLAYING:
		return
	if wave_index >= GameData.waves.size() - 1:
		_end(State.WON)
	else:
		await get_tree().create_timer(spawner.time_between_waves).timeout
		if state == State.PLAYING:
			spawner.start_next_wave()


func _end(new_state: State) -> void:
	if state != State.PLAYING:
		return
	state = new_state
	_clear_selection()
	if new_state == State.WON:
		GameData.last_result = "won"
		GameEvents.level_won.emit()
	else:
		GameData.last_result = "lost"
	await get_tree().create_timer(end_screen_delay).timeout
	get_tree().change_scene_to_file("res://scenes/win_lose.tscn")
