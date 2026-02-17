extends Control
## Level selection screen with completion status.

@onready var grid_container: GridContainer = %GridContainer
@onready var back_button: Button = %BackButton


func _ready() -> void:
	back_button.text = tr("BUTTON_BACK")
	back_button.pressed.connect(_on_back_pressed)
	_populate_levels()


func _populate_levels() -> void:
	# Clear existing buttons
	for child in grid_container.get_children():
		child.queue_free()

	# Create buttons for 3 levels
	for level_id in range(1, 4):
		var button := Button.new()
		button.text = tr("LABEL_LEVEL") % level_id
		button.custom_minimum_size = Vector2(120, 120)
		button.pressed.connect(_on_level_pressed.bind(level_id))

		# Show completion checkmark
		if SaveManager.is_level_completed(level_id):
			button.text += "\n✓"
			var best := SaveManager.get_best_moves(level_id)
			button.text += "\n" + tr("LABEL_BEST") % best

		# Accessibility
		var completed_text := " - Completed" if SaveManager.is_level_completed(level_id) else ""
		button.tooltip_text = tr("LABEL_LEVEL") % level_id + completed_text

		grid_container.add_child(button)


func _on_level_pressed(level_id: int) -> void:
	AudioManager.play_sfx("button_tap")
	if GameManager.load_level(level_id):
		get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")
	else:
		push_error("Failed to load level %d" % level_id)


func _on_back_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().change_scene_to_file("res://scenes/TitleScreen.tscn")
