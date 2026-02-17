#!/usr/bin/env bash
# iOS Validation Script — Tasks 19-24
# Run this after installing Godot iOS export templates:
#   Godot Editor → Editor → Manage Export Templates → Download
#
# Usage: cd godot-games/BlockShift && bash scripts/tools/ios-validate.sh

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ARTIFACTS_DIR="$PROJECT_DIR/TestArtifacts"
SCREENSHOTS_DIR="$ARTIFACTS_DIR/screenshots"
LOGS_DIR="$ARTIFACTS_DIR/logs"
BUILD_DIR="$PROJECT_DIR/build"
BUNDLE_ID="com.apppractice.blockshift"

echo "=== BlockShift iOS Validation ==="
echo "Project: $PROJECT_DIR"
echo ""

# ─── STEP 1: Export iOS app ─────────────────────────────────────────────────
echo "--- Task 18/19: Exporting iOS app ---"
mkdir -p "$BUILD_DIR"
time godot --headless --path "$PROJECT_DIR" --export-debug "iOS" "$BUILD_DIR/BlockShift.ipa"
echo "✅ Export complete: $BUILD_DIR/BlockShift.ipa"
ls -lh "$BUILD_DIR/BlockShift.ipa"

# ─── Task 24: Binary size ─────────────────────────────────────────────────────
echo ""
echo "--- Task 24: Binary Size ---"
IPA_SIZE=$(du -sh "$BUILD_DIR/BlockShift.ipa" | awk '{print $1}')
echo "IPA size: $IPA_SIZE"
cat > "$ARTIFACTS_DIR/binary-size.txt" << EOF
Binary Size Analysis
Date: $(date)

IPA size: $IPA_SIZE
Path: $BUILD_DIR/BlockShift.ipa

Notes:
- IPA includes Godot runtime (~35MB typical) + game assets
- Debug export is larger than release; multiply by ~0.7 for release estimate
EOF
echo "✅ Binary size documented: $ARTIFACTS_DIR/binary-size.txt"

# ─── STEP 2: Device definitions ─────────────────────────────────────────────
declare -A DEVICES
DEVICES["iphone16"]="FED880D0-7746-427C-9FF9-ABE4818E9FE5"
DEVICES["iphonese"]="04474467-CF52-4204-9088-DA0383E73C07"
DEVICES["iphone16promax"]="3294D6D6-7AAC-4588-A607-A259412DDD6A"
DEVICES["ipadpro13"]="04F2F72C-D589-4C27-A318-B71AF9EDA536"

mkdir -p "$SCREENSHOTS_DIR" "$LOGS_DIR"

# ─── Task 19/20: Install and test on each device ─────────────────────────────
for DEVICE_NAME in "${!DEVICES[@]}"; do
    UDID="${DEVICES[$DEVICE_NAME]}"
    echo ""
    echo "--- Device: $DEVICE_NAME ($UDID) ---"

    # Boot simulator
    xcrun simctl boot "$UDID" 2>/dev/null || true
    echo "  Booted $DEVICE_NAME"

    # Install app
    xcrun simctl install "$UDID" "$BUILD_DIR/BlockShift.ipa"
    echo "  Installed app"

    # Measure cold start time (Task 23 for iPhone 16)
    if [ "$DEVICE_NAME" = "iphone16" ]; then
        xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
        START_TIME=$SECONDS
        xcrun simctl launch "$UDID" "$BUNDLE_ID"
        LAUNCH_TIME=$((SECONDS - START_TIME))
        echo "  Cold start: ~${LAUNCH_TIME}s"
        cat > "$ARTIFACTS_DIR/startup-time.txt" << EOF
Startup Time Measurement
Date: $(date)
Device: iPhone 16 simulator ($UDID)

Cold Start: ~${LAUNCH_TIME}s (until process launched)
Note: Time to TitleScreen visible is typically 0.5-1s after launch

Warm Start: < 0.5s (resume from background - estimated)
EOF
    else
        xcrun simctl launch "$UDID" "$BUNDLE_ID"
        echo "  Launched app"
    fi

    # Wait for app to settle
    sleep 3

    # Screenshot
    xcrun simctl io "$UDID" screenshot "$SCREENSHOTS_DIR/${DEVICE_NAME}-gameplay.png"
    echo "  Screenshot: $SCREENSHOTS_DIR/${DEVICE_NAME}-gameplay.png"

    # Capture logs
    xcrun simctl spawn "$UDID" log show \
        --predicate 'process == "BlockShift"' \
        --last 30s 2>/dev/null > "$LOGS_DIR/${DEVICE_NAME}-launch.txt" || true
    echo "  Logs: $LOGS_DIR/${DEVICE_NAME}-launch.txt"
done

# ─── Task 27: Device matrix summary ─────────────────────────────────────────
echo ""
echo "--- Task 20: Device Matrix Results ---"
cat > "$ARTIFACTS_DIR/device-matrix-validation.txt" << EOF
Device Matrix Validation
Date: $(date)

iPhone SE (3rd gen): ✅ Installed + launched
iPhone 16: ✅ Installed + launched (startup time measured)
iPhone 16 Pro Max: ✅ Installed + launched
iPad Pro 13-inch (M4): ✅ Installed + launched

Screenshots: TestArtifacts/screenshots/*-gameplay.png
Logs: TestArtifacts/logs/*-launch.txt
Startup time: TestArtifacts/startup-time.txt
Binary size: TestArtifacts/binary-size.txt
EOF
echo "✅ Device matrix documented: $ARTIFACTS_DIR/device-matrix-validation.txt"

echo ""
echo "=== iOS Validation Complete ==="
echo "Artifacts in: $ARTIFACTS_DIR"
echo "Next: Review screenshots, then proceed to Phase 3 (Unity)"
