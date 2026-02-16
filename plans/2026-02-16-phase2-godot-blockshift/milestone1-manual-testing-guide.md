# Milestone 1: Manual Testing Quick Start Guide

**IMPORTANT: This is a simplified guide. For detailed instructions, see:**
- `milestone1-verification-instructions.md` - Comprehensive testing procedure
- `milestone1-verification-addendum.md` - Critical corrections to level data format
- `milestone1-completion-template.txt` - Results checklist

## Prerequisites Verified

✅ Gameplay.tscn exists
✅ level_001.json exists
✅ Audio files present (block_slide.ogg, block_invalid.ogg, level_complete.ogg, button_tap.ogg)
✅ Grid.gd, Gameplay.gd, GameManager.gd implemented
✅ Block.gd, TouchInput.gd implemented

## Quick Start

### 1. Open Godot Project
```bash
cd /Users/junmac/code/apple_app_practice/godot-games/BlockShift
open -a Godot project.godot
```

### 2. Run Gameplay Scene
1. In FileSystem dock: double-click `scenes/Gameplay.tscn`
2. Press **F6** to run current scene

### 3. Test Level 001

**Level Setup:**
- Grid: 3×3
- Blocks: 2 (red 'a' at top-left, cyan 'b' at top-middle)
- Goals: 'a' → bottom-right (2,2), 'b' → center (1,1)
- Par: 6 moves

**What to Test:**
1. **No crashes** - Scene loads cleanly
2. **Smooth animation** - Blocks slide in 0.2 seconds, not teleport
3. **Win detection** - Triggers when both blocks reach goals
4. **Move counter** - Only increments on valid moves
5. **Sounds** - Play on block_slide, block_invalid, level_complete

### 4. Example Test Sequence

```
Initial: [a][b][ ]
         [ ][ ][ ]
         [ ][ ][ ]

Move 1: Drag 'b' down → center (1,1) ✅ Goal reached for 'b'!
Move 2: Drag 'a' right → (1,0)
Move 3: Drag 'a' right → (2,0)
Move 4: Drag 'a' down → (2,1)
Move 5: Drag 'a' down → (2,2) ✅ Goal reached for 'a'!

Result: WIN! (5 moves, under par of 6)
```

### 5. Expected Console Output

```
GameManager: Loaded level 1
Grid: 2 blocks created
Grid: Block 'a' moved from (0,0) to (1,0)
GameManager: Move count: 1
AudioManager: Playing block_slide
Grid: Block 'b' moved from (1,0) to (1,1)
GameManager: Move count: 2
... (more moves)
GameManager: Win condition met!
Gameplay: Puzzle solved
AudioManager: Playing level_complete
Error: Cannot open res://scenes/WinScreen.tscn (EXPECTED - not implemented yet)
```

### 6. Expected Warning (OK to Ignore)

```
Error: Cannot open res://scenes/WinScreen.tscn
```
This is NORMAL - WinScreen scene exists but is not fully wired up yet. The game should NOT crash.

### 7. Capture Screenshot

**When:** Right before winning move, or immediately after win triggers

**How:**
1. Press Command+Shift+4
2. Drag over game window
3. Save as `milestone1-vertical-slice.png`
4. Move to: `/Users/junmac/code/apple_app_practice/TestArtifacts/screenshots/`

### 8. Fill Out Results

Open and complete: `plans/2026-02-16-phase2-godot-blockshift/milestone1-completion-template.txt`

### 9. Commit Results

```bash
cd /Users/junmac/code/apple_app_practice
git add TestArtifacts/ plans/
git commit -m "docs(godot): verify Milestone 1 - Vertical Slice complete"
```

## Common Issues

### Blocks Won't Move
- Try dragging longer distance (swipe threshold ~20 pixels)
- Check console for touch input errors
- Verify blocks are not already animating

### No Sound
- Check volume is up
- Verify AudioManager autoload in Project Settings
- Check console for "Audio file not found" warnings (should not appear)

### Grid Not Visible
- Check GridContainer exists in Gameplay.tscn
- Verify GameManager loaded level successfully
- Look for red errors in console

### Scene Won't Run
- Ensure Gameplay.tscn is selected/open
- Try Run > Run Current Scene from menu
- Check for script errors in Output panel

## Success Criteria Summary

All 5 must pass:
- [ ] 1. No crashes during level completion
- [ ] 2. Smooth 0.2s block animation (not instant)
- [ ] 3. Win detection works, handles missing WinScreen gracefully
- [ ] 4. Move counter only increments on valid moves
- [ ] 5. Sounds play correctly (slide, invalid, complete)

## Next Steps After Passing

1. Screenshot saved to TestArtifacts/screenshots/
2. Completion template filled out
3. Commit with verification message
4. Proceed to Milestone 2 implementation (Task 8-12)

## Time Estimate

**Expected testing duration:** 10-15 minutes
- 2 min: Open project and scene
- 5 min: Test each criterion
- 2 min: Solve level completely
- 3 min: Screenshot and documentation
- 2 min: Commit

## Need Help?

Refer to detailed guides:
1. **Full testing procedure:** `milestone1-verification-instructions.md`
2. **Level data corrections:** `milestone1-verification-addendum.md`
3. **Implementation plan:** `001-implementation-plan.md`
