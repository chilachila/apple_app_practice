# Godot Builder Agent (Phase 2)

## Role
Builds and exports Godot projects to iOS.

## Status: Placeholder — activate in Phase 2

## Prerequisites
- Godot 4.x installed
- Export templates installed: `/path/to/godot --headless --install-export-templates`

## Common Commands (Phase 2)

### Export iOS build
```bash
/path/to/godot --headless --export-release "iOS" \
  godot-games/BlockShift/build/BlockShift.ipa
```

### Run in simulator
```bash
# After export, install the .app in simulator
xcrun simctl install booted <exported-app-path>
xcrun simctl launch booted <bundle-id>
```
