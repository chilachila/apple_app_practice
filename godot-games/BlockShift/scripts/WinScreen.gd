extends Control
## Victory screen showing level completion stats.

@onready var level_label: Label = %LevelLabel
@onready var moves_label: Label = %MovesLabel
@onready var par_label: Label = %ParLabel
@onready var time_label: Label = %TimeLabel
@onready var next_button: Button = %NextButton
@onready var menu_button: Button = %MenuButton

func _ready() -> void:
	next_button.text = tr("BUTTON_NEXT_LEVEL")
	menu_button.text = tr("BUTTON_LEVEL_SELECT")
	next_button.pressed.connect(_on_next_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	# Accessibility
	next_button.tooltip_text = "Proceed to the next level"
	menu_button.tooltip_text = "Return to level selection"
	_display_stats()

func _display_stats() -> void:
	var level_id := GameManager.current_level_id
	var moves := GameManager.move_count
	var time := GameManager.elapsed_time
	var par := GameManager.get_par_moves()

	level_label.text = (tr("LABEL_LEVEL") % level_id) + " " + tr("LABEL_LEVEL_COMPLETE")
	moves_label.text = tr("LABEL_MOVES") % moves
	par_label.text = tr("LABEL_PAR") % par
	time_label.text = tr("LABEL_TIME") % _format_time(time)

	# Show performance evaluation
	if moves <= par:
		moves_label.text += " " + tr("LABEL_UNDER_PAR")

func _format_time(seconds: float) -> String:
	var mins := int(seconds) / 60
	var secs := int(seconds) % 60
	return "%d:%02d" % [mins, secs]

func _on_next_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	var next_level_id := GameManager.current_level_id + 1
	if GameManager.load_level(next_level_id):
		get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")
	else:
		# No more levels
		get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_menu_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")
