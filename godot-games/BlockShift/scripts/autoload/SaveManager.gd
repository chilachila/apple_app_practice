extends Node
## Manages level completion and best scores using ConfigFile.

const SAVE_PATH := "user://save_data.cfg"
var _config := ConfigFile.new()


func _ready() -> void:
	_load()


func _load() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_error("Failed to load save data: %d" % err)


func save_level_result(level_id: int, moves: int) -> void:
	var section := "level_%d" % level_id

	# Mark as completed
	_config.set_value(section, "completed", true)

	# Update best score if better
	var current_best: int = _config.get_value(section, "best_moves", 9999)
	if moves < current_best:
		_config.set_value(section, "best_moves", moves)

	var err := _config.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to save data: %d" % err)


func is_level_completed(level_id: int) -> bool:
	var section := "level_%d" % level_id
	return _config.get_value(section, "completed", false)


func get_best_moves(level_id: int) -> int:
	var section := "level_%d" % level_id
	return _config.get_value(section, "best_moves", -1)


func reset_all_progress() -> void:
	_config.clear()
	var err := _config.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to reset save data: %d" % err)
