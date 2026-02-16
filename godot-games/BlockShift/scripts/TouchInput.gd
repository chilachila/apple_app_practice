class_name TouchInput
extends Node
## Handles touch/swipe input and translates to block movement directions.

signal swipe_detected(block_id: String, direction: Vector2i)

var grid: GameGrid
var _touch_start: Vector2 = Vector2.ZERO
var _is_touching: bool = false
var _selected_block_id: String = ""

const MIN_SWIPE_DISTANCE := 30.0


func setup(game_grid: GameGrid) -> void:
	grid = game_grid
	print("TouchInput: Setup complete, grid = ", grid, ", has blocks: ", grid.blocks.size() if grid else 0)


func _unhandled_input(event: InputEvent) -> void:
	print("TouchInput: Received input event: ", event.get_class())

	if GameManager.state != GameManager.GameState.PLAYING:
		print("TouchInput: GameManager state is not PLAYING, state = ", GameManager.state)
		return

	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	# Also support mouse for desktop testing
	elif event is InputEventMouseButton:
		print("TouchInput: Handling mouse button")
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion and _is_touching:
		print("TouchInput: Handling mouse motion")
		_handle_mouse_motion(event as InputEventMouseMotion)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touch_start = event.position
		_is_touching = true
		var grid_pos := grid.world_to_grid(event.position)
		_selected_block_id = grid.get_block_at(grid_pos)
		if _selected_block_id != "" and grid.blocks.has(_selected_block_id):
			grid.blocks[_selected_block_id].set_highlight(true)
	else:
		_finish_swipe(event.position)


func _handle_drag(event: InputEventScreenDrag) -> void:
	if not _is_touching:
		return
	var delta := event.position - _touch_start
	if delta.length() >= MIN_SWIPE_DISTANCE:
		_emit_swipe(delta)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		_touch_start = event.position
		_is_touching = true
		var grid_pos := grid.world_to_grid(event.position)
		_selected_block_id = grid.get_block_at(grid_pos)
		print("TouchInput: Mouse pressed at ", event.position, " -> grid ", grid_pos, " -> block '", _selected_block_id, "'")
		if _selected_block_id != "" and grid.blocks.has(_selected_block_id):
			grid.blocks[_selected_block_id].set_highlight(true)
	else:
		print("TouchInput: Mouse released, finishing swipe")
		_finish_swipe(event.position)


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	var delta := event.position - _touch_start
	if delta.length() >= MIN_SWIPE_DISTANCE:
		_emit_swipe(delta)


func _finish_swipe(end_pos: Vector2) -> void:
	if _is_touching:
		var delta := end_pos - _touch_start
		if delta.length() >= MIN_SWIPE_DISTANCE:
			_emit_swipe(delta)
		# Clear highlight
		if _selected_block_id != "" and grid.blocks.has(_selected_block_id):
			grid.blocks[_selected_block_id].set_highlight(false)
	_is_touching = false
	_selected_block_id = ""


func _emit_swipe(delta: Vector2) -> void:
	if _selected_block_id == "":
		print("TouchInput: No block selected, ignoring swipe")
		return

	var direction: Vector2i
	if abs(delta.x) > abs(delta.y):
		direction = Vector2i(1, 0) if delta.x > 0 else Vector2i(-1, 0)
	else:
		direction = Vector2i(0, 1) if delta.y > 0 else Vector2i(0, -1)

	print("TouchInput: Emitting swipe for block '", _selected_block_id, "' in direction ", direction)
	swipe_detected.emit(_selected_block_id, direction)

	# Clear state after swipe
	if grid.blocks.has(_selected_block_id):
		grid.blocks[_selected_block_id].set_highlight(false)
	_is_touching = false
	_selected_block_id = ""
