# Block Shift — Feature Checklist

Both Godot and Unity implementations must complete every item.
Mark with [x] when implemented and tested.

## Core Gameplay
- [ ] Grid rendering (correct size, colors, spacing)
- [ ] Block rendering (colored, positioned correctly)
- [ ] Touch input (swipe/tap to move blocks)
- [ ] Block movement animation (smooth tweening)
- [ ] Collision detection (blocks can't overlap, grid boundaries)
- [ ] Win condition detection (all blocks match target)
- [ ] Move counter (increments on each move)
- [ ] Block state machine (idle, sliding, locked)

## Scenes & Navigation
- [ ] Title screen (app name, play button)
- [ ] Level select screen (shows levels, completion status)
- [ ] Gameplay screen (grid, HUD, pause button)
- [ ] Win screen (congratulations, stats, next level)
- [ ] Scene transitions (smooth, no flicker)

## UI/HUD
- [ ] Move counter display
- [ ] Timer display (for timed levels)
- [ ] Level number display
- [ ] Pause menu (resume, restart, quit)
- [ ] Par moves indicator

## Audio
- [ ] Block slide sound effect
- [ ] Win jingle
- [ ] Background music (looping)
- [ ] Audio settings (mute toggle)

## Visual Effects
- [ ] Particle effect on puzzle completion
- [ ] Block highlight on selection

## Data & Persistence
- [ ] Load levels from JSON (shared format from games-shared/levels/)
- [ ] Save level completion status locally
- [ ] Save best score (moves) per level
- [ ] schema_version validation on level load

## Ads Integration
- [ ] Interstitial ad between levels
- [ ] Rewarded ad for hint (reveals one block's target position)
- [ ] Ad SDK initialization
- [ ] Graceful fallback when no ads available

## Screen Size Adaptation
- [ ] iPhone SE (small) — grid fits, text readable
- [ ] iPhone 16 (standard) — looks good
- [ ] iPhone 16 Pro Max (large) — no stretched/distorted elements
- [ ] iPad Pro (tablet) — layout adapts, not just scaled up

## Localization
- [ ] UI strings externalized (not hardcoded)
- [ ] Level names localizable
- [ ] At least 2 languages configured (en + one other)

## Accessibility
- [ ] VoiceOver announces block positions
- [ ] VoiceOver announces move results
- [ ] Dynamic Type support for text elements

## Performance
- [ ] 60 FPS during normal gameplay
- [ ] 100+ blocks stress test (measure FPS drop)
- [ ] Memory usage profiled and documented
- [ ] Startup time measured
