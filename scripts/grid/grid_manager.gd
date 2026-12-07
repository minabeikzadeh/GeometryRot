class_name GridManager
extends Node2D
## Tracks which cells are open, occupied, or are parth of the path. OWNER: Member 3.

@export var cell_size: int = 32
@export var columns: int = 40
@export var rows: int = 18
@export var path_cells: Array[Vector2i] = []  # filled by the level; towers cannot be placed here
@export var core_cells: Array[Vector2i] = []  # cells under the Core; also blocked

var occupied: Dictionary = {} 
var hover_cell: Vector2i = Vector2i(-1, -1)
var preview_range: float = 0.0:
	set = set_preview_range  # range circle shown on the hovered cell


func set_preview_range(value: float) -> void:
	if value != preview_range:
		preview_range = value
		queue_redraw()


func _process(_delta: float) -> void:
	var c := world_to_cell(get_global_mouse_position())
	if c != hover_cell:
		hover_cell = c
		queue_redraw()


func world_to_cell(pos: Vector2) -> Vector2i:
	var local := to_local(pos)
	return Vector2i(floori(local.x / cell_size), floori(local.y / cell_size))


func cell_to_world(cell: Vector2i) -> Vector2:
	return to_global(Vector2(cell) * cell_size + Vector2(cell_size, cell_size) / 2.0)


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < columns and cell.y < rows


func can_place(cell: Vector2i) -> bool:
	return (
		in_bounds(cell)
		and not occupied.has(cell)
		and not path_cells.has(cell)
		and not core_cells.has(cell)
	)


func occupy(cell: Vector2i, tower: Node2D) -> void:
	occupied[cell] = tower
	#balance change: A placement or merge can change the build preview when hovering with cursor
	if cell == hover_cell:
		queue_redraw()


func free_cell(cell: Vector2i) -> void:
	occupied.erase(cell)
	#balance change: clear a removed tower's range even if cursor still hovered over it
	if cell == hover_cell:
		queue_redraw()


## Used by MergeManager, it returns the towers in the 4 neighboring cells.
func get_adjacent_towers(cell: Vector2i) -> Array:
	var result: Array = []
	for offset in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = cell + offset
		if occupied.has(n):
			result.append(occupied[n])
	return result


func _draw() -> void:
	var line_color := Color(1, 1, 1, 0.07)
	for x in columns + 1:
		draw_line(Vector2(x * cell_size, 0), Vector2(x * cell_size, rows * cell_size), line_color)
	for y in rows + 1:
		draw_line(
			Vector2(0, y * cell_size), Vector2(columns * cell_size, y * cell_size), line_color
		)
	for c in path_cells:
		draw_rect(
			Rect2(Vector2(c) * cell_size, Vector2(cell_size, cell_size)),
			Color(0.4, 0.1, 0.15, 0.35)
		)

	# Hover highlight: green = can build here, red = blocked, faint white = tower (click to merge)
	if in_bounds(hover_cell):
		var rect := Rect2(Vector2(hover_cell) * cell_size, Vector2(cell_size, cell_size))
		# Balance change: Show a placed tower's attack range or an empty tile's build preview
		var can_build := can_place(hover_cell)
		var tower := occupied.get(hover_cell) as Tower
		var radius := preview_range if can_build else 0.0
		var col := Color(0.3, 1.0, 0.5, 0.22) if can_build else Color(1.0, 0.3, 0.3, 0.18)
		if is_instance_valid(tower):
			col = Color(1, 1, 1, 0.10)
			# Balance change: Support towers buff adjacent tiles and have no attack circle.
			if float(tower.stats.get("fire_rate", 0.0)) > 0.0:
				radius = float(tower.stats["range"])
		draw_rect(rect, col)
		if radius > 0.0:
			draw_arc(
				rect.get_center(), radius, 0.0, TAU, 64, Color(1, 1, 1, 0.28), 1.5, true
			)
