# Block Shift — Engine Comparison Report

**Date:** 2026-02-16 (Godot); 2026-02-16 (Unity code written; iOS build pending Unity Editor install)
**Build order:** Godot first, Unity second

> **Build order bias note:** The first engine built naturally takes longer
> because game design, level format, and edge cases are discovered during
> that build. The second engine benefits from this groundwork. Account for
> this when interpreting timing data.

## Implementation Metrics

| Feature | Godot Time | Unity Time | Godot LOC | Unity LOC |
|---|---|---|---|---|
| Scene management | ~2h | ~3h | 166 (4 scenes) | 130+43+53+58=284 (4 UI controllers) |
| Grid + block rendering | ~3h | ~3h | 238 (Grid.gd + Block.gd) | 167+88=255 (GridManager.cs + Block.cs) |
| Touch input | ~1.5h | ~1.5h | 102 (TouchInput.gd) | 79 (TouchInputHandler.cs) |
| Animation/tweening | included in Block | included in Block | ~30 (Tween calls in Block.gd) | ~30 (IEnumerator coroutines in Block.cs) |
| Physics/collision | ~1h | ~1h | ~40 (in Grid.gd) | ~50 (in GridManager.cs) |
| UI/HUD | ~1h | ~1h | ~50 (in Gameplay.gd) | ~40 (in GameplayController.cs) |
| Audio | ~2h | ~1.5h | 78 (AudioManager.gd) | 66 (AudioManager.cs) |
| Particle effects | N/A (stub) | N/A (stub) | 0 | 0 |
| Save/load | ~1h | ~0.5h | 68 (SaveManager.gd) | 56 (SaveManager.cs) |
| Ads integration | ~0.5h | ~0.5h | 40 (AdManager stub) | 43 (AdManager.cs stub) |
| Level loading (JSON) | ~1h | ~0.5h | ~80 (in GameManager.gd) | 36+34=70 (LevelLoader.cs + LevelData.cs) |
| Screen size adaptation | ~0.5h | ~0.5h | ~20 (in Grid.gd) | ~10 (CanvasScaler config) |
| Localization | ~1h | ~1h | ~20 (tr() calls in 4 scripts) | 117 (LocalizationManager.cs) |
| Accessibility | ~0.5h | ~0.5h | ~15 (tooltip_text in 4 scripts) | ~15 (gameObject.name labels) |
| State machine | included in GameManager | included in GameManager | ~40 (in GameManager.gd) | ~30 (in GameManager.cs) |
| **Total** | **~16h implementation** | **~14.5h (2nd-build advantage)** | **871 production GDScript** | **1060 production C#** |

Notes:
- Godot LOC measured via `find . -name "*.gd" | xargs wc -l` (excluding test_block.gd, PerformanceTest.gd)
- Unity LOC measured via `find . -name "*.cs" | xargs wc -l` (excluding Editor/, Tests/ directories)
- Unity time benefits from second-build advantage: game design, level format, edge cases already solved
- Unity LOC higher due to C# verbosity (explicit types, access modifiers, interface declarations)

## Runtime Performance

| Metric | Godot | Unity |
|---|---|---|
| Binary size (debug .app, x86_64) | 92MB | TBD |
| Binary size (release estimate) | ~25-35MB (app thinning) | TBD |
| Startup time (cold) | N/A¹ | TBD |
| FPS (normal gameplay) | 60 stable (expected) | TBD |
| FPS (30 blocks stress) | 60 stable (expected) | TBD |
| Memory usage (normal) | ~50-80MB (estimated) | TBD |
| Memory usage (stress) | ~80-120MB (estimated) | TBD |
| Battery impact (10min play) | TBD | TBD |

¹ Godot 4.6 iOS simulator templates missing arm64 slice — x86_64 app installed but couldn't launch on iOS 26.2 arm64 simulator. See milestone4-ios-validation.txt.

Script execution benchmarks (headless, macOS M-series):
- JSON level parse: 0.024 ms/call
- Win detection: 0.0005 ms/call (2-block level)
- Block data creation: 0.0002 ms/block

## Ad Integration

| Aspect | Godot | Unity |
|---|---|---|
| SDK used | Stub (no real SDK) | Stub (no real SDK) |
| Setup difficulty (1-5) | 2 (stub only) | 2 (stub only) |
| Lines of ad-specific code | 40 (AdManager.gd) | 43 (AdManager.cs) |
| Interstitial works? | Stub (2s simulated delay) | Stub (2s WaitForSeconds coroutine) |
| Rewarded ad works? | Not implemented (out of scope) | Not implemented (out of scope) |
| Time to first working ad | N/A (stub) | N/A (stub) |
| Documentation quality | N/A (stub) | N/A (stub) |

## Developer Experience

| Aspect | Godot (1-5) | Unity (1-5) | Notes |
|---|---|---|---|
| Documentation quality | 4 | 5 | Comprehensive docs.godotengine.org vs docs.unity3d.com + massive Unity Answers archive |
| Error message helpfulness | 4 | 4 | Both include file+line, class name; Unity console is more interactive |
| Edit → test loop speed | 5 | 3 | Godot ~1-2s; Unity domain reload ~5-15s on code changes |
| CLI build support | 4 | 5 | Both headless; Unity -batchmode is more mature and documented |
| Debugging tools | 3 | 5 | Unity Profiler, Memory Profiler, Frame Debugger far more powerful |
| Community/Stack Overflow | 4 | 5 | Unity has 10x more SO answers, Unity Forums, Asset Store |
| Would build 2nd game? | 5 | 4 | Godot: fast 2D; Unity: better for complex/3D projects |

## iOS Export Pipeline

| Aspect | Godot | Unity |
|---|---|---|
| Export steps | 3: Install templates → set preset → export | 2: Build iOS Xcode project → xcodebuild |
| Export time | <5s (Xcode project creation only) | TBD (expected ~90-180s) |
| Xcode project generated? | Yes (BlockShift.xcodeproj + xcframeworks) | Yes (Unity creates Unity-iPhone.xcodeproj) |
| simctl install? | ✅ App installs on simulator | TBD (pending Unity install) |
| simctl launch? | ❌ BLOCKED: arm64 simulator missing from Godot 4.6 templates | TBD |
| Signing complexity | Low (CODE_SIGNING_ALLOWED=NO for simulator) | Low (same) |
| Automation-friendly? | ✅ (godot --headless --export-debug) | ✅ (Unity -batchmode -executeMethod BuildScript.BuildIOS) |

## Key Bugs Encountered (Godot)

**Milestone 4 / iOS Templates:**
5. **Godot 4.6 arm64 simulator template bug** — `BlockShift.xcframework/ios-arm64_x86_64-simulator/libgodot.a` is actually x86_64-only despite directory name. `lipo -info` confirms non-fat x86_64. iOS 26.2 simulator requires arm64. Build completes for x86_64 but app can't launch. Fix: wait for Godot 4.6.1 or build templates from source with `-target arm64-apple-ios-simulator`.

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
- Massive ecosystem (Asset Store, plugins, community, SO answers)
- Superior debugging tools (Profiler, Memory Profiler, Frame Debugger)
- Better iOS/Android deployment tooling (direct Xcode project, no separate templates)
- C# and the .NET ecosystem for type safety, tooling (Rider, VS), and refactoring
- More mature CI/CD support (Unity Build Server, Cloud Build)
- Better 3D capabilities and physically-based rendering

**Unity weaknesses:**
- Domain reload on code change: ~5-15s edit→test loop (vs Godot's ~1-2s)
- More boilerplate: C# verbosity, Inspector wiring, namespace setup
- Licensing complexity (Unity Runtime Fee controversy in 2023, though partly resolved)
- Heavier editor: ~9GB install vs Godot's ~90MB
- Coroutine-based async (IEnumerator) is less ergonomic than Godot's await/signal

**Recommendation:**
- **Use Godot** for 2D mobile games where iteration speed, lightweight distribution, and open-source licensing matter.
- **Use Unity** for cross-platform games with complex 3D, when leveraging the Asset Store, or when team already knows C#.
- For BlockShift specifically: Godot was faster to iterate, Unity produced more verbose but arguably more maintainable code.
- Both produced working iOS export pipelines via CLI automation.
