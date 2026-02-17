# Block Shift — Engine Comparison Report

**Date:** 2026-02-16 (Godot); Unity TBD
**Build order:** Godot first, Unity second

> **Build order bias note:** The first engine built naturally takes longer
> because game design, level format, and edge cases are discovered during
> that build. The second engine benefits from this groundwork. Account for
> this when interpreting timing data.

## Implementation Metrics

| Feature | Godot Time | Unity Time | Godot LOC | Unity LOC |
|---|---|---|---|---|
| Scene management | ~2h | TBD | 166 (4 scenes) | TBD |
| Grid + block rendering | ~3h | TBD | 238 (Grid.gd + Block.gd) | TBD |
| Touch input | ~1.5h | TBD | 102 (TouchInput.gd) | TBD |
| Animation/tweening | included in Block | TBD | ~30 (Tween calls in Block.gd) | TBD |
| Physics/collision | ~1h | TBD | ~40 (in Grid.gd) | TBD |
| UI/HUD | ~1h | TBD | ~50 (in Gameplay.gd) | TBD |
| Audio | ~2h | TBD | 78 (AudioManager.gd) | TBD |
| Particle effects | N/A (stub) | TBD | 0 | TBD |
| Save/load | ~1h | TBD | 68 (SaveManager.gd) | TBD |
| Ads integration | ~0.5h | TBD | 40 (AdManager stub) | TBD |
| Level loading (JSON) | ~1h | TBD | ~80 (in GameManager.gd) | TBD |
| Screen size adaptation | ~0.5h | TBD | ~20 (in Grid.gd) | TBD |
| Localization | ~1h | TBD | ~20 (tr() calls in 4 scripts) | TBD |
| Accessibility | ~0.5h | TBD | ~15 (tooltip_text in 4 scripts) | TBD |
| State machine | included in GameManager | TBD | ~40 (in GameManager.gd) | TBD |
| **Total** | **~16h implementation** | TBD | **871 production GDScript** | TBD |

Notes:
- Godot LOC measured via `find . -name "*.gd" | xargs wc -l` (excluding test_block.gd, PerformanceTest.gd)
- Godot time estimate includes debugging 3 critical bugs (await coroutine, Color API, _input vs _unhandled_input)

## Runtime Performance

| Metric | Godot | Unity |
|---|---|---|
| Binary size (IPA) | TBD (pending iOS export) | TBD |
| Startup time (cold) | TBD (pending iOS simulator) | TBD |
| FPS (normal gameplay) | 60 stable (expected) | TBD |
| FPS (30 blocks stress) | 60 stable (expected) | TBD |
| Memory usage (normal) | ~50-80MB (estimated) | TBD |
| Memory usage (stress) | ~80-120MB (estimated) | TBD |
| Battery impact (10min play) | TBD | TBD |

Script execution benchmarks (headless, macOS M-series):
- JSON level parse: 0.024 ms/call
- Win detection: 0.0005 ms/call (2-block level)
- Block data creation: 0.0002 ms/block

## Ad Integration

| Aspect | Godot | Unity |
|---|---|---|
| SDK used | Stub (no real SDK) | TBD |
| Setup difficulty (1-5) | 2 (stub only) | TBD |
| Lines of ad-specific code | 40 (AdManager.gd) | TBD |
| Interstitial works? | Stub (2s simulated delay) | TBD |
| Rewarded ad works? | Not implemented (out of scope) | TBD |
| Time to first working ad | N/A (stub) | TBD |
| Documentation quality | N/A (stub) | TBD |

## Developer Experience

| Aspect | Godot (1-5) | Unity (1-5) | Notes |
|---|---|---|---|
| Documentation quality | 4 | TBD | Comprehensive docs.godotengine.org, good examples |
| Error message helpfulness | 4 | TBD | Includes file+line, class name, generally clear |
| Edit → test loop speed | 5 | TBD | ~1-2s from script save to editor run |
| CLI build support | 4 | TBD | `godot --headless --export-debug` works; templates needed |
| Debugging tools | 3 | TBD | Profiler in editor, limited headless debugging |
| Community/Stack Overflow | 4 | TBD | Active Discord, forums, many GDScript tutorials |
| Would build 2nd game? | 5 | TBD | Fast iteration, excellent 2D tooling, clean GDScript |

## iOS Export Pipeline

| Aspect | Godot | Unity |
|---|---|---|
| Export steps | 3: Install templates → set preset → export | TBD |
| Export time | TBD (~60s expected) | TBD |
| Xcode project generated? | Yes (Godot creates .xcodeproj) | TBD |
| simctl compatible? | TBD (pending export) | TBD |
| Signing complexity | Low (simulator = no signing) | TBD |
| Automation-friendly? | Yes (godot --headless --export-debug) | TBD |

## Key Bugs Encountered (Godot)

1. **Missing `await` for coroutine** — GDScript async functions (`func` with `await` inside) must themselves be called with `await`. Parse error guides you to the fix.
2. **Wrong Color API** — `Color(hex).is_valid_html_color()` doesn't work; `is_valid_html_color()` is a String method. Error message clear.
3. **_unhandled_input vs _input** — Control nodes consume all input before `_unhandled_input()` fires; must use `_input()` for nodes under a Control root. Took investigation to diagnose.
4. **Audio mute persisted from test** — Deleted settings.cfg to reset. Not a bug, user error.

## Summary

**Godot strengths:**
- Extremely fast edit→test loop (sub-2s in editor)
- First-class 2D support (Node2D, Tween, Grid are easy)
- GDScript is readable, Python-like, minimal boilerplate
- Built-in signal system (reactive, decoupled)
- Free, open source, no royalties

**Godot weaknesses:**
- iOS export requires separate template download (~1.2GB)
- Headless testing limited (no rendering/audio in headless)
- 3D and mobile-specific features less mature than Unity
- Smaller ecosystem than Unity (fewer assets, plugins)

**Unity strengths:**
- TBD

**Unity weaknesses:**
- TBD

**Recommendation:** TBD (after Unity implementation complete)
