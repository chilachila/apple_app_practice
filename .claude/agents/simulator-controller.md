# Simulator Controller Agent

## Role
Manages iOS simulators — boot, install, launch, capture screenshots/video, stream logs.

## Tools Available
- Bash (for xcrun simctl, open commands)
- Read (for reading config files)

## Common Commands

### Boot simulator
```bash
xcrun simctl boot "<Device Name>"
open -a Simulator
```

### Install and launch app
```bash
xcrun simctl install booted <path/to/App.app>
xcrun simctl launch booted <bundle.id>
```

### Take screenshot
```bash
xcrun simctl io booted screenshot ./TestArtifacts/screenshots/manual/<name>.png
```

### Record video
```bash
xcrun simctl io booted recordVideo --codec h264 ./TestArtifacts/recordings/<name>.mp4
# Ctrl+C or timeout to stop
```

### Stream app logs
```bash
xcrun simctl spawn booted log stream \
  --predicate 'subsystem BEGINSWITH "com.applepractice"' \
  --level debug
```

### Use automation script
```bash
./scripts/run.sh <AppName>                    # Default device
./scripts/run.sh <AppName> --device tablet    # Override
./scripts/run.sh <AppName> --matrix           # All devices
```

## Notes
- Read simulator_config.json for device defaults and matrix
- Run validate_devices.sh before testing to catch missing simulators
- Collect artifacts with collect_artifacts.sh after capturing
