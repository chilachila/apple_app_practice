# Apple App Practice — Project Setup Design

**Date:** 2026-02-15
**Status:** Approved
**Approach:** Sequential Validation (Swift Apps → Godot → Unity)

---

## Overview

A multi-project development environment for building iOS apps and mobile games, controlled entirely from Claude terminal. Three independent projects share automation scripts and a common testing infrastructure.

| Project | Engine | Language | Purpose |
|---|---|---|---|
| **Swift Apps** | Xcode + SwiftUI | Swift | AI-powered apps, Apple-native |
| **Godot Games** | Godot Engine | GDScript | Mobile games + Apple AI bridging exploration |
| **Unity Games** | Unity Editor | C# | 3D mobile games, ads, cross-platform |

**Key decisions:**
- iOS 18 minimum deployment target; iOS 26 (Foundation Models) as enhancement
- SPM only for Swift dependencies — no CocoaPods
- xcodebuild + xcrun simctl + XCUITest + optional Fastlane for automation
- Agent teams for parallel development within each project
- Block Shift puzzle game built in both Godot and Unity for direct comparison

---

## 1. Top-Level Project Structure

```
apple_app_practice/
├── README.md                             ← Project overview, setup instructions
├── plans/                                ← Design docs & plans (persisted)
│   └── 2026-02-15/
│       └── project-setup-design.md       ← This document
├── simulator_config.json                 ← Shared device matrix config
├── scripts/                              ← Shared automation scripts
│   ├── run.sh                            ← Build + launch simulator
│   ├── test.sh                           ← Run tests + collect artifacts
│   ├── collect_artifacts.sh              ← Log/screenshot/video collection
│   └── validate_devices.sh              ← Verify simulator config
├── TestArtifacts/                        ← Unified output (gitignored)
│
├── .claude/
│   └── agents/
│       ├── swift-builder.md              ← Builds + runs Swift targets
│       ├── test-runner.md                ← Runs tests + collects artifacts
│       ├── simulator-controller.md       ← Manages simulators + captures
│       ├── godot-builder.md              ← Builds + exports Godot project (future)
│       └── unity-builder.md              ← Builds + exports Unity project (future)
│
├── ios-apps/                             ← Xcode workspace (Section 2)
├── godot-games/                          ← Godot projects (Section 3)
├── unity-games/                          ← Unity projects (Section 3)
│
└── games-shared/                         ← Shared spec for engine comparison
    ├── levels/
    │   ├── level_001.json
    │   ├── level_002.json
    │   └── level_003.json
    ├── art-spec.md                       ← Color palette, block sizes, grid style
    ├── audio-spec.md                     ← Sound requirements, format specs
    ├── feature-checklist.md              ← Single source of truth — both engines measured against this
    └── comparison-report-template.md     ← Fill in after building both
```

**Notes:**
- `TestArtifacts/` is gitignored — ephemeral output only
- `godot-builder.md` and `unity-builder.md` are placeholders for when those projects are active
- `games-shared/` ensures both engine implementations build the same game to the same spec
- `feature-checklist.md` is the single source of truth — both engines are measured against the spec, not against each other

---

## 2. Swift Apps — Xcode Workspace

### 2.1 Workspace Structure

```
ios-apps/
├── MyWorkspace.xcworkspace
├── Apps/
│   └── AIChat/                           ← Minimal AI chat app (validation target)
│       └── AIChat.xcodeproj
├── Packages/
│   ├── CoreAI/                           ← AI routing + inference (Section 2.2)
│   ├── NativeGameKit/                    ← Apple game frameworks (Section 2.3)
│   ├── CoreUI/                           ← Shared UI components, themes
│   ├── CoreLogging/                      ← Centralized os_log (Section 2.4)
│   └── AdManager/                        ← Ad SDK wrappers (skeleton, future)
├── UITests/
│   └── AIChatUITests/                    ← XCUITest automation
└── docs/
    └── apple-native-games-roadmap.md     ← Future SpriteKit/SceneKit/RealityKit plan
```

### 2.2 CoreAI Package

The AI backbone. Routes requests to the best available provider based on device capabilities and OS version.

```
CoreAI/
├── Package.swift
└── Sources/
    ├── Protocols/
    │   └── AIProvider.swift              ← THE contract — define this first
    ├── AIRouter.swift                    ← Routes to best available provider
    ├── Providers/
    │   ├── FoundationModelProvider.swift  ← Apple's ~3B model (iOS 26+ only)
    │   ├── MLXProvider.swift              ← mlx-swift, primary local engine
    │   └── CloudProvider.swift            ← API fallback, user-consented
    ├── Models/
    │   ├── AIRequest.swift
    │   ├── AIResponse.swift
    │   └── AIError.swift
    └── ModelManager/
        ├── ModelDownloader.swift          ← Download + verify models
        ├── ModelRegistry.swift            ← Track available local models
        └── DeviceCapability.swift         ← Check RAM, recommend model size (1B/3B/7B)
```

**AIProvider protocol — the critical-path contract:**

```swift
public protocol AIProvider {
    var isAvailable: Bool { get async }
    var providerName: String { get }
    func generate(_ request: AIRequest) async throws -> AIResponse
}
```

Every provider implements this. AIRouter only talks to `AIProvider`. This interface enables parallel agent work — the ui-agent codes against AIRouter without knowing provider internals.

**AIRouter routing logic:**

```swift
public class AIRouter {
    func process(_ request: AIRequest) async throws -> AIResponse {
        // iOS 26+: Foundation Models (free, instant, no model loading)
        if #available(iOS 26, *) {
            if request.complexity == .simple,
               FoundationModelService.isAvailable {
                return try await foundationModel.process(request)
            }
        }

        // iOS 18+: mlx-swift (user controls model, data stays on device)
        if localLLM.isAvailable {
            return try await localLLM.process(request)
        }

        // Cloud: user-consented only
        if request.allowsCloud, userSettings.cloudEnabled {
            return try await cloudAI.process(request)
        }

        throw AIError.noAvailableProvider
    }
}
```

**DeviceCapability** checks available memory and recommends which model size to use. Critical for AIRouter to make good decisions across devices from iPhone SE to iPad Pro.

**SPM dependency pinning — always explicit versions:**

```swift
// Do this
.package(url: "https://github.com/ml-explore/mlx-swift", from: "0.18.0")

// Never this
.package(url: "...", branch: "main")
```

### 2.3 NativeGameKit Package

> **Note:** This package is explicitly a placeholder pending the game engine decision. If the Godot/Unity comparison proves one of those engines is the clear winner for all game development, NativeGameKit may never be fully implemented. Minimal cost to keep as a skeleton with a roadmap doc.

```
NativeGameKit/
├── Package.swift
└── Sources/
    ├── SpriteKitHelpers.swift            ← Minimal wrappers (placeholder)
    ├── SceneKitHelpers.swift             ← Minimal wrappers (placeholder)
    └── RealityKitHelpers.swift           ← Minimal wrappers (placeholder)
```

The roadmap doc (`docs/apple-native-games-roadmap.md`) captures the case for Apple-native games: full access to CoreAI/mlx-swift, no engine licensing, tighter platform integration. Decision deferred until after the Godot/Unity comparison.

### 2.4 CoreLogging Package

Centralized logging with clear tool ownership:

| Tool | Job | When |
|---|---|---|
| **os_log** (CoreLogging) | What happened and why | Always — structured app logging |
| **XCUITest screenshots** | What the user saw | Automated test runs |
| **xcrun simctl** | Quick visual capture | Ad-hoc debugging |

```swift
// CoreLogging/Sources/AppLog.swift
import os

public enum AppLog {
    public static let ai = Logger(subsystem: "com.yourapp.coreai", category: "ai")
    public static let network = Logger(subsystem: "com.yourapp.coreai", category: "network")
    public static let ui = Logger(subsystem: "com.yourapp.ui", category: "general")
    public static let ads = Logger(subsystem: "com.yourapp.ads", category: "lifecycle")
}
```

**Log levels used intentionally:** `.debug` for detailed tracing (stripped from release), `.info` for normal operations, `.error` for failures.

**Unified artifact location:**

```
TestArtifacts/
├── logs/
│   └── 2026-02-15_ai-router.log        (exported from os_log)
├── screenshots/
│   ├── automated/                        (from XCUITest result bundles)
│   └── manual/                           (from simctl)
├── recordings/
│   └── manual/                           (from simctl recordVideo)
├── crashes/                              (from DiagnosticReports)
└── results/
    └── TestResults.xcresult              (full xcodebuild test output)
```

### 2.5 Agent Team Workflow

| Agent | Owns | Blocked by | Can start |
|---|---|---|---|
| **core-ai-agent** | CoreAI — protocol, router, providers, ModelManager | Nothing | Immediately |
| **ui-agent** | AIChat app + CoreUI — views, navigation, theming | Needs `AIProvider` protocol defined (not implemented) | After ~10 min |
| **infra-agent** | CoreLogging, build scripts, simulator config, test harness | Nothing | Immediately |
| **test-agent** | UITests, artifact collection | Needs app to compile (can write test skeletons in parallel) | Skeletons immediately |

**Critical path:** core-ai-agent defines the `AIProvider` protocol first (~10 min of work), then all agents proceed fully in parallel. Actual provider implementations can come later.

---

## 3. Block Shift — Puzzle Game (Godot & Unity)

### 3.1 Game Concept

A sliding block puzzle where you rearrange colored blocks on a grid to match a target pattern. Simple to understand, complex enough to exercise every essential engine subsystem.

### 3.2 Feature Coverage Table

Both Godot and Unity implementations must cover every feature listed in `games-shared/feature-checklist.md`:

| Engine Feature | How Block Shift Uses It |
|---|---|
| **Scene management** | Title screen → Level select → Gameplay → Win screen |
| **2D rendering** | Grid, colored blocks, background |
| **Touch input** | Swipe/tap to move blocks |
| **Animation/tweening** | Blocks slide smoothly between grid positions |
| **Physics/collision** | Blocks can't overlap, grid boundary enforcement |
| **UI/HUD** | Move counter, timer, level number, pause menu |
| **Audio** | Block slide SFX, win jingle, background music |
| **Particle effects** | Sparkle effect on puzzle completion |
| **Save/load** | Persist level progress + best scores locally |
| **Ads integration** | Interstitial between levels, rewarded ad for hints (**both engines**) |
| **Multiple levels** | JSON/resource-based level definitions (tests asset loading) |
| **Screen size adaptation** | Grid scales correctly across iPhone SE → iPad Pro |
| **Localization** | Level names, UI strings — tests each engine's i18n system |
| **Accessibility** | VoiceOver for block positions — tests platform accessibility APIs |
| **State machine** | Block states (idle, sliding, locked) — tests animation/logic state management |
| **Performance profiling** | 100+ blocks on screen stress test — tests each engine's profiler tools |

**Note on ads:** Both engines must attempt ad integration. The difficulty difference IS part of the comparison — that's valuable data.

### 3.3 Shared Level Format

```json
{
  "schema_version": 1,
  "id": 1,
  "grid_size": [4, 4],
  "blocks": [
    {"id": "a", "color": "#FF6B6B", "position": [0, 0]},
    {"id": "b", "color": "#4ECDC4", "position": [1, 0]},
    {"id": "c", "color": "#45B7D1", "position": [2, 1]}
  ],
  "target": [
    {"id": "a", "position": [2, 2]},
    {"id": "b", "position": [1, 1]},
    {"id": "c", "position": [0, 0]}
  ],
  "par_moves": 12,
  "time_limit_seconds": null
}
```

`schema_version` field is mandatory — format will evolve during development.

### 3.4 Shared Comparison Spec

```
games-shared/
├── levels/                               ← Identical level data for both engines
│   ├── level_001.json
│   ├── level_002.json
│   └── level_003.json
├── art-spec.md                           ← Color palette, block sizes, grid style
├── audio-spec.md                         ← Sound requirements, format specs
├── feature-checklist.md                  ← Single source of truth for both engines
└── comparison-report-template.md         ← Fill in after building both
```

**Comparison report captures:**

| Category | Metrics |
|---|---|
| **Implementation** | Time per feature, lines of code, binary size |
| **Runtime** | FPS, memory usage, startup time |
| **Ad integration** | SDK setup difficulty, ad display reliability |
| **Developer experience** | Documentation quality, error message helpfulness, edit → test loop speed, "would you build a second game in this engine?" |
| **Build order bias** | Which engine was built first (noted for fairness — see Section 5) |

Developer experience often matters more than technical metrics when choosing an engine to live with long-term.

### 3.5 Project Structure

```
godot-games/
└── BlockShift/
    ├── project.godot
    ├── scenes/
    │   ├── TitleScreen.tscn
    │   ├── LevelSelect.tscn
    │   ├── Gameplay.tscn
    │   └── WinScreen.tscn
    ├── scripts/
    ├── assets/
    ├── export_presets.cfg                ← iOS export configuration
    └── docs/
        └── apple-ai-bridging.md         ← Research: GDExtension → Swift bridging

unity-games/
└── BlockShift/
    ├── Assets/
    │   ├── Scenes/
    │   ├── Scripts/
    │   ├── Prefabs/
    │   └── Resources/
    ├── Packages/
    ├── ProjectSettings/
    └── docs/
        └── ad-integration.md
```

---

## 4. Build Automation & Testing Pipeline

### 4.1 Prerequisites

**Xcode (required):**
- Xcode 16+ installed via App Store or xcode-select
- Command Line Tools: `xcode-select --install`

**Godot (required for game phase):**
- Godot 4.x installed
- Export templates must be pre-installed before first iOS export:
  ```bash
  # One-time setup — must match your Godot version exactly
  /path/to/godot --headless --install-export-templates
  ```
  Without this, the first `--export-release` call fails with a cryptic error.

**Unity (required for game phase):**
- Unity Hub + Unity 6 (LTS) installed
- **License activation required on the build machine.** Even Unity Personal needs activation. Run this before any batch mode builds:
  ```bash
  /path/to/Unity -batchmode -quit -manualLicenseFile <path>
  # or interactive activation via Unity Hub
  ```
  This blocks for an hour if forgotten.

**Optional:**
- Fastlane: `brew install fastlane` (for advanced CI/CD workflows later)

### 4.2 Simulator Configuration

Single config file at workspace root, shared by all three projects:

```json
{
  "devices": {
    "defaults": {
      "AIChat": "iPhone SE (3rd generation)",
      "BlockShift-Godot": "iPhone 16",
      "BlockShift-Unity": "iPhone 16"
    },
    "matrix": {
      "small": "iPhone SE (3rd generation)",
      "standard": "iPhone 16",
      "large": "iPhone 16 Pro Max",
      "tablet": "iPad Pro 13-inch (M4)"
    }
  },
  "os_version": "18.2"
}
```

**Default devices are the most constrained target per app** — catches the most bugs. Override for premium experience testing.

### 4.3 CLI Commands

```bash
# ── Swift Apps ──
# Build specific app
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16' build

# Install and launch in simulator
xcrun simctl boot <udid>
xcrun simctl install booted AIChat.app
xcrun simctl launch booted com.yourapp.aichat

# Run UI tests with result bundle
xcodebuild test \
  -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChatUITests \
  -destination 'platform=iOS Simulator,name=iPhone SE (3rd generation)' \
  -resultBundlePath ./TestArtifacts/results

# Stream app logs (filtered)
xcrun simctl spawn booted log stream \
  --predicate 'subsystem BEGINSWITH "com.yourapp"' \
  --level debug

# ── Godot ──
# Export iOS build (headless)
/path/to/godot --headless --export-release "iOS" \
  godot-games/BlockShift/build/BlockShift.ipa

# ── Unity ──
# Export iOS build (batch mode)
/path/to/Unity -batchmode \
  -projectPath unity-games/BlockShift \
  -executeMethod BuildScript.ExportiOS \
  -logFile - -quit

# ── Shared: Simulator management ──
./scripts/run.sh AIChat                    # Default device
./scripts/run.sh AIChat --device tablet    # Override
./scripts/run.sh AIChat --matrix           # All devices

# ── Shared: Artifact collection ──
./scripts/collect_artifacts.sh             # Logs + screenshots + crash logs

# ── Ad-hoc captures ──
xcrun simctl io booted screenshot ~/Desktop/debug_$(date +%s).png
xcrun simctl io booted recordVideo --codec h264 ~/Desktop/debug.mp4

# ── Crash log collection ──
find ~/Library/Logs/DiagnosticReports -name "*.ips" -newer /tmp/test_start
```

### 4.4 Automation Scripts

All scripts live in `scripts/` at the workspace root and are shared across projects.

**run.sh** — Build and launch any target in simulator. Reads `simulator_config.json` for device defaults and matrix. Supports `--device <key>` override and `--matrix` for full device sweep. Includes runtime validation (checks that configured devices actually exist).

**test.sh** — Run test suites and collect results. Wraps xcodebuild test with result bundle output to `TestArtifacts/`.

**collect_artifacts.sh** — Grabs recent os_log output, takes a screenshot of current state, checks for crash logs. Saves everything to timestamped directory under `TestArtifacts/`.

**validate_devices.sh** — Validates all devices in `simulator_config.json` exist in the local simulator runtime. Warns about missing devices before they cause cryptic build failures.

---

## 5. Validation Order (Approach A: Sequential)

### Phase ordering note

Phases are numbered for sequencing, **not preference**. Godot is built before Unity because the Swift infrastructure (Phase 1) produces shared automation scripts that both game phases reuse — there is no implied preference for either engine.

**Build order bias acknowledgment:** Whichever game engine is built first will naturally take longer because you are also learning the game design, refining the shared level format, and discovering edge cases. The second engine benefits from all of that groundwork. The comparison report (`games-shared/comparison-report-template.md`) must note which engine was built first and account for this asymmetry when interpreting timing data.

### Phase 1: Swift Apps

Build the AI chat app to validate the entire Apple-native infrastructure:
- Workspace + SPM packages compile and build from CLI
- AIRouter routes to available provider (mlx-swift on device, cloud fallback)
- Simulator automation scripts work (boot, install, launch, capture)
- Logging pipeline works (os_log → stream → artifact collection)
- XCUITest runs and captures screenshots
- Agent team workflow validates parallel development

**Success criteria:** Claude can build the app, launch it in simulator, run UI tests, and collect artifacts — all from terminal commands.

### Phase 2: Godot — Block Shift

Build the Block Shift puzzle game in Godot to validate Godot's iOS pipeline:
- Godot project creates and exports to iOS
- Exported app installs and runs in simulator via simctl
- Ad SDK integrates and displays
- Shared automation scripts work (run.sh, collect_artifacts.sh)
- Document Apple AI bridging feasibility (GDExtension → Swift)
- Record all comparison data

**Success criteria:** Game implements all features in `games-shared/feature-checklist.md`, builds and runs through the same CLI workflow, comparison data collected in `games-shared/comparison-report-template.md`.

### Phase 3: Unity — Block Shift

Build the same Block Shift puzzle game in Unity to validate Unity's iOS pipeline:
- Unity project creates and exports Xcode project
- Exported app builds and runs in simulator
- Ad SDK integrates and displays
- Shared automation scripts work
- Record all comparison data

**Success criteria:** All features in `games-shared/feature-checklist.md` implemented, same CLI workflow, comparison data collected. Direct comparison with Godot results using the filled-in report templates side by side.

### Phase 4: Comparison & Decision

Fill in `games-shared/comparison-report-template.md` with data from both implementations. Compare side by side: implementation metrics, runtime performance, ad integration, developer experience, and build order bias. Make the game engine decision based on real data, not assumptions.

---

## Appendix A: iOS AI/ML Stack Reference

### Available on iOS 18 (deployment target)

| Framework | Purpose |
|---|---|
| Core ML | Model runtime: CPU, GPU, Neural Engine. Stateful models, SDPA, MLTensor |
| mlx-swift | Local LLM inference, Apple Silicon optimized (not OS-version locked) |
| Metal / MPS Graph | Low-level GPU compute for custom ML ops |
| Create ML | On-device training, personalization, fine-tuning |
| Vision | Image classification, OCR, object detection, pose estimation |
| Natural Language | Tokenization, NER, sentiment, embeddings |
| Speech | On-device transcription |
| Sound Analysis | Sound classification |
| Apple Intelligence (18.1+) | Writing Tools, Image Playground, Genmoji (system-level) |

### Added in iOS 26 (enhancement layer)

| Feature | Impact |
|---|---|
| Foundation Models framework | Free built-in ~3B model, zero setup |
| @Generable macro | Structured output directly into Swift structs |
| Native tool calling | LLM calls app functions automatically |

### AIRouter Strategy

- iOS 26 users: Foundation Models → mlx-swift → cloud
- iOS 18 users: mlx-swift → cloud
- All users get on-device privacy. Nobody is left without AI features.

---

## Appendix B: Practical Adoption Order

| When | What | Why |
|---|---|---|
| Day 1 | os_log in CoreLogging package | Trace AI routing decisions from the start |
| Day 1 | simctl screenshot | Quick visual verification while building UI |
| Day 1 | AIProvider protocol | Unblocks all agents for parallel work |
| First test suite | XCUITest + XCTAttachment | Automated proof that features work |
| First flaky test | simctl recordVideo | Video reveals timing issues screenshots miss |
| First crash | Crash log collection | Memory issues from LLM loading are inevitable |
| Game phase | Godot/Unity export scripts | Extend automation to game engines |
