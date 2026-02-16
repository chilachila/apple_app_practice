class_name GameGrid
extends Node2D
## Manages the puzzle grid: block placement, movement validation, win detection.

signal block_moved(block_id: String, from: Vector2i, to: Vector2i)
signal puzzle_solved

var grid_size: Vector2i = Vector2i(4, 4)
var cell_size: float = 80.0
var blocks: Dictionary = {}  # block_id -> Block node
var _grid: Array = []  # 2D occupancy: null or block_id


func setup(level_data: Dictionary) -> void:
	_clear()
	grid_size = GameManager.get_grid_size()
	_init_grid()
	_calculate_cell_size()

	for block_data in GameManager.get_blocks():
		var block := Block.new()
		block.setup(
			block_data["id"],
			block_data["color"],
			Vector2i(int(block_data["position"][0]), int(block_data["position"][1])),
			cell_size
		)
		blocks[block_data["id"]] = block
		_grid[block.grid_pos.y][block.grid_pos.x] = block.block_id
		add_child(block)

	queue_redraw()


func _calculate_cell_size() -> void:
	var viewport_size := get_viewport_rect().size
	var margin := 32.0
	var available_w := viewport_size.x - margin * 2
	var available_h := viewport_size.y * 0.6  # Reserve space for HUD
	var max_cell_w := available_w / grid_size.x
	var max_cell_h := available_h / grid_size.y
	cell_size = min(max_cell_w, max_cell_h)


func _init_grid() -> void:
	_grid.clear()
	for y in grid_size.y:
		var row: Array = []
		for x in grid_size.x:
			row.append(null)
		_grid.append(row)


func _draw() -> void:
	var grid_color := Color("#636E72")
	var cell_color := Color("#353B48")

	for y in grid_size.y:
		for x in grid_size.x:
			var rect := Rect2(
				Vector2(x * cell_size, y * cell_size),
				Vector2(cell_size, cell_size)
			)
			draw_rect(rect, cell_color, true)
			draw_rect(rect, grid_color, false, 1.0)

	# Draw target outlines
	var target_color := Color("#FFFFFF80")
	for target in GameManager.get_targets():
		var tx: int = int(target["position"][0])
		var ty: int = int(target["position"][1])
		var rect := Rect2(
			Vector2(tx * cell_size + 2, ty * cell_size + 2),
			Vector2(cell_size - 4, cell_size - 4)
		)
		draw_rect(rect, target_color, false, 2.0)


func try_move_block(block_id: String, direction: Vector2i) -> bool:
	if not blocks.has(block_id):
		return false
	var block: Block = blocks[block_id]
	if block.state != Block.State.IDLE:
		return false

	var new_pos := block.grid_pos + direction
	if not _is_valid_cell(new_pos):
		return false
	if _grid[new_pos.y][new_pos.x] != null:
		return false

	var old_pos := block.grid_pos
	_grid[old_pos.y][old_pos.x] = null
	_grid[new_pos.y][new_pos.x] = block_id
	block.slide_to(new_pos)
	block_moved.emit(block_id, old_pos, new_pos)

	GameManager.increment_moves()
	AudioManager.play_sfx("block_slide")

	# Check win after animation
	await block.slide_finished
	_check_win()
	return true


func _is_valid_cell(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < grid_size.x and pos.y >= 0 and pos.y < grid_size.y


func _check_win() -> void:
	var positions: Dictionary = {}
	for id in blocks:
		positions[id] = blocks[id].grid_pos
	print("Grid: Checking win. Block positions: ", positions)
	var won := GameManager.check_win(positions)
	print("Grid: GameManager.check_win returned: ", won)
	if won:
		print("Grid: Emitting puzzle_solved signal")
		puzzle_solved.emit()


func get_block_at(grid_pos: Vector2i) -> String:
	if not _is_valid_cell(grid_pos):
		return ""
	var occupant = _grid[grid_pos.y][grid_pos.x]
	return occupant if occupant != null else ""


func world_to_grid(world_pos: Vector2) -> Vector2i:
	var local_pos := world_pos - global_position
	return Vector2i(
		int(local_pos.x / cell_size),
		int(local_pos.y / cell_size)
	)


func get_grid_pixel_size() -> Vector2:
	return Vector2(grid_size.x * cell_size, grid_size.y * cell_size)


func _clear() -> void:
	for child in get_children():
		child.queue_free()
	blocks.clear()
	_grid.clear()
