extends Node
## Manages level completion and best scores using ConfigFile.

const SAVE_PATH := "user://save_data.cfg"
const NO_BEST_MOVES := -1

var _config := ConfigFile.new()


func _ready() -> void:
	_load()


func _load() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_error("Failed to load save data: %d" % err)


func save_level_result(level_id: int, moves: int) -> Error:
	if level_id < 1:
		push_error("Invalid level_id: %d. Must be >= 1" % level_id)
		return ERR_INVALID_PARAMETER

	if moves <= 0:
		push_error("Invalid moves: %d. Must be > 0" % moves)
		return ERR_INVALID_PARAMETER

	var section := "level_%d" % level_id

	# Mark as completed
	_config.set_value(section, "completed", true)

	# Update best score if better
	var current_best: int = _config.get_value(section, "best_moves", NO_BEST_MOVES)
	if current_best == NO_BEST_MOVES or moves < current_best:
		_config.set_value(section, "best_moves", moves)

	var err := _config.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to save data: %d" % err)
	return err


func is_level_completed(level_id: int) -> bool:
	if level_id < 1:
		push_error("Invalid level_id: %d. Must be >= 1" % level_id)
		return false

	var section := "level_%d" % level_id
	return _config.get_value(section, "completed", false)


func get_best_moves(level_id: int) -> int:
	if level_id < 1:
		push_error("Invalid level_id: %d. Must be >= 1" % level_id)
		return NO_BEST_MOVES

	var section := "level_%d" % level_id
	return _config.get_value(section, "best_moves", NO_BEST_MOVES)


func reset_all_progress() -> Error:
	_config.clear()
	var err := _config.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to reset save data: %d" % err)
	return err
