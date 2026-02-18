#!/usr/bin/env bash
# BlockShift Unity Setup Script
# Requires: Unity 6 LTS (6000.0.67f1) installed via Unity Hub
# Run once after cloning: bash setup.sh

set -uo pipefail

PROJECT_PATH="$(cd "$(dirname "$0")" && pwd)"
UNITY_VERSION="6000.0.67f1"
UNITY_PATH="/Applications/Unity/Hub/Editor/${UNITY_VERSION}/Unity.app/Contents/MacOS/Unity"

if [[ ! -f "$UNITY_PATH" ]]; then
    echo "ERROR: Unity ${UNITY_VERSION} not found at ${UNITY_PATH}"
    echo "Install via: unity-hub -- --headless install --version ${UNITY_VERSION} --module ios"
    exit 1
fi

echo "=== BlockShift Unity Setup ==="
echo "Unity: $UNITY_PATH"
echo "Project: $PROJECT_PATH"
echo ""

# Check license before doing anything
LICENSE_LOG="/tmp/unity-license-check.log"
"$UNITY_PATH" -batchmode -nographics -quit -logFile "$LICENSE_LOG" 2>/dev/null || true
if grep -q "No valid Unity Editor license" "$LICENSE_LOG" 2>/dev/null; then
    echo ""
    echo "ERROR: No valid Unity license found."
    echo ""
    echo "  To activate a free Personal license:"
    echo "  1. Open Unity Hub"
    echo "  2. Preferences → Licenses → Add → Get a free Personal license"
    echo ""
    echo "  Then re-run this script."
    exit 1
fi

# Step 1: Open project once to let Unity import and create Library/
# NOTE: -nographics crashes on first launch in Unity 6 due to UPM server
# spawn failure (NSInvalidArgumentException: task not launched).
# Workaround: open with GUI (no -nographics), wait for Library/ to populate,
# then kill Unity and continue with batch mode for the remaining steps.
echo "[1/3] Importing project assets (first open, GUI mode required)..."
if [[ -f "$PROJECT_PATH/Library/PackageManager/packages-db.json" ]]; then
    echo "Library already initialized — skipping GUI import."
else
    echo "Launching Unity in GUI mode for first-time import..."
    echo "(Unity window will open. It will be closed automatically once import is done.)"
    "$UNITY_PATH" \
        -projectPath "$PROJECT_PATH" \
        -logFile "${PROJECT_PATH}/setup-import.log" &
    UNITY_PID=$!

    echo -n "Waiting for Package Manager to initialize"
    TIMEOUT=300  # 5 minutes
    ELAPSED=0
    while [[ ! -f "$PROJECT_PATH/Library/PackageManager/packages-db.json" ]]; do
        if (( ELAPSED >= TIMEOUT )); then
            kill "$UNITY_PID" 2>/dev/null || true
            echo ""
            echo "ERROR: Timed out waiting for Unity import after ${TIMEOUT}s."
            echo "Check log: ${PROJECT_PATH}/setup-import.log"
            exit 1
        fi
        sleep 5; echo -n "."; (( ELAPSED += 5 ))
    done
    echo ""

    # Give Unity a few more seconds to finish writing all assets
    sleep 10

    echo "Import complete — closing Unity..."
    kill "$UNITY_PID" 2>/dev/null || true
    wait "$UNITY_PID" 2>/dev/null || true
fi
echo "Import complete. Log: setup-import.log"

# Step 2: Create all 4 scenes via SceneCreator
echo "[2/3] Creating scenes..."
"$UNITY_PATH" \
    -projectPath "$PROJECT_PATH" \
    -batchmode \
    -nographics \
    -executeMethod SceneCreator.CreateAllScenes \
    -logFile "${PROJECT_PATH}/setup-scenes.log" \
    -quit
echo "Scenes created. Log: setup-scenes.log"

# Step 3: Configure iOS build target
echo "[3/3] Configuring iOS build target..."
"$UNITY_PATH" \
    -projectPath "$PROJECT_PATH" \
    -batchmode \
    -nographics \
    -buildTarget iOS \
    -logFile "${PROJECT_PATH}/setup-target.log" \
    -quit
echo "iOS target configured. Log: setup-target.log"

echo ""
echo "=== Setup complete! ==="
echo "Next: bash ios-build.sh"
