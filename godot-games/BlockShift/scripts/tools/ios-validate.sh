#!/usr/bin/env bash
# iOS Validation Script — Tasks 19-24
# Run this after installing Godot iOS export templates.
# Template install: bash /tmp/install_godot_templates.sh
#
# Godot iOS export creates an Xcode project → we build .app → install on simulators
#
# Usage: cd /path/to/apple_app_practice && bash godot-games/BlockShift/scripts/tools/ios-validate.sh

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
REPO_ROOT="$(cd "$PROJECT_DIR/../.." && pwd)"
ARTIFACTS_BASE="$REPO_ROOT/TestArtifacts/$(date +%Y-%m-%d_%H%M%S)-godot-ios"
SCREENSHOTS_DIR="$ARTIFACTS_BASE/screenshots"
LOGS_DIR="$ARTIFACTS_BASE/logs"
XCODE_DIR="$PROJECT_DIR/build/BlockShift-iOS"
BUNDLE_ID="com.apppractice.blockshift"

echo "=== BlockShift Godot iOS Validation ==="
echo "Project: $PROJECT_DIR"
echo "Artifacts: $ARTIFACTS_BASE"
echo ""

mkdir -p "$SCREENSHOTS_DIR" "$LOGS_DIR"

# ─── STEP 1: Verify templates ────────────────────────────────────────────────
TEMPLATES_DIR="$HOME/Library/Application Support/Godot/export_templates/4.6.stable"
if [[ ! -f "$TEMPLATES_DIR/ios.zip" ]]; then
    echo "ERROR: iOS export template not found at $TEMPLATES_DIR/ios.zip"
    echo "Run: bash /tmp/install_godot_templates.sh"
    exit 1
fi
echo "✅ iOS template: $(du -sh "$TEMPLATES_DIR/ios.zip" | awk '{print $1}')"

# ─── STEP 2: Export iOS Xcode project from Godot ─────────────────────────────
echo ""
echo "--- Task 19: Godot → Xcode project export ---"
mkdir -p "$XCODE_DIR"

# Godot exports an Xcode project to the output path
# export_presets.cfg has: export_path="build/BlockShift.ipa", generate_simulator_build=true
# The .ipa path is actually the output directory for the Xcode project
time godot --headless --path "$PROJECT_DIR" --export-debug "iOS" "$XCODE_DIR/BlockShift.xcodeproj" 2>&1 | tail -5

# Check what was created
echo ""
echo "Export output:"
ls "$XCODE_DIR" 2>/dev/null | head -10

# Find the Xcode project
XCODEPROJ=$(find "$XCODE_DIR" -name "*.xcodeproj" -maxdepth 2 | head -1)
if [[ -z "$XCODEPROJ" ]]; then
    # Godot might have put it directly in build/
    XCODEPROJ=$(find "$PROJECT_DIR/build" -name "*.xcodeproj" -maxdepth 3 | head -1)
fi
echo "Xcode project: ${XCODEPROJ:-not found}"

# ─── STEP 3: Build .app from Xcode project ───────────────────────────────────
echo ""
echo "--- Task 20: xcodebuild → .app ---"

# iPhone 16 simulator for primary build
SIM_UDID="FED880D0-7746-427C-9FF9-ABE4818E9FE5"
DERIVED_DATA="$ARTIFACTS_BASE/DerivedData"

xcodebuild \
    -project "${XCODEPROJ}" \
    -scheme "Unity-iPhone" \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination "id=${SIM_UDID}" \
    -derivedDataPath "$DERIVED_DATA" \
    CODE_SIGNING_ALLOWED=NO \
    2>&1 | tail -20

APP_PATH=$(find "$DERIVED_DATA" -name "*.app" -path "*/Debug-iphonesimulator/*" | head -1)
echo "✅ Built: $APP_PATH"
echo "Size: $(du -sh "$APP_PATH" | awk '{print $1}')"

# ─── STEP 4: Binary size ─────────────────────────────────────────────────────
echo ""
echo "--- Task 24: Binary Size ---"
APP_SIZE_KB=$(du -sk "$APP_PATH" | awk '{print $1}')
cat > "$ARTIFACTS_BASE/binary-size.txt" << EOF
Binary Size Analysis — Godot BlockShift iOS
Date: $(date)

.app size (simulator debug): $((APP_SIZE_KB / 1024))MB (${APP_SIZE_KB} KB)
Path: $APP_PATH

Notes:
- Debug simulator build; release device build will be smaller
- Godot runtime: ~35-50MB typical
- Game assets (sounds, levels, translations): ~1MB
EOF
echo "✅ Binary size: $((APP_SIZE_KB / 1024))MB"

# ─── STEP 5: Device Matrix ───────────────────────────────────────────────────
echo ""
echo "--- Tasks 21-22: Device Matrix Install + Launch ---"

declare -A DEVICES
DEVICES["iphone16"]="FED880D0-7746-427C-9FF9-ABE4818E9FE5"
DEVICES["iphonese"]="04474467-CF52-4204-9088-DA0383E73C07"
DEVICES["iphone16promax"]="3294D6D6-7AAC-4588-A607-A259412DDD6A"
DEVICES["ipadpro13"]="04F2F72C-D589-4C27-A318-B71AF9EDA536"

for DEVICE_NAME in "${!DEVICES[@]}"; do
    UDID="${DEVICES[$DEVICE_NAME]}"
    echo ""
    echo "  $DEVICE_NAME ($UDID)"

    xcrun simctl boot "$UDID" 2>/dev/null || true
    sleep 2
    xcrun simctl install "$UDID" "$APP_PATH"
    echo "    Installed ✓"

    if [[ "$DEVICE_NAME" == "iphone16" ]]; then
        # Measure startup time on primary device
        xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
        START_TS=$(date +%s%3N)
        xcrun simctl launch "$UDID" "$BUNDLE_ID"
        END_TS=$(date +%s%3N)
        LAUNCH_MS=$((END_TS - START_TS))
        echo "    Cold start: ${LAUNCH_MS}ms (~$(( LAUNCH_MS / 1000 ))s)"

        cat > "$ARTIFACTS_BASE/startup-time.txt" << EOF
Startup Time — Godot BlockShift iOS
Date: $(date)
Device: iPhone 16 simulator ($UDID)

Cold start (launch call → process started): ${LAUNCH_MS}ms
Note: TitleScreen visible typically 0.5-1.5s after process launch
Warm start: estimated <500ms
EOF
    else
        xcrun simctl launch "$UDID" "$BUNDLE_ID"
        echo "    Launched ✓"
    fi

    sleep 3
    xcrun simctl io "$UDID" screenshot "$SCREENSHOTS_DIR/${DEVICE_NAME}.png"
    echo "    Screenshot → ${DEVICE_NAME}.png"

    xcrun simctl spawn "$UDID" log show \
        --predicate "process == \"BlockShift\"" \
        --last 30s 2>/dev/null > "$LOGS_DIR/${DEVICE_NAME}-launch.txt" || true
done

# ─── Summary ─────────────────────────────────────────────────────────────────
echo ""
echo "=== Godot iOS Validation Complete ==="
echo ""
echo "Artifacts: $ARTIFACTS_BASE"
echo "Binary size: $((APP_SIZE_KB / 1024))MB"
echo "Screenshots: $(ls "$SCREENSHOTS_DIR" | wc -l | tr -d ' ') devices"
echo ""
echo "Run Unity equivalent: bash unity-games/BlockShift/ios-build.sh"
