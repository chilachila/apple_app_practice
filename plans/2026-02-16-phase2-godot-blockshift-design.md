# Phase 2: Godot Block Shift — Design Document

**Date:** 2026-02-16
**Status:** Approved
**Approach:** Vertical Slice (One complete level → Expand → Polish → Validate)

---

## Overview

Build the Block Shift puzzle game in Godot 4.6 to validate Godot's iOS pipeline and collect comparison data against Unity (Phase 3). The game implements a sliding block puzzle where players rearrange colored blocks to match a target pattern.

### Scope Clarifications

Based on brainstorming session:

| Area | Decision |
|------|----------|
| **Assets** | Search web for small, simple, downloadable test assets (audio, visual) |
| **Ad Integration** | Functional stub (realistic behavior without real SDK) |
| **Accessibility** | Basic implementation (VoiceOver labels, Dynamic Type on main text) |
| **Localization** | English + Korean + Japanese with real translations |
| **Device Testing** | iPhone 16 for development, full matrix (SE/16/Pro Max/iPad) at completion |
| **Performance** | Basic validation + documented stress test (100+ blocks), measure FPS/memory/startup |

### Implementation Strategy

**Vertical Slice Approach:**
1. **Milestone 1:** One playable level (Gameplay scene complete)
2. **Milestone 2:** Full game flow (all scenes, navigation)
3. **Milestone 3:** Polish + assets (audio, localization, accessibility, ads stub)
4. **Milestone 4:** iOS validation (export, device testing, performance profiling)

---

## Architecture & Components

### Overall Structure

```
Block Shift (Godot)
├── Autoload Singletons (always loaded)
│   ├── GameManager — level data, game state, move counting
│   ├── AudioManager — SFX/music playback, mute toggle
│   ├── SaveManager — level completion persistence (ConfigFile)
│   └── AdManager — ad stub (interstitial, rewarded)
│
├── Core Game Classes
│   ├── Block (Node2D) — individual colored block with Tween animation
│   ├── GameGrid (Node2D) — manages grid, blocks, collision, win detection
│   └── TouchInput (Node) — swipe detection (swipe-to-move, no tap-select)
│
└── Scenes (user flow)
    ├── TitleScreen.tscn — app name, play button
    ├── LevelSelect.tscn — level grid with completion status
    ├── Gameplay.tscn — grid + HUD + pause menu
    └── WinScreen.tscn — stats, next level button
```

### Key Design Decisions

**1. Autoload singletons for global state**
- GameManager holds current level data, move count, game state enum
- AudioManager caches AudioStreamPlayer nodes, handles mute toggle
- SaveManager wraps ConfigFile for simple key-value persistence
- AdManager simulates loading delays, shows "Ad Would Display Here" overlays
- *Why:* Accessible from any scene, survives scene transitions, matches Godot conventions

**2. Node2D-based rendering (not Control/UI)**
- Grid and Blocks are Node2D (use draw commands, transforms)
- HUD elements are Control nodes (labels, buttons)
- *Why:* Easier to animate blocks with Tween, better performance for grid rendering

**3. Signal-based communication**
- GameGrid emits `puzzle_solved` → Gameplay listens → transitions to WinScreen
- GameManager emits `move_made` → Gameplay updates move counter label
- TouchInput emits `swipe_detected` → Gameplay validates and moves block
- *Why:* Decouples components, reduces tight coupling, idiomatic Godot

**4. JSON level loading from shared format**
- Levels copied from `games-shared/levels/` to `godot-games/BlockShift/levels/`
- GameManager validates `schema_version == 1` on load
- Unity will use identical level files for fair comparison
- *Why:* Ensures both engines build the same game to the same spec

**5. AdManager stub approach**
- Simulates ad loading delays (0.5-2s random)
- Shows modal "Ad Would Display Here" overlay with close button
- Handles interstitial (between levels, every 3 levels) and rewarded (hint system)
- Tracks "ads available" state (can toggle to simulate no-network)
- *Why:* Proves integration points work, Unity uses same approach for fair comparison

### Screen Size Adaptation Strategy

**Dynamic cell size calculation in GameGrid:**

```gdscript
func _calculate_cell_size() -> void:
    var viewport_size := get_viewport_rect().size
    var margin := 32.0
    var available_w := viewport_size.x - margin * 2
    var available_h := viewport_size.y * 0.6  # Reserve 40% for HUD (adjust if too much on SE)
    var max_cell_w := available_w / grid_size.x
    var max_cell_h := available_h / grid_size.y
    cell_size = min(max_cell_w, max_cell_h)  # Square cells, fit to smallest dimension
```

**Approach:**
- No Camera2D zoom/scale (keeps pixel-perfect rendering)
- Grid calculates cell size based on viewport dimensions at runtime
- Larger screens → larger cells (not more cells)
- HUD uses Control anchors (top/bottom) to adapt to screen height
- Minimum cell size: 40px (readable on iPhone SE)
- Maximum cell size: 120px (doesn't look absurd on iPad Pro)
- *Why:* Works across iPhone SE (390×844) to iPad Pro (1024×1366) without distortion

**Note:** The 40% HUD allocation may be too much on iPhone SE. During implementation, adjust to a minimum pixel height for HUD instead of percentage if needed.

### TouchInput Model

**Swipe-to-move (primary input):**
- User swipes on a block → block moves in swipe direction (up/down/left/right)
- Grid validates move (boundary, collision), plays animation if valid
- No "selected block" state — direct manipulation only
- *Why:* Natural mobile gesture, works on small screens, simpler implementation

**Tap-to-select NOT included:**
- Avoids "selected block" state complexity
- Reduces ambiguity (what happens if you tap empty cell?)
- Unity will use identical swipe-only model for fair comparison

---

## Data Flow

### Level Loading & Gameplay Flow

```
User launches app
    ↓
TitleScreen.tscn loads
    ↓
User taps "Play" → change_scene_to_file("LevelSelect.tscn")
    ↓
LevelSelect displays levels 1-N (from SaveManager completion status)
    ↓
User taps level → GameManager.load_level(level_id)
    ├─ Reads "res://levels/level_001.json"
    ├─ Validates schema_version == 1
    ├─ Stores in GameManager.current_level_data
    └─ Sets GameManager.state = PLAYING
    ↓
change_scene_to_file("Gameplay.tscn")
    ↓
Gameplay._ready()
    ├─ Creates GameGrid, passes current_level_data
    ├─ GameGrid spawns Block nodes from level data
    ├─ Creates TouchInput, connects swipe_detected signal
    └─ Sets up HUD (move counter, timer, par)
    ↓
User swipes block
    ↓
TouchInput detects swipe → emits swipe_detected(block_id, direction)
    ↓
Gameplay receives signal → calls GameGrid.try_move_block()
    ├─ Validates move (boundary, collision)
    ├─ If valid:
    │   ├─ Updates grid occupancy array
    │   ├─ Block.slide_to(new_pos) — Tween animation (0.2s)
    │   ├─ GameManager.increment_moves() → emits move_made signal
    │   ├─ AudioManager.play_sfx("block_slide")
    │   └─ After animation completes: check_win()
    └─ If invalid: AudioManager.play_sfx("block_invalid")
    ↓
check_win() compares block positions to target
    ├─ If all match:
    │   ├─ GameGrid emits puzzle_solved
    │   ├─ Gameplay receives → GameManager.complete_level()
    │   ├─ SaveManager.save_level_result(level_id, move_count)
    │   ├─ AudioManager.play_sfx("level_complete")
    │   ├─ (Optional) await AdManager.show_interstitial() if level % 3 == 0
    │   └─ change_scene_to_file("WinScreen.tscn")
    └─ If not: continue playing
```

### Key Data Flows

**1. Level data pipeline:**
- JSON file → GameManager.load_level() → validates → stores in current_level_data
- GameGrid.setup() reads from GameManager, spawns Block nodes
- *Why:* Single source of truth in GameManager, any scene can reload level

**2. Move validation & animation:**
- TouchInput (gesture) → Gameplay (controller) → GameGrid (logic) → Block (visual)
- Grid validates before animating (prevents invalid moves from starting)
- GameManager increments moves only on valid moves
- *Why:* Separation of concerns, easy to test grid logic independently

**3. State persistence:**
- GameManager.complete_level() → SaveManager.save_level_result()
- SaveManager uses ConfigFile (INI-style: `[level_1] completed=true, best_moves=12`)
- LevelSelect reads SaveManager to show completion checkmarks
- *Why:* Survives app restart, simple format for debugging

**4. Audio triggering:**
- Game events → AudioManager.play_sfx(sound_name)
- AudioManager caches AudioStreamPlayer nodes, reuses them
- *Why:* Centralized mute toggle, prevents "load audio on every play" stutter

**5. Ad display flow:**
- Gameplay → `await AdManager.show_interstitial()` → scene transition
- AdManager shows overlay, simulates delay, closes
- **Critical:** Must `await` to prevent scene change during ad display
- *Why:* Realistic integration point testing without real SDK complexity

---

## Error Handling & Edge Cases

### Level Loading Errors

**Problem:** JSON file missing, corrupted, or wrong schema version

**Handling:**
```gdscript
func load_level(level_id: int) -> bool:
    var path := "res://levels/level_%03d.json" % level_id

    # File doesn't exist
    if not FileAccess.file_exists(path):
        push_error("Level file not found: %s" % path)
        return false  # Caller shows "Level Locked" UI

    # JSON parse error
    var json := JSON.new()
    var err := json.parse(file_content)
    if err != OK:
        push_error("Failed to parse level %d: %s" % [level_id, json.get_error_message()])
        return false

    # Schema version mismatch
    if data.get("schema_version", 0) != 1:
        push_error("Unsupported schema_version in level %d" % level_id)
        return false

    return true
```

**Fallback:** LevelSelect shows "Level Locked" or skips broken levels entirely

### Invalid Move Attempts

**Problem:** User swipes block into wall, another block, or out of bounds

**Handling:**
- `GameGrid.try_move_block()` validates before animating
- Returns `false` if invalid (boundary, collision)
- Plays "block_invalid" sound
- Block doesn't animate (visual feedback that move failed)
- Move counter doesn't increment

**Why:** No "stuck animation" bugs, clear feedback to player

### Ad Loading Failures (Stub)

**Problem:** Ad SDK unavailable (simulated with random failure)

**Handling:**
```gdscript
func show_interstitial() -> void:
    if not _ads_available:
        return  # Graceful skip — game continues

    _show_ad_overlay("Interstitial Ad")
    await get_tree().create_timer(randf_range(0.5, 2.0)).timeout

    # Simulate 10% failure rate
    if randf() < 0.1:
        push_warning("Ad failed to load (simulated)")
        return  # Game continues without ad

    _display_mock_ad()
```

**Why:** Documents how game handles ad failures, Unity uses same approach

### Scene Transition Edge Cases

**Problem:** User pauses during block animation, or quits mid-level

**Handling:**
1. **Pause during animation:**
   - `get_tree().paused = true` stops Tween animations automatically
   - Resume continues animation from paused state
   - Godot handles this via scene tree pause mechanism

2. **Quit mid-level:**
   - Level progress not saved until `complete_level()` called
   - Returning to level restarts from beginning
   - Move count resets (no partial completion tracking)

**Why:** Simpler than checkpointing, matches typical puzzle game behavior

### Screen Size Edge Cases

**Problem:** Very small screen (iPhone SE) or very large (iPad Pro)

**Handling:**
- Minimum cell size: 40px (readable on smallest device)
- Maximum cell size: 120px (doesn't look absurdly large on iPad)
- If grid exceeds viewport even at min size: unlikely with 3×3 to 6×6 grids
- HUD ratio adjustment if 40% is too much on iPhone SE (use min pixel height instead)

**Testing:** Device matrix sweep in Milestone 4

### Asset Loading Failures

**Problem:** Audio file missing, translation file missing

**Handling:**
1. **Missing audio:**
   - `AudioManager.play_sfx()` checks if stream loaded
   - If null: logs warning, game continues silently
   - No crash, just missing sound effect

2. **Missing translation:**
   - Godot falls back to base locale (English) automatically
   - No action needed, framework handles it

**Why:** Graceful degradation, game stays playable

### Unsolvable Puzzle Detection

**Problem:** Level JSON is valid but puzzle is mathematically unsolvable

**Handling:**
- **Not a runtime error** — this is a level design validation issue
- Level files in `games-shared/levels/` should be play-tested before finalization
- **Optional nice-to-have:** Create validation script that brute-forces small grids to detect unsolvable configurations (not a blocker for Phase 2)

**Why:** Design-time validation, not runtime error handling

---

## Testing Approach

### Milestone-Based Testing

**Milestone 1: One Playable Level (Vertical Slice)**
- **Manual testing:** Launch Gameplay scene directly in Godot editor
- **Actions:** Load level_001.json, swipe blocks, complete puzzle
- **Verify:** Block movement, collision detection, win detection, move counter, timer
- **Validation:** Can complete level, transitions to WinScreen
- **Capture:** Screenshot of completed level, log any errors

**Milestone 2: Full Game Flow**
- **Manual testing:** TitleScreen → LevelSelect → Gameplay → WinScreen loop
- **Actions:** Navigate all scenes, play multiple levels, test save/load
- **Verify:** All scene transitions, level progression, completion status persistence
- **Validation:** Can navigate entire app without crashes, levels unlock correctly
- **Capture:** Flow video, SaveManager ConfigFile contents

**Milestone 3: Polish + Assets**
- **Manual testing:** Audio playback, language switching, ad stub display, accessibility
- **Actions:** Toggle mute, change language in settings, trigger ads, test VoiceOver labels
- **Verify:** Sounds play on events, translations load, ad overlay shows/closes, basic accessibility hints
- **Validation:** Mute toggle works, all 3 languages available, ad stub behaves realistically
- **Capture:** Screenshots of each language, ad overlay behavior

**Milestone 4: iOS Validation**
- **Automated:** Export to iOS, install on 4 simulators (SE, 16, Pro Max, iPad Pro)
- **Manual testing:** Play level on each device, verify layout adapts
- **Performance:** Godot profiler on stress test level (100+ blocks)
- **Validation:** 60 FPS on normal levels, documented metrics, no crashes
- **Capture:** Screenshots per device, performance data, crash logs

### Performance Testing Details

**Normal gameplay (3-10 blocks):**
- **Target:** 60 FPS sustained
- **Tool:** Godot editor debugger (Monitor tab)
- **Metric:** Record min/max/avg FPS over 2-minute play session
- **Document:** FPS stability, frame time variance

**Stress test (100+ blocks):**
- **Create:** `level_stress.json` with 100 blocks on 10×10 grid
- **Actions:** Load in Gameplay scene, move blocks rapidly, measure performance
- **Tool:** Godot profiler (Physics, Rendering, Script time)
- **Metrics to document:**
  - FPS (expect drop below 60, measure how much)
  - Memory usage (MB)
  - Frame time breakdown (rendering vs. physics vs. script)
  - CPU time per subsystem

**Startup time:**
- **Cold start:** Quit app fully (kill process), launch, measure time to TitleScreen visible
- **Warm start:** Background app (home button), reopen, measure resume time
- **Tool:** Xcode Instruments (Time Profiler) or manual stopwatch
- **Metric:** Document both cold and warm startup times in milliseconds

**Device matrix:**
- Run stress test + startup time measurement on all 4 devices
- Document which device shows worst performance (likely iPhone SE)
- Compare against Unity's results in Phase 3 for relative performance

**Crash/error log capture:**
- During iOS testing, capture logs with:
  ```bash
  xcrun simctl spawn booted log show --predicate 'process == "BlockShift"' --last 5m > TestArtifacts/blockshift-ios-log.txt
  ```
- Save crash logs to `TestArtifacts/` alongside screenshots
- Document crash frequency (e.g., "Godot crashed 3 times during export vs Unity 0")

**Binary size measurement:**
- After iOS export, measure IPA size and document breakdown:
  ```bash
  ls -lh BlockShift.ipa  # Total size
  unzip -l BlockShift.ipa | tail -20  # What's consuming space
  ```
- Document: Godot runtime size, asset size, total IPA size
- Unity comparison will use same measurement approach

### What NOT to Test

**No unit tests for Godot scripts:**
- GDScript doesn't have a mature unit test framework like Swift/XCTest
- Godot's architecture favors integration testing (run scenes, verify behavior)
- *Decision:* Manual testing + visual validation is sufficient for comparison purposes

**No automated UI tests:**
- No XCUITest equivalent for Godot games
- Touch simulation possible via code but fragile and time-consuming
- *Decision:* Manual test matrix on 4 devices, capture screenshots for evidence

**No CI/CD pipeline:**
- Phase 2 is exploratory/comparison-focused, not production deployment
- *Decision:* Local builds only, manual validation, no automated deployment

### Documentation Requirements

After Milestone 4, fill in `games-shared/comparison-report-template.md`:

**Implementation metrics:**
- Time spent per milestone (track hours roughly)
- Lines of GDScript written:
  ```bash
  find godot-games/BlockShift -name "*.gd" | xargs wc -l
  ```
- IPA file size after export + breakdown (runtime vs. assets)

**Runtime metrics:**
- FPS (normal gameplay + stress test)
- Memory usage (normal + stress test)
- Startup time (cold + warm)
- Device performance comparison (which device struggled most)

**Developer experience notes:**
- Documentation quality (Godot docs clarity, examples, searchability)
- Error messages (helpful vs. cryptic, with examples)
- Edit → test loop speed (seconds from GDScript change to seeing it in game)
- Export process complexity (steps required, time taken, errors encountered)
- "Would you build a second game in Godot?" (subjective but valuable)

---

## Milestones & Success Criteria

### Milestone 1: Vertical Slice (One Playable Level)

**Deliverables:**
- Block class with Tween animation, state machine (idle, sliding, locked)
- TouchInput class with swipe detection (4 directions)
- GameGrid rendering, collision detection, win detection
- Gameplay scene with HUD (move counter, timer, par moves)
- Load level_001.json, play through, detect win
- Basic audio (block slide, level complete sounds from web search)

**Success Criteria:**
- Can complete level_001.json without crashes
- Blocks move smoothly with animation
- Win detection triggers correctly
- Move counter increments on valid moves only
- Sounds play on block slide and level complete

**Estimated Time:** 8-12 hours

---

### Milestone 2: Full Game Flow

**Deliverables:**
- TitleScreen scene with "Play" button
- LevelSelect scene showing 3 levels with completion status
- WinScreen scene with stats (moves, time, par comparison)
- GameManager autoload with level loading, state management
- SaveManager autoload with ConfigFile persistence
- Scene transitions: Title → LevelSelect → Gameplay → Win → LevelSelect

**Success Criteria:**
- Can navigate from TitleScreen through all 3 levels
- Completion status persists after app restart
- Best move count saved per level
- Scene transitions smooth, no flicker

**Estimated Time:** 4-6 hours

---

### Milestone 3: Polish + Assets

**Deliverables:**
- AudioManager autoload with mute toggle, caching
- Localization CSV with English, Korean, Japanese translations (searched from web)
- AdManager stub (interstitial every 3 levels, rewarded for hint)
- Basic accessibility labels on buttons/UI (VoiceOver compatible)
- Dynamic Type support on main text elements
- Pause menu (resume, restart, quit)

**Success Criteria:**
- All 3 languages switch correctly
- Mute toggle persists and works
- Ad stub shows overlay with realistic delay
- VoiceOver announces button labels
- Pause menu functional

**Estimated Time:** 6-8 hours

---

### Milestone 4: iOS Validation

**Deliverables:**
- iOS export via Godot export templates
- Install on 4 simulators (iPhone SE, 16, Pro Max, iPad Pro)
- Performance profiling (normal + stress test)
- Crash log collection
- Comparison report data filled in

**Success Criteria:**
- Game runs on all 4 devices without crashes
- 60 FPS on normal levels (3-10 blocks)
- Stress test (100+ blocks) documented with FPS/memory metrics
- Startup time measured (cold + warm)
- Screenshots captured per device
- IPA size + breakdown documented
- No critical bugs blocking gameplay

**Estimated Time:** 4-6 hours

**Total Estimated Time:** 22-32 hours

---

## Phase 2 Success Criteria

Phase 2 is complete when:

✅ All 73 items in `games-shared/feature-checklist.md` are checked
✅ Game runs on iOS simulator without crashes
✅ Comparison data documented in `games-shared/comparison-report-template.md`
✅ Performance metrics captured (FPS, memory, startup time)
✅ Developer experience notes written (docs quality, error messages, edit→test loop)
✅ Build artifacts saved: IPA file, screenshots, logs, profiler data

**Next Step:** Phase 3 (Unity Block Shift) uses identical approach for fair comparison.

---

## Open Questions / Deferred Decisions

1. **Hint system implementation:** Rewarded ad triggers hint, but what does hint reveal? (Deferred: implement as "show one block's target position")
2. **Level unlock logic:** All levels unlocked from start, or unlock sequentially? (Deferred: unlock all for testing simplicity)
3. **Particle effects:** Feature checklist requires sparkle on puzzle complete. (Deferred: use Godot built-in particles, minimal configuration)
4. **HUD ratio on iPhone SE:** 40% may be too much vertical space. (Adjust during implementation: use min pixel height instead of percentage if needed)

---

**Document Version:** 1.0
**Last Updated:** 2026-02-16
**Status:** Approved, ready for implementation plan
