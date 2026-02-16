#!/bin/bash
set -euo pipefail

CONFIG_FILE="./simulator_config.json"

echo "=== Validating simulator device configuration ==="

AVAILABLE=$(xcrun simctl list devices available -j)
ERRORS=0

# Check all default devices
echo ""
echo "Default devices:"
for app in $(jq -r '.devices.defaults | keys[]' "$CONFIG_FILE"); do
    device=$(jq -r ".devices.defaults[\"$app\"]" "$CONFIG_FILE")
    if echo "$AVAILABLE" | jq -e ".devices[] | .[] | select(.name==\"$device\")" > /dev/null 2>&1; then
        echo "  ✓ $app → $device"
    else
        echo "  ✗ $app → $device (NOT FOUND)"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check all matrix devices
echo ""
echo "Matrix devices:"
for key in $(jq -r '.devices.matrix | keys[]' "$CONFIG_FILE"); do
    device=$(jq -r ".devices.matrix[\"$key\"]" "$CONFIG_FILE")
    if echo "$AVAILABLE" | jq -e ".devices[] | .[] | select(.name==\"$device\")" > /dev/null 2>&1; then
        echo "  ✓ $key → $device"
    else
        echo "  ✗ $key → $device (NOT FOUND)"
        ERRORS=$((ERRORS + 1))
    fi
done

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "=== All devices validated ✓ ==="
else
    echo "=== $ERRORS device(s) not found ==="
    echo "Install missing simulators: Xcode → Settings → Platforms → +"
    exit 1
fi
