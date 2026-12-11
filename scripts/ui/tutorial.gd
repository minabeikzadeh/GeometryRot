extends CanvasLayer

const ShapeIconScript := preload("res://scripts/ui/shape_icon.gd")
const PANEL_COLOR := Color("#0d1022")
const BORDER_COLOR := Color("#4fd1ff")
const TEXT_COLOR := Color("#cfd8ff")

var _index: int = 0
var _slides: Array = []
var _title: Label
var _body: Label
var _icons: HBoxContainer
var _page: Label
var _back: Button
var _next: Button


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_slides = _build_slides()
	_build_ui()
	get_tree().paused = true
	_show_slide()


func _exit_tree() -> void:
	get_tree().paused = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		_go_next()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_go_back()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()


func _build_slides() -> Array:
	var economy: Dictionary = GameData.balance["economy"]
	var merge_percent := roundi(float(economy["merge_fee_fraction"]) * 100.0)
	var sell_percent := roundi(float(economy["sell_refund_fraction"]) * 100.0)
	var wave_count := GameData.waves.size()
	var bonus_hint := ""
	if GameEvents.has_signal("wave_bonus"):
		bonus_hint = " You also earn a bonus when you clear a wave."
	return [
		{
			"title": "Welcome to Geometry Rot",
			"body":
			(
				"The zombies are infected shapes, and they are marching to the Core in the "
				+ "middle of the screen. The Core has 20 health and every zombie that reaches "
				+ ("it takes some. Survive all %d waves to win.\n\n" % wave_count)
				+ "Build shapes beside the track to stop them."
			),
			"icons": [_zombie_icon("jagged_triangle"), _zombie_icon("cracked_square")],
		},
		{
			"title": "Building",
			"body":
			(
				"Pick a shape in the bar at the bottom, then click an empty grid cell to place "
				+ "it. You cannot build on the track or the Core.\n\nShapes cost Edges. You earn "
				+ "Edges for every zombie you kill."
				+ bonus_hint
				+ " Right click cancels."
			),
			"icons": [],
		},
		{
			"title": "The four shapes",
			"body":
			(
				"Build up to four of each basic shape at a time. Merging frees slots. "
				+ ("Select a basic tower and click Sell for a %d%% refund." % sell_percent)
			),
			"icons":
			[
				_shape_icon("triangle", "Sniper\nfocused range, heavy hits"),
				_shape_icon("square", "Wall\nlots of health"),
				_shape_icon("circle", "Splash\nhits groups"),
				_shape_icon("pentagon", "Support\n+20% damage and fire rate"),
			],
		},
		{
			"title": "Merging",
			"body":
			(
				"Click a shape to see nearby merge options and their prices. Click a matching "
				+ ("neighbor to merge. The fee is %d%% of the two shapes' prices. " % merge_percent)
				+ "A Triangle and a Circle can also merge into a Spike Ball."
			),
			"icons":
			[
				_shape_icon("diamond", "Triangle + Triangle\npierces a whole line"),
				_shape_icon("rectangle", "Square + Square\nhuge wall"),
				_shape_icon("oval", "Circle + Circle\nbig splash that slows"),
				_shape_icon(
					"hexagon", "Pentagon + Pentagon\n+30% damage and fire rate\nHeals neighbors"
				),
				_shape_icon("spike_ball", "Triangle + Circle\nSpike Ball (unfinished)"),
			],
		},
		{
			"title": "The zombies",
			"body": "Every wave is a mix of these.",
			"icons":
			[
				_zombie_icon("cracked_square", "Cracked Square\nslow and tough"),
				_zombie_icon("melting_circle", "Melting Circle\nquick"),
				_zombie_icon("jagged_triangle", "Jagged Triangle\nfastest, ignores slow"),
				_zombie_icon("hexagon_host", "Hexagon Host\nsturdy, big reward"),
			],
		},
		{
			"title": "Ready?",
			"body":
			(
				"Press Start Wave when you are ready. Use the Speed button beside it to "
				+ ("fast forward.\n\nYou start with %d Edges. " % int(economy["starting_edges"]))
				+ "Place towers to cover bends while keeping them out of infection range."
			),
			"icons": [],
		},
	]


func _shape_icon(id: String, note: String) -> Dictionary:
	var s: Dictionary = GameData.shapes[id]
	return {"sides": int(s["sides"]), "color": Color(s["color"]), "name": s["name"], "note": note}


func _zombie_icon(id: String, note: String = "") -> Dictionary:
	var s: Dictionary = GameData.zombies[id]
	return {"sides": int(s["sides"]), "color": Color(s["color"]), "name": s["name"], "note": note}


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(920, 470)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.border_color = BORDER_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 34)
	_title.add_theme_color_override("font_color", BORDER_COLOR)
	box.add_child(_title)

	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(860, 0)
	_body.add_theme_font_size_override("font_size", 20)
	_body.add_theme_color_override("font_color", TEXT_COLOR)
	box.add_child(_body)

	_icons = HBoxContainer.new()
	_icons.alignment = BoxContainer.ALIGNMENT_CENTER
	_icons.add_theme_constant_override("separation", 28)
	_icons.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_icons)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	box.add_child(bar)

	var skip := Button.new()
	skip.text = "Skip"
	skip.pressed.connect(_close)
	bar.add_child(skip)

	_page = Label.new()
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page.add_theme_color_override("font_color", TEXT_COLOR)
	bar.add_child(_page)

	_back = Button.new()
	_back.text = "Back"
	_back.pressed.connect(_go_back)
	bar.add_child(_back)

	_next = Button.new()
	_next.pressed.connect(_go_next)
	bar.add_child(_next)


func _show_slide() -> void:
	var slide: Dictionary = _slides[_index]
	_title.text = slide["title"]
	_body.text = slide["body"]
	for child in _icons.get_children():
		child.queue_free()
	for entry in slide["icons"]:
		_icons.add_child(_make_entry(entry))
	_page.text = "%d / %d" % [_index + 1, _slides.size()]
	_back.disabled = _index == 0
	_next.text = "Play" if _index == _slides.size() - 1 else "Next"


func _make_entry(entry: Dictionary) -> Control:
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.custom_minimum_size = Vector2(150, 0)
	var icon := ShapeIconScript.new(entry["sides"], entry["color"])
	icon.size = icon.custom_minimum_size
	col.add_child(icon)
	var name_label := Label.new()
	name_label.text = entry["name"]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.add_theme_color_override("font_color", entry["color"])
	col.add_child(name_label)
	if entry["note"] != "":
		var note := Label.new()
		note.text = entry["note"]
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(150, 0)
		note.add_theme_font_size_override("font_size", 14)
		note.add_theme_color_override("font_color", TEXT_COLOR)
		col.add_child(note)
	return col


func _go_next() -> void:
	if _index >= _slides.size() - 1:
		_close()
		return
	_index += 1
	_show_slide()


func _go_back() -> void:
	if _index > 0:
		_index -= 1
		_show_slide()


func _close() -> void:
	get_tree().paused = false
	queue_free()
