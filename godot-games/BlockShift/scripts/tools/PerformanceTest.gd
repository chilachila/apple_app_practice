extends SceneTree
## Headless performance test: measures script execution timing for comparison data.
## Run: godot --headless --path . --script scripts/tools/PerformanceTest.gd

const ITERATIONS := 1000

func _init() -> void:
	print("=== BlockShift Performance Test ===")
	_run_tests()
	quit()

func _run_tests() -> void:
	_test_json_parse()
	_test_win_detection()
	_test_block_creation()

func _test_json_parse() -> void:
	var path := "res://levels/level_001.json"
	var start := Time.get_ticks_usec()
	for i in ITERATIONS:
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			var text := file.get_as_text()
			JSON.parse_string(text)
	var elapsed_us := Time.get_ticks_usec() - start
	print("JSON parse (x%d): %.2f ms total, %.3f ms/call" % [
		ITERATIONS,
		elapsed_us / 1000.0,
		elapsed_us / 1000.0 / ITERATIONS
	])

func _test_win_detection() -> void:
	# Simulate win detection: check N block positions vs targets
	var positions := {"a": Vector2i(2, 2), "b": Vector2i(1, 1)}
	var targets := [
		{"id": "a", "position": [2, 2]},
		{"id": "b", "position": [1, 1]}
	]
	var start := Time.get_ticks_usec()
	for i in ITERATIONS * 100:
		var all_match := true
		for target in targets:
			var tid: String = target["id"]
			var tpos := Vector2i(int(target["position"][0]), int(target["position"][1]))
			if not positions.has(tid) or positions[tid] != tpos:
				all_match = false
				break
		if not all_match:
			push_error("Win detection failed")
	var elapsed_us := Time.get_ticks_usec() - start
	print("Win detection (x%d): %.2f ms total, %.4f ms/call" % [
		ITERATIONS * 100,
		elapsed_us / 1000.0,
		elapsed_us / 1000.0 / (ITERATIONS * 100)
	])

func _test_block_creation() -> void:
	# Measure time to create a block's data structures
	var colors := ["#FF6B6B", "#4ECDC4", "#45B7D1", "#F7DC6F", "#BB8FCE"]
	var start := Time.get_ticks_usec()
	for i in ITERATIONS:
		for c in colors:
			var color := Color(c)
			var pos := Vector2i(i % 10, i / 10 % 10)
			var _block_data := {"color": color, "pos": pos}
	var elapsed_us := Time.get_ticks_usec() - start
	print("Block data creation (x%d blocks): %.2f ms total, %.4f ms/block" % [
		ITERATIONS * len(colors),
		elapsed_us / 1000.0,
		elapsed_us / 1000.0 / (ITERATIONS * len(colors))
	])
	print("=== Test Complete ===")
