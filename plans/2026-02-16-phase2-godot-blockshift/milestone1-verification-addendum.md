# Milestone 1 Verification - Important Corrections

## CRITICAL: Read This First

The main verification instructions reference an outdated level data format. Use this addendum for accurate testing procedures.

## Actual Level 001 Data Structure

The real `level_001.json` uses this format:

```json
{
  "schema_version": 1,
  "id": 1,
  "name": "First Steps",
  "grid_size": [3, 3],
  "blocks": [
    {"id": "a", "color": "#FF6B6B", "position": [0, 0]},
    {"id": "b", "color": "#4ECDC4", "position": [1, 0]}
  ],
  "target": [
    {"id": "a", "position": [2, 2]},
    {"id": "b", "position": [1, 1]}
  ],
  "par_moves": 6,
  "time_limit_seconds": null
}
```

## Key Differences from Instructions

### 1. Block Movement is NOT Restricted by Direction
- The verification instructions reference `allowed_directions` - this does NOT exist in the actual level format
- Blocks can move in ANY direction (up, down, left, right) as long as:
  - Destination cell is within grid bounds
  - Destination cell is empty (no other block)
- Movement validation is handled by `Grid.try_move_block()` checking grid occupancy

### 2. Level 001 Block Positions

**Block A (Red #FF6B6B):**
- Start: (0, 0) - top-left corner
- Goal: (2, 2) - bottom-right corner
- Can move: right, down (or any valid direction)

**Block B (Cyan #4ECDC4):**
- Start: (1, 0) - top-middle
- Goal: (1, 1) - center
- Can move: right, down, left (or any valid direction)

### 3. Example Solution Path

There are multiple valid solutions. One example:

```
Initial State:
[a][b][ ]
[ ][ ][ ]
[ ][ ][ ]

Step 1: Move 'b' down (1,0) → (1,1)
[a][ ][ ]
[ ][b][ ]
[ ][ ][ ]

Step 2: Move 'b' reached goal! (stays at 1,1)

Step 3: Move 'a' right (0,0) → (1,0)
[ ][a][ ]
[ ][b][ ]
[ ][ ][ ]

Step 4: Move 'a' right (1,0) → (2,0)
[ ][ ][a]
[ ][b][ ]
[ ][ ][ ]

Step 5: Move 'a' down (2,0) → (2,1)
[ ][ ][ ]
[ ][b][a]
[ ][ ][ ]

Step 6: Move 'a' down (2,1) → (2,2)
[ ][ ][ ]
[ ][b][ ]
[ ][ ][a]

Win! Both blocks at goal positions (4 moves total, under par of 6)
```

### 4. Visual Indicators to Verify

**Grid Appearance:**
- 3×3 grid of dark cells with gray borders
- Target positions show white outline (semi-transparent)
- You should see 2 target outlines:
  - One at bottom-right (2,2) for block 'a'
  - One at center (1,1) for block 'b'

**Block Appearance:**
- Block 'a': Red/pink square at top-left
- Block 'b': Cyan/teal square at top-middle
- Blocks are slightly smaller than cells (padding)

**HUD Display:**
- Top of screen shows: "Level 1"
- Shows: "Moves: 0" initially
- Shows: "Par: 6"
- Timer label should be HIDDEN (no time limit)

### 5. Touch Input Testing

**How to Move Blocks:**
1. Click/tap on a block (red or cyan square)
2. Drag in the direction you want to move
3. Release to complete the move

**Expected Behavior:**
- Swipe must exceed minimum threshold (~20 pixels)
- Block slides smoothly to new position (0.2s animation)
- Move counter increments AFTER animation starts
- Invalid moves (into walls/other blocks) play "block_invalid" sound

**Common Invalid Moves:**
- Block 'a' left from (0,0) - out of bounds
- Block 'a' up from (0,0) - out of bounds
- Block 'b' left from (1,0) - would collide with block 'a'
- Any move into occupied cell

### 6. Win Detection Details

**When Win is Checked:**
- AFTER each block animation completes (`await block.slide_finished`)
- Not during animation
- Checks ALL blocks against ALL targets

**Win Condition:**
- Block 'a' at position (2,2)
- Block 'b' at position (1,1)
- Both conditions must be true simultaneously

**Expected Console Output:**
```
GameManager: Loaded level 1
Gameplay: Level loaded, grid size: (3, 3)
Grid: Block 'a' moved from (0,0) to (1,0)
GameManager: Move count: 1
Grid: Block 'b' moved from (1,0) to (1,1)
GameManager: Move count: 2
... (more moves)
GameManager: Win condition met!
Gameplay: Puzzle solved, transitioning to WinScreen
Error: Cannot open WinScreen.tscn (expected - not implemented yet)
```

### 7. AudioManager Testing Notes

**Sound Files Expected:**
- `res://sounds/block_slide.ogg` - plays on valid move
- `res://sounds/block_invalid.ogg` - plays on invalid move attempt
- `res://sounds/level_complete.ogg` - plays on win

**If Sounds Don't Play:**
- Check console for audio loading errors
- Verify AudioManager autoload is registered in Project Settings
- Check that sound files exist in `res://sounds/` directory

**Expected Audio Behavior:**
- "block_slide" triggers when `Grid.try_move_block()` returns true
- "level_complete" triggers when `Gameplay._on_puzzle_solved()` is called
- Audio should NOT block game logic (plays asynchronously)

### 8. Updated Success Criteria Checklist

Use this corrected checklist instead:

- [ ] **Criterion 1: No Crashes**
  - Scene loads without errors
  - Console shows level loaded message
  - Grid and blocks appear correctly

- [ ] **Criterion 2: Smooth Animation**
  - Blocks slide (not teleport) to new positions
  - Animation takes ~0.2 seconds
  - Uses smooth easing (CUBIC, EASE_IN_OUT)

- [ ] **Criterion 3: Win Detection**
  - Win triggers when both blocks reach goals
  - Console shows win message
  - WinScreen error is expected (graceful failure)

- [ ] **Criterion 4: Move Counter**
  - Starts at "Moves: 0"
  - Increments ONLY on valid moves
  - Invalid moves do NOT increment

- [ ] **Criterion 5: Sound Effects**
  - "block_slide" plays on valid move
  - "block_invalid" plays on invalid move attempt
  - "level_complete" plays on win

## Testing Tips

1. **Test Invalid Moves First** - Easier to verify counter doesn't increment
2. **Move Blocks Slowly** - Watch animation timing carefully
3. **Check Console Constantly** - Many confirmations are console-only
4. **Test Multiple Solutions** - Grid allows creative solving
5. **Don't Rush to Win** - Verify each criterion thoroughly first

## Screenshot Timing

Best time to capture screenshot:
- Right before making the winning move (both blocks one move from goals)
- Shows clear game state with visible UI elements
- Demonstrates move counter before win triggers

Alternate timing:
- Immediately after win message in console
- Before scene attempts WinScreen transition
- Shows final grid state

## Common Issues and Resolutions

### "Cannot find GridContainer node"
- Check Gameplay.tscn has unique name `%GridContainer`
- Verify node path matches @onready references

### "Block texture not found"
- Blocks use ColorRect (no texture required)
- Check Block.gd creates ColorRect child

### "Invalid swipe direction"
- Swipe threshold too high, try longer drag
- TouchInput may not be receiving input events

### "Level data parse error"
- Verify level_001.json syntax (valid JSON)
- Check schema_version == 1

## Self-Review Checklist

Before committing milestone completion:
- [ ] Verified all 5 success criteria
- [ ] Screenshot captured and saved correctly
- [ ] Completion template filled out with notes
- [ ] Any unexpected errors documented
- [ ] Ready to proceed to Milestone 2

## File Locations Quick Reference

- Level data: `/Users/junmac/code/apple_app_practice/godot-games/BlockShift/levels/level_001.json`
- Gameplay scene: `/Users/junmac/code/apple_app_practice/godot-games/BlockShift/scenes/Gameplay.tscn`
- Screenshot destination: `/Users/junmac/code/apple_app_practice/TestArtifacts/screenshots/milestone1-vertical-slice.png`
- Completion template: `/Users/junmac/code/apple_app_practice/plans/2026-02-16-phase2-godot-blockshift/milestone1-completion-template.txt`
