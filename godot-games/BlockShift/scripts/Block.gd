class_name Block
extends Node2D
## A single colored block on the game grid.
## Handles rendering, animation, and state management.

signal slide_finished

enum State { IDLE, SLIDING, LOCKED }

var block_id: String = ""
var grid_pos: Vector2i = Vector2i.ZERO
var state: State = State.IDLE
var _color: Color = Color.WHITE
var _size: float = 80.0

var _tween: Tween


func _draw() -> void:
	var padding := 4.0
	var rect := Rect2(
		Vector2(padding, padding),
		Vector2(_size - padding * 2, _size - padding * 2)
	)

	# Shadow (offset below and right)
	var shadow_offset := Vector2(2, 2)
	var shadow_rect := Rect2(rect.position + shadow_offset, rect.size)
	var shadow_color := Color.BLACK
	shadow_color.a = 0.3
	draw_rect(shadow_rect, shadow_color, true)

	# Block body
	draw_rect(rect, _color, true)

	# Highlight (lightened top-left edge)
	var highlight_color := _color.lightened(0.3)
	var highlight_thickness := 3.0
	draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), highlight_color, highlight_thickness)
	draw_line(rect.position, rect.position + Vector2(0, rect.size.y), highlight_color, highlight_thickness)

	# Border (darkened outline)
	var border_color := _color.darkened(0.3)
	var border_thickness := 2.0
	draw_rect(rect, border_color, false)


func setup(id: String, color_hex: String, pos: Vector2i, cell_size: float) -> void:
	assert(not id.is_empty(), "Block ID cannot be empty")
	assert(not color_hex.is_empty() and (color_hex.begins_with("#") or color_hex.is_valid_html_color()), "Invalid color hex format")
	assert(cell_size > 0, "Cell size must be positive")

	block_id = id
	_color = Color(color_hex)
	grid_pos = pos
	_size = cell_size
	position = grid_to_world(grid_pos)
	queue_redraw()


func slide_to(new_grid_pos: Vector2i) -> void:
	if state != State.IDLE:
		return
	state = State.SLIDING
	grid_pos = new_grid_pos
	var target := grid_to_world(new_grid_pos)

	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	_tween.set_ease(Tween.EASE_OUT)
	_tween.set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(self, "position", target, 0.2)
	_tween.finished.connect(_on_slide_done, CONNECT_ONE_SHOT)


func _on_slide_done() -> void:
	state = State.IDLE
	slide_finished.emit()


func grid_to_world(gpos: Vector2i) -> Vector2:
	return Vector2(gpos.x * _size, gpos.y * _size)


func set_highlight(enabled: bool) -> void:
	if enabled:
		modulate = Color(1.2, 1.2, 1.2, 1.0)
	else:
		modulate = Color.WHITE


func _exit_tree() -> void:
	# Cleanup tween to prevent memory leaks
	if _tween and _tween.is_running():
		_tween.kill()
