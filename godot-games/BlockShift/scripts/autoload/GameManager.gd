extends Node
## Global game state manager (autoload singleton).
## Tracks current level, move count, and game state transitions.

signal level_completed(level_id: int, moves: int, time_seconds: float)
signal move_made(count: int)
signal game_state_changed(new_state: GameState)

enum GameState { MENU, PLAYING, PAUSED, WON }

var current_level_id: int = -1
var current_level_data: Dictionary = {}
var move_count: int = 0
var elapsed_time: float = 0.0
var state: GameState = GameState.MENU

## Loads a level from the shared JSON format.
func load_level(level_id: int) -> bool:
	var path := "res://levels/level_%03d.json" % level_id
	if not FileAccess.file_exists(path):
		push_error("Level file not found: %s" % path)
		return false

	var file := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	if err != OK:
		push_error("Failed to parse level %d: %s" % [level_id, json.get_error_message()])
		return false

	var data: Dictionary = json.data
	if data.get("schema_version", 0) != 1:
		push_error("Unsupported schema_version in level %d" % level_id)
		return false

	current_level_data = data
	current_level_id = level_id
	move_count = 0
	elapsed_time = 0.0
	set_state(GameState.PLAYING)
	return true


func increment_moves() -> void:
	move_count += 1
	move_made.emit(move_count)


func check_win(block_positions: Dictionary) -> bool:
	var targets: Array = current_level_data.get("target", [])
	for target in targets:
		var block_id: String = target["id"]
		var target_pos := Vector2i(int(target["position"][0]), int(target["position"][1]))
		if not block_positions.has(block_id):
			return false
		if block_positions[block_id] != target_pos:
			return false
	return true


func complete_level() -> void:
	set_state(GameState.WON)
	level_completed.emit(current_level_id, move_count, elapsed_time)
	SaveManager.save_level_result(current_level_id, move_count)


func set_state(new_state: GameState) -> void:
	state = new_state
	game_state_changed.emit(new_state)


func get_par_moves() -> int:
	return int(current_level_data.get("par_moves", 0))


func get_time_limit() -> float:
	var limit = current_level_data.get("time_limit_seconds")
	if limit == null:
		return -1.0
	return float(limit)


func get_grid_size() -> Vector2i:
	var size: Array = current_level_data.get("grid_size", [4, 4])
	return Vector2i(int(size[0]), int(size[1]))


func get_blocks() -> Array:
	return current_level_data.get("blocks", [])


func get_targets() -> Array:
	return current_level_data.get("target", [])
