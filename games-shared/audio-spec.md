# Block Shift — Audio Specification

## Sound Effects

| Sound | Trigger | Duration | Notes |
|---|---|---|---|
| block_slide | Block moves to new position | ~0.15s | Short, satisfying click/whoosh |
| block_invalid | Attempt to move into wall/block | ~0.1s | Subtle error tone |
| level_complete | All blocks match target | ~1.5s | Celebratory jingle |
| button_tap | Any UI button pressed | ~0.05s | Subtle click |

## Music

| Track | Where | Notes |
|---|---|---|
| menu_theme | Title screen, level select | Calm, looping, ~60s loop |
| gameplay_theme | During puzzle solving | Focused, ambient, ~90s loop |

## Format Requirements
- Sound effects: WAV or CAF (low latency)
- Music: AAC or MP3 (compressed, looping)
- All audio mono (saves space, no spatial audio needed for 2D puzzle)

## For initial validation
- Use placeholder sounds (simple synthesized tones)
- Replace with final audio assets later
- Both engines must implement the same audio trigger points
