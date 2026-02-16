# Milestone 1 Verification Instructions

## Overview
This document provides step-by-step instructions for manually testing Milestone 1: Vertical Slice of the BlockShift Godot implementation.

## Milestone 1 Success Criteria

- ✅ Can complete level_001.json without crashes
- ✅ Blocks move smoothly with animation
- ✅ Win detection triggers correctly
- ✅ Move counter increments on valid moves only
- ✅ Sounds play on block slide and level complete

## Prerequisites

- Godot 4.4 or later installed
- BlockShift project at `/Users/junmac/code/apple_app_practice/godot-games/BlockShift`
- Level data file exists at `res://levels/level_001.json`

## Testing Procedure

### Step 1: Open the Project

```bash
cd /Users/junmac/code/apple_app_practice/godot-games/BlockShift
open -a Godot project.godot
```

Wait for Godot editor to fully load the project.

### Step 2: Run the Gameplay Scene

1. In the FileSystem dock, navigate to `res://scenes/Gameplay.tscn`
2. Double-click to open the scene in the editor
3. Press **F6** (or click "Run Current Scene" button) to launch the scene

### Step 3: Verify Criterion 1 - No Crashes

**Expected Behavior:**
- Scene loads without errors
- Console shows: `GameController: Loaded level: level_001.json`
- 3×3 grid appears on screen
- 2 blocks visible (IDs: "block_a", "block_b")
- UI shows: "Moves: 0/6"

**What to Look For:**
- No red error messages in Godot console
- No script errors or null reference exceptions
- Scene runs without freezing

**Test Action:**
- Let the scene run for 5 seconds
- Observe the console output

**Pass/Fail:**
- [ ] PASS: Scene loads cleanly, no errors
- [ ] FAIL: Console shows errors (document error message)

### Step 4: Verify Criterion 2 - Smooth Block Animation

**Expected Behavior:**
- Blocks move with 0.2-second tween animation
- Movement is smooth, not instant
- Blocks do not overlap during animation
- Animation uses TRANS_CUBIC, EASE_IN_OUT easing

**Test Actions:**
1. Click on a block
2. Drag in a valid direction (check level_001.json for allowed moves)
3. Release to complete the move
4. Observe the animation

**What to Look For:**
- Block smoothly slides to new position
- Animation takes approximately 0.2 seconds
- Easing makes movement feel natural (slow start, fast middle, slow end)

**Pass/Fail:**
- [ ] PASS: Animation is smooth and takes ~0.2s
- [ ] FAIL: Movement is instant or jerky (describe behavior)

### Step 5: Verify Criterion 3 - Win Detection

**Expected Behavior:**
- When all blocks reach their goal positions, level completes
- Console shows: `GameController: Level complete!`
- Console shows: `GameController: No WinScreen scene found, skipping transition`
- Scene does NOT crash (WinScreen is not yet implemented)

**Test Actions:**
1. Complete level_001.json by moving blocks to their goals
2. Check level_001.json for goal positions:
   - "block_a": Should end at row 0, col 2
   - "block_b": Should end at row 2, col 0
3. Observe console output when last block reaches goal

**What to Look For:**
- Console message confirms level complete
- No crash when WinScreen is missing (graceful degradation)
- Game state stops accepting input after win

**Pass/Fail:**
- [ ] PASS: Win detection triggers, scene handles missing WinScreen gracefully
- [ ] FAIL: No win message, or scene crashes

### Step 6: Verify Criterion 4 - Move Counter

**Expected Behavior:**
- Counter starts at "Moves: 0/6"
- Counter increments ONLY on valid moves
- Invalid moves (e.g., dragging into a wall) do NOT increment counter
- Counter format: "Moves: X/6" where X is current move count

**Test Actions:**
1. Attempt an invalid move (drag block toward edge of grid)
2. Observe counter does NOT increment
3. Perform a valid move
4. Observe counter increments by 1
5. Repeat for multiple moves

**What to Look For:**
- Counter updates immediately after valid move
- Counter ignores invalid move attempts
- Number format is correct

**Pass/Fail:**
- [ ] PASS: Counter increments only on valid moves
- [ ] FAIL: Counter increments on invalid moves, or doesn't update

### Step 7: Verify Criterion 5 - Sound Effects

**Expected Behavior:**
- "block_slide" sound plays when block moves
- "level_complete" sound plays when level is won
- Sounds are audible and not distorted

**Test Actions:**
1. Ensure system audio is on and volume is up
2. Perform a valid block move
3. Listen for "block_slide" sound (placeholder/test sound)
4. Complete the level
5. Listen for "level_complete" sound

**What to Look For:**
- Sound plays immediately when block starts moving
- Win sound plays when level completes
- No audio glitches or errors in console

**Pass/Fail:**
- [ ] PASS: Both sounds play correctly
- [ ] FAIL: No sound, or audio errors (describe issue)

### Step 8: Capture Screenshot

**When to Capture:**
- Right BEFORE the level completes (all blocks one move away from goals)
- Or immediately AFTER win detection (before WinScreen transition attempt)

**How to Capture:**
1. While Gameplay scene is running, press **Command+Shift+4**
2. Drag to select the Godot game window
3. Screenshot saves to Desktop by default
4. Rename screenshot to `milestone1-vertical-slice.png`
5. Move to: `/Users/junmac/code/apple_app_practice/TestArtifacts/screenshots/`

**Screenshot Should Show:**
- 3×3 grid with blocks visible
- Move counter in UI (e.g., "Moves: 5/6")
- Clear visual confirmation of game state

### Step 9: Document Results

1. Open `milestone1-completion-template.txt`
2. Check off each success criterion
3. Add any notes about unexpected behavior
4. Confirm screenshot location

## Expected vs. Unexpected Errors

### Expected (OK to Ignore)

**"No WinScreen scene found, skipping transition"**
- This is NORMAL - WinScreen is not implemented until Milestone 2
- Scene should continue running without crashing

### Unexpected (Report These)

**"Failed to load level: level_001.json"**
- Level file missing or malformed
- Check `res://levels/level_001.json` exists

**"Null reference exception in GameController"**
- Script initialization error
- Report full error message

**"AudioPlayer not found" or audio errors**
- Sound system not properly configured
- Check res://sounds/ directory

**Blocks overlap or teleport**
- Animation system failure
- Describe exact behavior

## Level 001 Reference Data

```json
{
  "id": "level_001",
  "name": "Tutorial - First Steps",
  "par": 6,
  "grid_size": {"rows": 3, "cols": 3},
  "blocks": [
    {
      "id": "block_a",
      "color": "red",
      "start_pos": {"row": 0, "col": 0},
      "goal_pos": {"row": 0, "col": 2},
      "allowed_directions": ["right"]
    },
    {
      "id": "block_b",
      "color": "blue",
      "start_pos": {"row": 2, "col": 2},
      "goal_pos": {"row": 2, "col": 0},
      "allowed_directions": ["left"]
    }
  ],
  "obstacles": []
}
```

**Solution:**
1. Move block_a right (0,0) → (0,1)
2. Move block_a right (0,1) → (0,2) - GOAL REACHED
3. Move block_b left (2,2) → (2,1)
4. Move block_b left (2,1) → (2,0) - GOAL REACHED
5. **Win condition met** (2 moves per block = 4 total moves, under par of 6)

## Next Steps After Verification

1. Complete the success criteria checklist in `milestone1-completion-template.txt`
2. Verify screenshot is saved to `TestArtifacts/screenshots/milestone1-vertical-slice.png`
3. Stage and commit:
   ```bash
   cd /Users/junmac/code/apple_app_practice
   git add TestArtifacts/ plans/
   git commit -m "docs(godot): verify Milestone 1 - Vertical Slice complete"
   ```

## Troubleshooting

### Godot Editor Won't Open
- Check Godot is installed: `which godot` or `ls /Applications/Godot.app`
- Try: `open -a Godot.app /Users/junmac/code/apple_app_practice/godot-games/BlockShift/project.godot`

### Scene Won't Run (F6 Disabled)
- Ensure `Gameplay.tscn` is the active scene in editor
- Try: Run > Run Current Scene from menu

### No Blocks Visible
- Check console for level load error
- Verify `level_001.json` is in `res://levels/`
- Check Block.tscn exists at `res://scenes/Block.tscn`

### Blocks Won't Move
- Check console for input handling errors
- Verify BlockInputHandler is attached to blocks
- Try clicking different parts of the block sprite

## Success Summary

After completing all steps, you should have:
- ✅ Verified all 5 success criteria
- ✅ Screenshot captured and saved
- ✅ Completion template filled out
- ✅ Ready to commit milestone completion

**Estimated Testing Time:** 10-15 minutes
