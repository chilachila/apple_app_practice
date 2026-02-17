#!/usr/bin/env bash
# BlockShift iOS Build + Simulator Test Script
# Prerequisites: Unity setup.sh must have been run first
# Usage: bash ios-build.sh [device_udid]

set -euo pipefail

PROJECT_PATH="$(cd "$(dirname "$0")" && pwd)"
UNITY_VERSION="6000.0.67f1"
UNITY_PATH="/Applications/Unity/Hub/Editor/${UNITY_VERSION}/Unity.app/Contents/MacOS/Unity"
XCODE_PROJECT="${PROJECT_PATH}/build/BlockShift-iOS/Unity-iPhone.xcodeproj"
APP_NAME="BlockShift"
BUNDLE_ID="com.blockshift.game"
ARTIFACTS="${PROJECT_PATH}/../../TestArtifacts/$(date +%Y-%m-%d_%H%M%S)"

# Default: iPhone 16 simulator from device-matrix.json
DEFAULT_SIM_UDID="FED880D0-CDB3-4CF9-9D3C-C9B7C4CB0B1B"

SIM_UDID="${1:-$DEFAULT_SIM_UDID}"

mkdir -p "$ARTIFACTS"

echo "=== BlockShift iOS Build ==="
echo "Unity: $UNITY_PATH"
echo "Simulator: $SIM_UDID"
echo ""

# Step 1: Unity → Xcode project export
echo "[1/5] Exporting iOS Xcode project from Unity..."
"$UNITY_PATH" \
    -projectPath "$PROJECT_PATH" \
    -batchmode \
    -nographics \
    -executeMethod BuildScript.BuildIOS \
    -logFile "$ARTIFACTS/unity-build.log" \
    -quit
echo "Unity export complete."

# Step 2: xcodebuild → .app
echo "[2/5] Building .app from Xcode project..."
xcodebuild \
    -project "$XCODE_PROJECT" \
    -scheme "Unity-iPhone" \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination "id=${SIM_UDID}" \
    -derivedDataPath "$ARTIFACTS/DerivedData" \
    CODE_SIGNING_ALLOWED=NO \
    2>&1 | tail -20
echo "xcodebuild complete."

APP_PATH=$(find "$ARTIFACTS/DerivedData" -name "*.app" -path "*/Debug-iphonesimulator/*" | head -1)
echo "App: $APP_PATH"

# Step 3: Install on simulator
echo "[3/5] Installing on simulator ${SIM_UDID}..."
xcrun simctl boot "$SIM_UDID" 2>/dev/null || true
sleep 3
xcrun simctl install "$SIM_UDID" "$APP_PATH"

# Step 4: Launch and capture
echo "[4/5] Launching and capturing..."
xcrun simctl launch "$SIM_UDID" "$BUNDLE_ID" --console-pty 2>&1 | head -30 &
LAUNCH_PID=$!
sleep 5

xcrun simctl io "$SIM_UDID" screenshot "$ARTIFACTS/screenshot_launch.png"
echo "Screenshot saved: $ARTIFACTS/screenshot_launch.png"

kill $LAUNCH_PID 2>/dev/null || true

# Step 5: Binary size
echo "[5/5] Measuring binary size..."
APP_SIZE=$(du -sk "$APP_PATH" | cut -f1)
echo "Binary size: ${APP_SIZE} KB"
echo "binary_size_kb: $APP_SIZE" > "$ARTIFACTS/binary-size.txt"

# Startup time (measure launch to first frame via log)
# Real measurement requires instrument run or manual timer; approximate via log delta
echo "Note: startup time requires manual measurement via Xcode Instruments"

echo ""
echo "=== Build complete! ==="
echo "Artifacts: $ARTIFACTS"
echo "Binary size: ${APP_SIZE} KB (~$(( APP_SIZE / 1024 )) MB)"
