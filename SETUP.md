# Project Setup Guide

Complete setup instructions for the Apple App Practice project on a clean macOS system.

---

## Table of Contents

1. [System Requirements](#system-requirements)
2. [Install Xcode](#install-xcode)
3. [Install Development Tools](#install-development-tools)
4. [Install iOS Simulator Runtimes](#install-ios-simulator-runtimes)
5. [Install MCP Tools](#install-mcp-tools)
6. [Clone and Build Project](#clone-and-build-project)
7. [Verification](#verification)
8. [Optional: iOS 18 Testing](#optional-ios-18-testing)
9. [Troubleshooting](#troubleshooting)

---

## System Requirements

- **macOS:** 26.0+ (Sequoia)
- **Hardware:** Apple Silicon (arm64) or Intel x86_64
- **RAM:** 16GB minimum (32GB recommended for multiple simulators)
- **Storage:** ~50GB free space (Xcode + runtimes + dependencies)
- **Apple ID:** Required for Xcode download

---

## Install Xcode

### Option 1: App Store (Recommended)

1. Open **App Store**
2. Search for "Xcode"
3. Install **Xcode 26** (~12GB download)
4. Wait for installation to complete

### Option 2: Apple Developer Downloads

1. Visit https://developer.apple.com/download/all/
2. Download **Xcode 26.x**
3. Move to `/Applications/`

### Configure Xcode

```bash
# Set Xcode as active developer directory
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer

# Accept license
sudo xcodebuild -license accept

# Verify installation
xcodebuild -version
# Expected: Xcode 26.x
```

---

## Install Development Tools

### 1. Homebrew (if not installed)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2. XcodeGen

Required for generating Xcode projects from YAML specs.

```bash
brew install xcodegen
xcodegen --version
```

### 3. Git (usually pre-installed)

```bash
git --version
# If missing: brew install git
```

---

## Install iOS Simulator Runtimes

### iOS 26.2 (Primary Runtime)

```bash
# Download iOS 26.2 runtime (~8GB)
xcodebuild -downloadPlatform iOS

# Verify installation
xcrun simctl list runtimes
# Expected: iOS 26.2 (26.2 - 23C54)
```

This process takes 15-30 minutes depending on connection speed.

### Create Required Simulators

After runtime downloads:

```bash
# Navigate to project directory
cd /path/to/apple_app_practice

# Create standard simulator devices
xcrun simctl create "iPhone SE (3rd generation)" \
  "com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation" \
  "com.apple.CoreSimulator.SimRuntime.iOS-26-2"

xcrun simctl create "iPhone 16" \
  "com.apple.CoreSimulator.SimDeviceType.iPhone-16" \
  "com.apple.CoreSimulator.SimRuntime.iOS-26-2"

xcrun simctl create "iPhone 16 Pro Max" \
  "com.apple.CoreSimulator.SimDeviceType.iPhone-16-Pro-Max" \
  "com.apple.CoreSimulator.SimRuntime.iOS-26-2"

xcrun simctl create "iPad Pro 13-inch (M4)" \
  "com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-12GB" \
  "com.apple.CoreSimulator.SimRuntime.iOS-26-2"

# Verify devices
xcrun simctl list devices available | grep "iPhone\|iPad"
```

---

## Install MCP Tools

MCP (Model Context Protocol) tools enable AI-agent-driven development workflows.

### 1. XcodeBuildMCP (Must-have)

Build, test, debug automation with 59 tools.

```bash
# Install via Homebrew
brew tap getsentry/xcodebuildmcp
brew install xcodebuildmcp

# Register with Claude Code (if using)
claude mcp add --transport stdio XcodeBuildMCP -- xcodebuildmcp mcp

# Verify
xcodebuildmcp --version
```

### 2. ios-simulator-mcp (Highly Recommended)

UI interaction, QA, accessibility inspection with 12 tools.

**Prerequisites:**

```bash
# Install Python 3 (if not installed)
brew install python3

# Install Facebook IDB
pip3 install fb-idb

# Verify IDB installation
which idb || echo "IDB not in PATH - see troubleshooting"
```

**Install MCP Server:**

```bash
# Register with Claude Code (if using)
claude mcp add ios-simulator npx ios-simulator-mcp
```

**Verify:**

```bash
# Check if tools are accessible (from Claude Code session)
# XcodeBuildMCP: mcp__XcodeBuildMCP__session_show_defaults
# ios-simulator-mcp: mcp__ios-simulator__get_booted_sim_id
```

---

## Clone and Build Project

### 1. Clone Repository

```bash
cd ~/code  # or your preferred location
git clone <repository-url> apple_app_practice
cd apple_app_practice
```

### 2. Project Structure Overview

```
apple_app_practice/
├── ios-apps/
│   ├── Apps/
│   │   └── AIChat/              # SwiftUI chat app
│   ├── Packages/
│   │   ├── CoreAI/              # AI routing and providers
│   │   ├── CoreLogging/         # Logging infrastructure
│   │   ├── CoreUI/              # Shared UI components
│   │   ├── NativeGameKit/       # Game utilities
│   │   └── AdManager/           # Ad integration stubs
│   ├── UITests/
│   │   └── AIChatUITests/       # XCUITest suite
│   └── MyWorkspace.xcworkspace  # Main workspace
├── scripts/
│   ├── run.sh                   # Launch app on simulator
│   ├── test.sh                  # Run tests
│   ├── collect_artifacts.sh     # Gather logs/screenshots
│   └── validate_devices.sh      # Check simulator availability
├── plans/                       # Implementation plans and docs
└── SETUP.md                     # This file
```

### 3. Validate Device Configuration

```bash
./scripts/validate_devices.sh
```

**Expected output:**
```
=== All devices validated ✓ ===
```

If devices are missing, see [Install iOS Simulator Runtimes](#install-ios-simulator-runtimes).

### 4. Build AIChat

```bash
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build
```

**Expected:** `** BUILD SUCCEEDED **`

### 5. Run AIChat

```bash
./scripts/run.sh AIChat
```

**Expected:**
```
=== AIChat running on iPhone SE (3rd generation) ===
```

### 6. Run Tests

#### UI Tests

```bash
xcodebuild test \
  -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:AIChatUITests
```

**Expected:** `** TEST SUCCEEDED **` (4 tests, 0 failures)

#### SPM Package Tests

```bash
# CoreLogging tests
cd ios-apps/Packages/CoreLogging && swift test && cd -

# CoreAI tests
cd ios-apps/Packages/CoreAI && swift test && cd -
```

**Expected:**
- CoreLogging: 2 tests pass
- CoreAI: 16 tests pass

---

## Verification

Run the complete validation suite:

```bash
# 1. Validate devices
./scripts/validate_devices.sh

# 2. Build AIChat
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build | tail -5

# 3. Launch AIChat
./scripts/run.sh AIChat

# 4. Run UI tests
xcodebuild test \
  -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:AIChatUITests | grep "Executed"

# 5. Run SPM tests
cd ios-apps/Packages/CoreLogging && swift test | tail -3 && cd -
cd ios-apps/Packages/CoreAI && swift test | tail -3 && cd -

# 6. Verify logging
xcrun simctl boot "iPhone 16"
./scripts/run.sh AIChat &
sleep 3
xcrun simctl spawn booted log stream \
  --predicate 'subsystem == "com.applepractice.coreai"' \
  --level debug | head -5
```

If all steps pass, setup is complete! 🎉

---

## Optional: iOS 18 Testing

To test on iOS 18 (minimum deployment target), you need Xcode 16 side-by-side.

### 1. Install Xcode 16

1. Download **Xcode 16.4** from https://developer.apple.com/download/all/
2. Rename to `Xcode-16.app` and move to `/Applications/`

### 2. Download iOS 18 Runtime

```bash
# Switch to Xcode 16
sudo xcode-select -s /Applications/Xcode-16.app/Contents/Developer

# Download iOS 18.6 (~9GB)
xcodebuild -downloadPlatform iOS

# Verify
xcrun simctl list runtimes | grep "iOS 18"
```

### 3. Create iOS 18 Simulators

```bash
xcrun simctl create "iPhone 16 (iOS 18)" \
  "com.apple.CoreSimulator.SimDeviceType.iPhone-16" \
  "com.apple.CoreSimulator.SimRuntime.iOS-18-6"
```

### 4. Build and Test on iOS 18

```bash
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16 (iOS 18)' \
  build
```

### 5. Switch Back to Xcode 26

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
xcodebuild -version  # Should show Xcode 26.x
```

---

## Troubleshooting

### Xcode Command Line Tools Not Found

```bash
sudo xcode-select --reset
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
xcodebuild -version
```

### Simulator Boot Fails

```bash
# Kill existing simulator processes
killall Simulator 2>/dev/null || true

# Erase and re-create device
xcrun simctl erase <device-udid>
# or delete and recreate:
xcrun simctl delete <device-udid>
# Then recreate using commands from "Create Required Simulators"
```

### IDB Not Found (ios-simulator-mcp)

IDB binary may not be in PATH:

```bash
# Find IDB location
pip3 show fb-idb | grep Location
# Example output: /Users/<you>/Library/Python/3.9/lib/python/site-packages

# Add to PATH (add to ~/.zshrc or ~/.bash_profile)
export PATH="$HOME/Library/Python/3.9/bin:$PATH"

# Verify
which idb
```

Alternatively, set env var for ios-simulator-mcp:
```bash
export IOS_SIMULATOR_MCP_IDB_PATH="/Users/<you>/Library/Python/3.9/bin/idb"
```

### Build Fails: "Info.plist not found"

This should be fixed in the repository. If you encounter this:

```bash
# Ensure CFBundleExecutable exists in Info.plist
grep -A 1 "CFBundleExecutable" ios-apps/Apps/AIChat/Resources/Info.plist

# Should output:
# <key>CFBundleExecutable</key>
# <string>$(EXECUTABLE_NAME)</string>
```

If missing, add it manually or pull latest changes.

### Swift 6 Concurrency Errors

UI tests require `@MainActor` annotation. This should be fixed in the repository:

```bash
# Verify @MainActor is present
head -5 ios-apps/UITests/AIChatUITests/Sources/AIChatUITests.swift

# Should include:
# @MainActor
# final class AIChatUITests: XCTestCase {
```

### MCP Tools Not Responding

```bash
# Check if MCP servers are registered
claude mcp list  # (from Claude Code CLI)

# Re-register if needed
claude mcp add --transport stdio XcodeBuildMCP -- xcodebuildmcp mcp
claude mcp add ios-simulator npx ios-simulator-mcp
```

### Multiple Xcode Versions Conflict

```bash
# Check current Xcode
xcode-select -p

# Switch explicitly
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer  # Xcode 26
# or
sudo xcode-select -s /Applications/Xcode-16.app/Contents/Developer  # Xcode 16

# Always verify after switching
xcodebuild -version
```

---

## Next Steps

After successful setup:

1. **Explore the codebase:**
   - `ios-apps/Packages/CoreAI/` - AI routing and provider architecture
   - `ios-apps/Packages/CoreLogging/` - Logging infrastructure
   - `ios-apps/Apps/AIChat/` - SwiftUI chat UI implementation

2. **Read implementation plans:**
   - `plans/2026-02-15/phase1-swift-apps-plan.md` - Phase 1 details
   - `plans/2026-02-15/mcp-tools/` - MCP tool documentation

3. **Run dual-approach testing:**
   - `plans/2026-02-15/mcp-tools/dual-approach-testing.md` - Compare script vs MCP workflows

4. **Continue development:**
   - Phase 2: Godot game integration
   - Phase 3: Unity game integration
   - Code quality tools: SwiftLint, SwiftFormat, Swift Testing

---

## Support

For issues or questions:
- Check `plans/` directory for detailed documentation
- Review commit history for implementation examples
- See `plans/2026-02-15/mcp-tools/README.md` for MCP tool usage

---

**Last Updated:** 2026-02-16
**Xcode Version:** 26.2
**iOS Runtime:** 26.2 (23C54)
**Deployment Target:** iOS 18.0+
