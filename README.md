# Apple App Practice

Multi-project development environment for iOS apps and mobile games.

## Projects

| Project | Path | Engine | Status |
|---|---|---|---|
| Swift Apps | `ios-apps/` | Xcode + SwiftUI | Phase 1 — Active |
| Godot Games | `godot-games/` | Godot 4.x | Phase 2 — Planned |
| Unity Games | `unity-games/` | Unity 6 LTS | Phase 3 — Planned |

## Prerequisites

- macOS 26+
- Xcode 16+ (full install, not just Command Line Tools)
- iOS Simulator runtime: `xcodebuild -downloadPlatform iOS`
- XcodeGen: `brew install xcodegen`
- (Phase 2) Godot 4.x with export templates
- (Phase 3) Unity Hub + Unity 6 LTS with activated license

## Quick Start

```bash
# Build AIChat app
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat -destination 'platform=iOS Simulator,name=iPhone 16' build

# Launch in simulator
./scripts/run.sh AIChat

# Run tests
./scripts/test.sh AIChat

# Collect artifacts (logs, screenshots, crash logs)
./scripts/collect_artifacts.sh
```

## Architecture

See `plans/2026-02-15/project-setup-design.md` for full design document.
