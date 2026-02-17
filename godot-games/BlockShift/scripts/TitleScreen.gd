extends Control
## Title screen with app name and play button.

@onready var play_button: Button = %PlayButton


func _ready() -> void:
	play_button.text = tr("BUTTON_PLAY")
	play_button.pressed.connect(_on_play_pressed)
	# Accessibility
	play_button.tooltip_text = "Start playing Block Shift"


func _on_play_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")
