#!/bin/bash
set -euo pipefail

TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
ARTIFACT_DIR="./TestArtifacts/${TIMESTAMP}"
mkdir -p "$ARTIFACT_DIR"/{logs,screenshots/manual,recordings,crashes}

echo "=== Collecting artifacts to: $ARTIFACT_DIR ==="

# 1. Grab recent app logs
echo "Collecting logs..."
xcrun simctl spawn booted log show \
    --predicate 'subsystem BEGINSWITH "com.applepractice"' \
    --last 10m > "$ARTIFACT_DIR/logs/app.log" 2>/dev/null || echo "No logs found"

# 2. Screenshot current state
echo "Taking screenshot..."
xcrun simctl io booted screenshot "$ARTIFACT_DIR/screenshots/manual/final_state.png" 2>/dev/null || echo "No booted simulator"

# 3. Check for crash logs
echo "Checking for crash logs..."
CRASH_DIR="$HOME/Library/Logs/DiagnosticReports"
if [ -d "$CRASH_DIR" ]; then
    find "$CRASH_DIR" -name "*.ips" -newer /tmp/test_start_marker 2>/dev/null | while read -r crash; do
        cp "$crash" "$ARTIFACT_DIR/crashes/" 2>/dev/null || true
    done
fi

# Count what we collected
LOG_LINES=$(wc -l < "$ARTIFACT_DIR/logs/app.log" 2>/dev/null || echo 0)
SCREENSHOTS=$(find "$ARTIFACT_DIR/screenshots" -name "*.png" 2>/dev/null | wc -l)
CRASHES=$(find "$ARTIFACT_DIR/crashes" -name "*.ips" 2>/dev/null | wc -l)

echo "=== Artifacts collected ==="
echo "  Logs: $LOG_LINES lines"
echo "  Screenshots: $SCREENSHOTS"
echo "  Crash logs: $CRASHES"
echo "  Location: $ARTIFACT_DIR"
