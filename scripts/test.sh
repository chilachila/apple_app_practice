#!/bin/bash
set -euo pipefail

CONFIG_FILE="./simulator_config.json"
APP_NAME="${1:?Usage: test.sh <AppName> [--device <key>]}"
shift

DEVICE_KEY=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --device) DEVICE_KEY="$2"; shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

if [ -n "$DEVICE_KEY" ]; then
    DEVICE=$(jq -r ".devices.matrix[\"$DEVICE_KEY\"] // \"$DEVICE_KEY\"" "$CONFIG_FILE")
else
    DEVICE=$(jq -r ".devices.defaults[\"$APP_NAME\"] // \"iPhone 16\"" "$CONFIG_FILE")
fi

TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
RESULT_PATH="./TestArtifacts/results/${APP_NAME}_${TIMESTAMP}"
mkdir -p "$(dirname "$RESULT_PATH")"

echo "=== Running tests for $APP_NAME on $DEVICE ==="

TEST_SCHEME="${APP_NAME}UITests"

xcodebuild test \
    -workspace ios-apps/MyWorkspace.xcworkspace \
    -scheme "$TEST_SCHEME" \
    -destination "platform=iOS Simulator,name=$DEVICE" \
    -resultBundlePath "$RESULT_PATH" \
    2>&1 | tee "./TestArtifacts/results/${APP_NAME}_${TIMESTAMP}.log" | tail -30

echo "=== Test results saved to: $RESULT_PATH ==="
