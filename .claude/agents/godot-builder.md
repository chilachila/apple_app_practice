# Godot Builder Agent (Phase 2)

## Role
Builds and exports Godot BlockShift project to iOS.

## Status: Active

## Prerequisites
- Godot 4.6 installed via Homebrew: `/opt/homebrew/bin/godot`
- Export templates: `godot --headless --install-export-templates` (one-time setup)
- Xcode with iOS simulator support

## Project Path
`godot-games/BlockShift/`

## Common Commands

### Validate project (headless, no GUI)
```bash
godot --headless --path godot-games/BlockShift --quit
```

### Export iOS build
```bash
godot --headless --path godot-games/BlockShift \
  --export-release "iOS" build/BlockShift.ipa
```

### Export simulator build
```bash
# export_presets.cfg has generate_simulator_build=true
godot --headless --path godot-games/BlockShift \
  --export-release "iOS" build/BlockShift.ipa
```

### Install and run in simulator
```bash
xcrun simctl install booted <exported-app-path>
xcrun simctl launch booted com.apppractice.blockshift
```

## Project Structure
```
BlockShift/
  project.godot           - Main config (autoloads, display, rendering)
  scenes/                 - .tscn scene files (TitleScreen, LevelSelect, Gameplay, WinScreen)
  scripts/                - GDScript files
    autoload/             - Singletons (GameManager, AudioManager, SaveManager)
    Block.gd              - Individual block node
    Grid.gd               - Grid management and win detection
    TouchInput.gd         - Touch/swipe input handling
  levels/                 - JSON level data (copied from games-shared/)
  assets/                 - Audio, fonts, translations
  export_presets.cfg      - iOS export configuration
  docs/                   - Apple AI bridging research
```

## Notes
- Bundle ID: `com.apppractice.blockshift`
- Min iOS version: 18.0
- Rendering: Mobile renderer with ETC2/ASTC compression
- Viewport: 390x844 (iPhone-sized), canvas_items stretch mode
- Translation CSV at `assets/translations.csv` needs editor import before use
