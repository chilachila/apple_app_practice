#!/usr/bin/env bash
# BlockShift Unity Setup Script
# Requires: Unity 6 LTS (6000.0.67f1) installed via Unity Hub
# Run once after cloning: bash setup.sh

set -euo pipefail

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

# Step 1: Open project once to let Unity import and create Library/
echo "[1/3] Importing project assets (first open)..."
"$UNITY_PATH" \
    -projectPath "$PROJECT_PATH" \
    -batchmode \
    -nographics \
    -logFile "${PROJECT_PATH}/setup-import.log" \
    -quit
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
