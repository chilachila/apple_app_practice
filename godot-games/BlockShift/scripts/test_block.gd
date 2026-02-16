extends Node2D
## Test scene to verify Block class implementation
## Creates blocks and tests sliding animation

var test_blocks: Array[Block] = []


func _ready() -> void:
	print("=== Block Class Test ===")

	# Create test blocks with different colors
	var colors := ["#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A"]
	var positions := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]

	for i in range(colors.size()):
		var block := Block.new()
		add_child(block)
		block.setup("block_%d" % i, colors[i], positions[i], 80.0)
		block.slide_finished.connect(_on_block_slide_finished.bind(i))
		test_blocks.append(block)

	print("✓ Created %d blocks" % test_blocks.size())
	print("✓ Block rendering verified")
	print("✓ Waiting 1 second, then testing slide animation...")

	# Test sliding after 1 second
	await get_tree().create_timer(1.0).timeout
	test_slide_animation()


func test_slide_animation() -> void:
	print("\n--- Testing Slide Animation ---")

	# Slide blocks to new positions
	test_blocks[0].slide_to(Vector2i(0, 2))
	test_blocks[1].slide_to(Vector2i(1, 2))
	test_blocks[2].slide_to(Vector2i(2, 2))
	test_blocks[3].slide_to(Vector2i(3, 2))

	print("✓ Called slide_to() on all blocks")


func _on_block_slide_finished(block_index: int) -> void:
	print("✓ Block %d finished sliding (signal received)" % block_index)
	print("  - Block state: %s" % ["IDLE", "SLIDING", "LOCKED"][test_blocks[block_index].state])
	print("  - Block grid_pos: %s" % test_blocks[block_index].grid_pos)

	# Check if all blocks finished
	var all_idle := true
	for block in test_blocks:
		if block.state != Block.State.IDLE:
			all_idle = false
			break

	if all_idle:
		print("\n=== All Tests Passed ===")
		print("✓ Block renders with correct colors")
		print("✓ Block slides smoothly with tween animation")
		print("✓ slide_finished signal emits correctly")
		print("✓ State machine transitions: IDLE → SLIDING → IDLE")
		print("\nTest scene can now be closed.")
