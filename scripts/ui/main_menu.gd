extends Control
## OWNER: Member 3.

const MenuBackgroundScript := preload("res://scripts/ui/menu_background.gd")
const TITLE_COLOR := Color("#4fd1ff")

var _title_time: float = 0.0

@onready var title: Label = $VBox/Title


func _ready() -> void:
	var background := MenuBackgroundScript.new()
	add_child(background)
	move_child(background, 0)

	title.add_theme_color_override("font_color", TITLE_COLOR)
	title.add_theme_color_override("font_outline_color", Color("#0a0a1a"))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_font_size_override("font_size", 56)
	title.pivot_offset = title.size / 2.0

	var subtitle := Label.new()
	subtitle.text = "shapes vs. the rot"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("#ff7de1"))
	$VBox.add_child(subtitle)
	$VBox.move_child(subtitle, 1)

	for button in [$VBox/PlayButton, $VBox/QuitButton]:
		button.custom_minimum_size = Vector2(0, 48)
		button.add_theme_font_size_override("font_size", 22)

	$VBox/PlayButton.pressed.connect(
		func(): get_tree().change_scene_to_file("res://scenes/level.tscn")
	)
	$VBox/QuitButton.pressed.connect(func(): get_tree().quit())


func _process(delta: float) -> void:
	_title_time += delta
	title.pivot_offset = title.size / 2.0
	title.rotation = sin(_title_time * 1.6) * 0.03
	var pulse := 1.0 + sin(_title_time * 2.4) * 0.025
	title.scale = Vector2(pulse, pulse)
