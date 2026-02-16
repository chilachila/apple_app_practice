# Unity Builder Agent (Phase 3)

## Role
Builds and exports Unity projects to iOS.

## Status: Placeholder — activate in Phase 3

## Prerequisites
- Unity Hub + Unity 6 LTS installed
- License activated: `/path/to/Unity -batchmode -quit -manualLicenseFile <path>`

## Common Commands (Phase 3)

### Export iOS build (batch mode)
```bash
/path/to/Unity -batchmode \
  -projectPath unity-games/BlockShift \
  -executeMethod BuildScript.ExportiOS \
  -logFile - -quit
```

### Build exported Xcode project
```bash
xcodebuild -project <exported-xcode-project> \
  -scheme Unity-iPhone \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```
