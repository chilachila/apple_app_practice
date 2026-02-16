#!/bin/bash
set -euo pipefail

CONFIG_FILE="./simulator_config.json"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

APP_NAME="${1:?Usage: run.sh <AppName> [--device <key>] [--matrix]}"
shift

# Parse arguments
DEVICE_KEY=""
MATRIX=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --device) DEVICE_KEY="$2"; shift 2 ;;
        --matrix) MATRIX=true; shift ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

get_device_name() {
    local key="$1"
    # Check matrix names first
    local device
    device=$(jq -r ".devices.matrix[\"$key\"] // empty" "$CONFIG_FILE")
    if [ -z "$device" ]; then
        device="$key"
    fi
    echo "$device"
}

get_default_device() {
    jq -r ".devices.defaults[\"$APP_NAME\"] // \"iPhone 16\"" "$CONFIG_FILE"
}

find_simulator() {
    local device_name="$1"
    local udid
    udid=$(xcrun simctl list devices available -j | \
        jq -r ".devices[] | .[] | select(.name==\"$device_name\") | .udid" | head -1)
    echo "$udid"
}

boot_and_run() {
    local device_name="$1"
    echo "=== Target device: $device_name ==="

    local udid
    udid=$(find_simulator "$device_name")

    if [ -z "$udid" ]; then
        echo "ERROR: Device '$device_name' not found. Available devices:"
        xcrun simctl list devices available | grep -E "iPhone|iPad"
        exit 1
    fi

    echo "Booting simulator: $device_name ($udid)"
    xcrun simctl boot "$udid" 2>/dev/null || true

    # Open Simulator.app to see the device
    open -a Simulator

    echo "Building $APP_NAME..."
    xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
        -scheme "$APP_NAME" \
        -destination "platform=iOS Simulator,id=$udid" \
        build 2>&1 | tail -5

    # Find the built .app
    local app_path
    app_path=$(find ~/Library/Developer/Xcode/DerivedData -name "$APP_NAME.app" \
        -path "*/Build/Products/Debug-iphonesimulator/*" -maxdepth 5 2>/dev/null | head -1)

    if [ -z "$app_path" ]; then
        echo "ERROR: Could not find built .app file"
        exit 1
    fi

    echo "Installing $APP_NAME..."
    xcrun simctl install "$udid" "$app_path"

    # Get bundle ID from Info.plist
    local bundle_id
    bundle_id=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$app_path/Info.plist" 2>/dev/null || echo "com.applepractice.$(echo "$APP_NAME" | tr '[:upper:]' '[:lower:]')")

    echo "Launching $APP_NAME ($bundle_id)..."
    xcrun simctl launch "$udid" "$bundle_id"

    echo "=== $APP_NAME running on $device_name ==="
}

if [ "$MATRIX" = true ]; then
    for key in $(jq -r '.devices.matrix | keys[]' "$CONFIG_FILE"); do
        device=$(jq -r ".devices.matrix[\"$key\"]" "$CONFIG_FILE")
        boot_and_run "$device"
    done
elif [ -n "$DEVICE_KEY" ]; then
    device=$(get_device_name "$DEVICE_KEY")
    boot_and_run "$device"
else
    device=$(get_default_device)
    boot_and_run "$device"
fi
