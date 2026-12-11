extends CanvasLayer
## Edges, Core health, wave counter, shape picker, and short messages. OWNER: Member 3.

const TutorialScript := preload("res://scripts/ui/tutorial.gd")
const SPEEDS: Array[float] = [1.0, 2.0, 3.0, 5.0]

@export var game_manager: GameManager

var speed_button: Button
var _sell_button: Button
var _toast_tween: Tween
var _speed_index := 0
var _build_buttons: Dictionary = {}

@onready var edges_label: Label = $Root/TopBar/EdgesLabel
@onready var core_label: Label = $Root/TopBar/CoreLabel
@onready var wave_label: Label = $Root/TopBar/WaveLabel
@onready var shape_buttons: HBoxContainer = $Root/ShapeBar
@onready var toast: Label = $Root/Toast


func _ready() -> void:
	GameEvents.edges_changed.connect(func(v): edges_label.text = "Edges: %d" % v)
	GameEvents.core_health_changed.connect(func(v): core_label.text = "Core: %d" % v)
	GameEvents.wave_started.connect(
		func(i): wave_label.text = "Wave %d / %d" % [i + 1, GameData.waves.size()]
	)
	GameEvents.wave_bonus.connect(
		func(a): show_toast("Wave cleared! +%d Edges" % a, Color("#ffd24f"))
	)
	GameEvents.placement_failed.connect(func(msg): show_toast(msg, Color("#ff6b6b")))
	GameEvents.merge_failed.connect(func(msg): show_toast(msg, Color("#ff6b6b")))
	GameEvents.merge_completed.connect(
		func(t): show_toast("Merged into %s!" % t.stats["name"], Color("#7dff9a"))
	)
	GameEvents.tower_selected.connect(_show_merge_options)

	add_child(TutorialScript.new())

	var group := ButtonGroup.new()
	for id in ["triangle", "square", "circle", "pentagon"]:
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = (id == game_manager.selected_shape_id)
		b.pressed.connect(func(): game_manager.selected_shape_id = id)
		shape_buttons.add_child(b)
		_build_buttons[id] = b
	GameEvents.tower_placed.connect(func(_tower, _cell): _refresh_build_buttons())
	GameEvents.tower_removed.connect(func(_tower, _cell): _refresh_build_buttons())
	GameEvents.merge_completed.connect(func(_tower): _refresh_build_buttons())
	_refresh_build_buttons()
	$Root/StartWaveButton.pressed.connect(
		func():
			game_manager.start_first_wave()
			$Root/StartWaveButton.hide()
	)
	_build_speed_button()
	_sell_button = Button.new()
	_sell_button.name = "SellButton"
	_sell_button.focus_mode = Control.FOCUS_NONE
	_sell_button.hide()
	_sell_button.pressed.connect(game_manager.sell_selected_tower)
	$Root/TopBar.add_child(_sell_button)


func _process(_delta: float) -> void:
	var refund := game_manager.selected_tower_refund()
	_sell_button.visible = refund > 0
	if refund > 0:
		var label := "Sell for %d Edges" % refund
		if _sell_button.text != label:
			_sell_button.text = label


func _refresh_build_buttons() -> void:
	for id in _build_buttons:
		var button: Button = _build_buttons[id]
		var stats: Dictionary = GameData.shapes[id]
		button.text = "%s (%d)" % [stats["name"], stats["cost"]]
		var limit := int(stats.get("build_limit", 0))
		if limit > 0:
			button.text += "  %d/%d" % [game_manager.count_towers(id), limit]


func _show_merge_options(node: Node2D) -> void:
	var tower := node as Tower
	var options := PackedStringArray()
	for neighbor: Tower in game_manager.grid.get_adjacent_towers(tower.cell):
		var result_id := GameData.find_merge_result(tower.shape_id, neighbor.shape_id)
		if result_id.is_empty():
			continue
		var option := (
			"%s (%d Edges)"
			% [GameData.shapes[result_id]["name"], MergeManager.merge_fee(tower, neighbor)]
		)
		if not options.has(option):
			options.append(option)
	var message := "No adjacent shape can merge"
	if not options.is_empty():
		message = "Merge into %s" % " or ".join(options)
	show_toast(message, Color("#cfd8ff"))


## Fast forward cycles through SPEEDS. Timers, tweens, and movement speed up together.
func _build_speed_button() -> void:
	speed_button = Button.new()
	speed_button.name = "SpeedButton"
	speed_button.focus_mode = Control.FOCUS_NONE  # so Space/Enter don't re-trigger it
	speed_button.tooltip_text = "Game speed (F)"
	$Root.add_child(speed_button)
	speed_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	speed_button.offset_left = -290.0
	speed_button.offset_top = -56.0
	speed_button.offset_right = -196.0
	speed_button.offset_bottom = -16.0
	speed_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	speed_button.pressed.connect(cycle_speed)
	_apply_speed()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_F:
		cycle_speed()
		get_viewport().set_input_as_handled()


func cycle_speed() -> void:
	_speed_index = (_speed_index + 1) % SPEEDS.size()
	_apply_speed()


func _apply_speed() -> void:
	Engine.time_scale = SPEEDS[_speed_index]
	speed_button.text = "▶ %dx" % int(SPEEDS[_speed_index])


func _exit_tree() -> void:
	# time_scale is global; reset it so the menu and win/lose screens run at normal speed.
	Engine.time_scale = 1.0


func show_toast(text: String, color: Color = Color.WHITE) -> void:
	toast.text = text
	toast.add_theme_color_override("font_color", color)
	if _toast_tween:
		_toast_tween.kill()
	toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.5)
