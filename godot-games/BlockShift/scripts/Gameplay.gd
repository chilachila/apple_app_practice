extends Control
## Main gameplay screen with grid, HUD, and touch input handling.

@onready var grid_container: Node2D = %GridContainer
@onready var move_label: Label = %MoveLabel
@onready var timer_label: Label = %TimerLabel
@onready var level_label: Label = %LevelLabel
@onready var par_label: Label = %ParLabel
@onready var pause_button: Button = %PauseButton
@onready var pause_menu: Control = %PauseMenu

var _grid: GameGrid
var _touch_input: TouchInput
var _time_limit: float = -1.0


func _ready() -> void:
	_setup_grid()
	_setup_hud()
	_setup_input()
	_setup_pause_menu()
	GameManager.move_made.connect(_on_move_made)


func _setup_grid() -> void:
	_grid = GameGrid.new()
	grid_container.add_child(_grid)

	# Center the grid
	var viewport_size := get_viewport_rect().size
	_grid.setup(GameManager.current_level_data)
	var grid_pixel_size := _grid.get_grid_pixel_size()
	_grid.position = Vector2(
		(viewport_size.x - grid_pixel_size.x) / 2.0,
		(viewport_size.y - grid_pixel_size.y) / 2.0 + 40.0  # Offset for HUD
	)

	_grid.puzzle_solved.connect(_on_puzzle_solved)


func _setup_hud() -> void:
	level_label.text = tr("LABEL_LEVEL") % GameManager.current_level_id
	move_label.text = tr("LABEL_MOVES") % 0
	par_label.text = tr("LABEL_PAR") % GameManager.get_par_moves()
	_time_limit = GameManager.get_time_limit()
	if _time_limit < 0:
		timer_label.visible = false
	else:
		timer_label.visible = true
		timer_label.text = _format_time(_time_limit)


func _setup_input() -> void:
	_touch_input = TouchInput.new()
	_touch_input.setup(_grid)
	add_child(_touch_input)
	_touch_input.swipe_detected.connect(_on_swipe)


func _setup_pause_menu() -> void:
	pause_button.pressed.connect(_on_pause_pressed)
	pause_menu.visible = false
	var resume_btn: Button = pause_menu.get_node("VBox/ResumeButton")
	var restart_btn: Button = pause_menu.get_node("VBox/RestartButton")
	var quit_btn: Button = pause_menu.get_node("VBox/QuitButton")
	resume_btn.text = tr("BUTTON_RESUME")
	restart_btn.text = tr("BUTTON_RESTART")
	quit_btn.text = tr("BUTTON_QUIT")
	resume_btn.pressed.connect(_on_resume_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)


func _process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	GameManager.elapsed_time += delta
	if _time_limit > 0:
		var remaining := _time_limit - GameManager.elapsed_time
		timer_label.text = _format_time(max(remaining, 0))
		if remaining <= 0:
			# Time's up — could trigger lose state, for now just stop
			GameManager.set_state(GameManager.GameState.PAUSED)


func _on_swipe(block_id: String, direction: Vector2i) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	if not await _grid.try_move_block(block_id, direction):
		AudioManager.play_sfx("block_invalid")


func _on_move_made(count: int) -> void:
	move_label.text = tr("LABEL_MOVES") % count


func _on_puzzle_solved() -> void:
	AudioManager.play_sfx("level_complete")
	GameManager.complete_level()
	# Short delay then transition to win screen
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/WinScreen.tscn")


func _on_pause_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	GameManager.set_state(GameManager.GameState.PAUSED)
	pause_menu.visible = true
	get_tree().paused = true


func _on_resume_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	pause_menu.visible = false
	get_tree().paused = false
	GameManager.set_state(GameManager.GameState.PLAYING)


func _on_restart_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().paused = false
	GameManager.load_level(GameManager.current_level_id)
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("button_tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")


func _format_time(seconds: float) -> String:
	var mins := int(seconds) / 60
	var secs := int(seconds) % 60
	return "%d:%02d" % [mins, secs]
