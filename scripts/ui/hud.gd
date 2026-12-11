extends CanvasLayer
## Edges, Core health, wave counter, shape picker, and short messages. OWNER: Member 3.

# Merge fix: Keep the tutorial setup and main's three-speed control.
const TutorialScript := preload("res://scripts/ui/tutorial.gd")
const SPEEDS: Array[float] = [1.0, 2.0, 3.0]

@export var game_manager: GameManager

var speed_button: Button
var _toast_tween: Tween
var _speed_index := 0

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
	# Merge fix: The wave bonus signal becomes available when PR #8 lands.
	if GameEvents.has_signal("wave_bonus"):
		GameEvents.connect(
			"wave_bonus", func(a): show_toast("Wave cleared! +%d Edges" % a, Color("#ffd24f"))
		)
	GameEvents.placement_failed.connect(func(msg): show_toast(msg, Color("#ff6b6b")))
	GameEvents.merge_failed.connect(func(msg): show_toast(msg, Color("#ff6b6b")))
	GameEvents.merge_completed.connect(
		func(t): show_toast("Merged into %s!" % t.stats["name"], Color("#7dff9a"))
	)
	GameEvents.tower_selected.connect(
		func(_t): show_toast("Now click an adjacent shape to merge", Color("#cfd8ff"))
	)

	add_child(TutorialScript.new())

	var group := ButtonGroup.new()
	for id in ["triangle", "square", "circle", "pentagon"]:
		var b := Button.new()
		b.text = "%s (%d)" % [GameData.shapes[id]["name"], GameData.shapes[id]["cost"]]
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = (id == game_manager.selected_shape_id)
		b.pressed.connect(func(): game_manager.selected_shape_id = id)
		shape_buttons.add_child(b)
	$Root/StartWaveButton.pressed.connect(
		func():
			game_manager.start_first_wave()
			$Root/StartWaveButton.hide()
	)
	_build_speed_button()


## Fast forward: cycles 1x -> 2x -> 3x -> 1x. Scales Engine.time_scale, so every timer,
## tween and movement speeds up together. Towers hit instantly, so nothing tunnels at 3x.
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
	speed_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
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
