#!/usr/bin/env bash
# install-unity-and-build.sh
# Installs Unity Editor 6000.0.67f1 LTS via Unity Hub CLI (headless),
# then sets up the BlockShift project and builds it for iOS simulator.
#
# Usage: bash install-unity-and-build.sh
# Time:  20-40 min install + 10-30 min Unity build

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
UNITY_VERSION="6000.0.67f1"
HUB="/Applications/Unity Hub.app/Contents/MacOS/Unity Hub"
UNITY_PATH="/Applications/Unity/Hub/Editor/${UNITY_VERSION}/Unity.app/Contents/MacOS/Unity"
PROJECT_PATH="$REPO_ROOT/unity-games/BlockShift"
ARTIFACTS="$REPO_ROOT/TestArtifacts/screenshots"

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
fail()    { echo -e "${RED}[FAIL]${NC}  $*"; exit 1; }

echo ""
echo "=================================================="
echo "  Unity BlockShift — Install + Build for iOS"
echo "=================================================="
echo ""

# ── Step 0: Preflight ──────────────────────────────────────────────────────

info "Checking disk space..."
FREE_KB=$(df / | tail -1 | awk '{print $4}')
FREE_GB=$(echo "scale=1; $FREE_KB/1048576" | bc)
info "Free space: ${FREE_GB} GB"
if (( FREE_KB < 10485760 )); then
    warn "Low disk space (${FREE_GB} GB free). Unity needs ~9 GB."
    warn "Consider deleting: ~/Downloads/Xcode_16.4.xip (2.8GB) if Xcode is installed"
    read -p "Continue anyway? [y/N] " -n 1 -r; echo
    [[ $REPLY =~ ^[Yy]$ ]] || exit 1
fi

info "Checking Unity Hub..."
[[ -f "$HUB" ]] || fail "Unity Hub not found at '$HUB'. Install: brew install --cask unity-hub"
success "Unity Hub: $HUB"

info "Checking Xcode..."
xcode-select -p &>/dev/null || fail "Xcode not found."
success "Xcode: $(xcode-select -p)"

info "Checking iOS simulator runtime..."
_check_runtime() {
    xcrun simctl list devices -j 2>/dev/null | python3 -c "
import json,sys
data=json.load(sys.stdin)
avail=[d for devs in data['devices'].values() for d in devs if d.get('isAvailable',False)]
print('yes' if avail else 'no')" 2>/dev/null || echo "no"
}
if [[ "$(_check_runtime)" == "no" ]]; then
    LOCK="/tmp/ios-runtime-download.lock"
    PID_FILE="$LOCK/pid"

    # Clean up stale lock if owner process is no longer running
    if [[ -d "$LOCK" ]]; then
        LOCK_PID=$(cat "$PID_FILE" 2>/dev/null || echo "")
        if [[ -z "$LOCK_PID" ]] || ! kill -0 "$LOCK_PID" 2>/dev/null; then
            warn "Removing stale lock (owner PID ${LOCK_PID:-unknown} is gone)."
            rm -rf "$LOCK"
        fi
    fi

    if mkdir "$LOCK" 2>/dev/null; then
        # This script wins the lock — write PID and download
        echo $$ > "$PID_FILE"
        trap "rm -rf '$LOCK' 2>/dev/null; true" EXIT
        warn "No iOS simulator runtime found."
        info "Command: xcodebuild -downloadPlatform iOS"
        info "Downloading iOS simulator runtime (~5-8 GB). This may take 10-20 minutes..."
        xcodebuild -downloadPlatform iOS 2>&1 | grep -E "Download|Install|Complete|error:|Error" || true
        rm -rf "$LOCK"
    else
        # Another script is already downloading — wait for it
        LOCK_PID=$(cat "$PID_FILE" 2>/dev/null || echo "unknown")
        warn "iOS runtime download already in progress (PID $LOCK_PID is downloading)."
        info "Waiting for download to complete..."
        while [[ -d "$LOCK" ]]; do
            # Check if owner is still alive; break if stale
            LOCK_PID=$(cat "$PID_FILE" 2>/dev/null || echo "")
            if [[ -n "$LOCK_PID" ]] && ! kill -0 "$LOCK_PID" 2>/dev/null; then
                warn "Owner process died — assuming download failed. Retrying..."
                rm -rf "$LOCK"
                break
            fi
            sleep 5; echo -n "."
        done
        echo ""
    fi
    [[ "$(_check_runtime)" == "yes" ]] || fail "iOS runtime download failed. Try manually: Xcode → Settings → Platforms → iOS → Download"
    success "iOS simulator runtime installed."
else
    AVAIL_COUNT=$(xcrun simctl list devices -j 2>/dev/null | python3 -c "
import json,sys
data=json.load(sys.stdin)
avail=[d for devs in data['devices'].values() for d in devs if d.get('isAvailable',False)]
print(len(avail))" 2>/dev/null || echo "0")
    success "iOS simulator runtime present ($AVAIL_COUNT devices available)."
fi

# ── License check ─────────────────────────────────────────────────────────

_check_unity_license() {
    # Run Unity with a no-op command; exit code 0 = licensed, non-zero or
    # "No valid" in output = not licensed
    local log="/tmp/unity-license-check.log"
    "$UNITY_PATH" -batchmode -nographics -quit -logFile "$log" 2>/dev/null
    local rc=$?
    if grep -q "No valid Unity Editor license" "$log" 2>/dev/null; then
        echo "unlicensed"
    else
        echo "licensed"
    fi
}

info "Checking Unity license..."
LICENSE_STATUS=$(_check_unity_license)
if [[ "$LICENSE_STATUS" == "unlicensed" ]]; then
    warn "No valid Unity license found."
    echo ""
    echo -e "  ${YELLOW}Action required:${NC}"
    echo "  1. Unity Hub will now open automatically."
    echo "  2. Sign in (or create a free account at id.unity.com)."
    echo "  3. Go to Preferences → Licenses → Add → Get a free Personal license."
    echo "  4. Complete activation — this script will continue automatically."
    echo ""
    info "Opening Unity Hub..."
    open -a "Unity Hub"

    # Wait for license file to appear (Unity writes it after activation)
    LICENSE_FILE="$HOME/Library/Application Support/Unity/Unity_lic.ulf"
    info "Waiting for license activation (timeout: 5 min)..."
    TIMEOUT=300; ELAPSED=0
    while [[ ! -f "$LICENSE_FILE" ]]; do
        if (( ELAPSED >= TIMEOUT )); then
            fail "License activation timed out after ${TIMEOUT}s. Re-run this script after activating in Unity Hub."
        fi
        sleep 5; echo -n "."; (( ELAPSED += 5 ))
    done
    echo ""
    success "License file detected. Verifying..."
    sleep 3  # give Unity a moment to finish writing
    LICENSE_STATUS=$(_check_unity_license)
    [[ "$LICENSE_STATUS" == "licensed" ]] || fail "License still invalid after activation. Check Unity Hub → Preferences → Licenses."
    success "Unity license activated."
else
    success "Unity license valid."
fi

# ── Step 1: Install Unity Editor ──────────────────────────────────────────

echo ""
info "[1/5] Installing Unity $UNITY_VERSION via Unity Hub CLI..."

if [[ -f "$UNITY_PATH" ]]; then
    success "Unity $UNITY_VERSION already installed at $UNITY_PATH"
else
    # Set install location
    "$HUB" -- --headless install-path --set /Applications/Unity/Hub/Editor 2>&1 || true

    # Attempt headless install
    info "Starting headless install (this downloads ~4 GB)..."
    "$HUB" -- --headless install \
        --version "$UNITY_VERSION" \
        --module ios \
        --childModules 2>&1 &
    HUB_PID=$!

    # Show progress dots while waiting
    echo -n "    Installing"
    while kill -0 $HUB_PID 2>/dev/null; do
        echo -n "."
        sleep 10
    done
    echo ""
    wait $HUB_PID || true

    # Verify install succeeded
    if [[ ! -f "$UNITY_PATH" ]]; then
        # Try to find any installed Unity 6 version
        UNITY_PATH=$(ls -d /Applications/Unity/Hub/Editor/6*/Unity.app/Contents/MacOS/Unity 2>/dev/null | tail -1 || true)
        if [[ -z "$UNITY_PATH" ]]; then
            fail "Unity install failed. Please open Unity Hub manually and install Unity $UNITY_VERSION with iOS Build Support module."
        fi
        warn "Installed version differs from $UNITY_VERSION — using: $UNITY_PATH"
    fi
    success "Unity installed: $UNITY_PATH"
fi

UNITY_VER=$("$UNITY_PATH" -version 2>/dev/null | head -1)
info "Unity version: $UNITY_VER"

# ── Step 2: Run setup.sh (import + create scenes) ─────────────────────────

echo ""
info "[2/5] Running BlockShift setup (Unity project import + scene creation)..."
info "      First import can take 5-10 minutes..."

bash "$PROJECT_PATH/setup.sh" 2>&1

success "Setup complete."

# ── Step 4: Build for iOS ─────────────────────────────────────────────────

echo ""
info "[3/5] Building BlockShift for iOS simulator..."
info "      Unity build takes 10-20 minutes..."

bash "$PROJECT_PATH/ios-build.sh" 2>&1

# Find the built .app
APP=$(find "$PROJECT_PATH" -name "BlockShift.app" \
    -path "*/Debug-iphonesimulator/*" \
    -not -path "*/PlugIns/*" 2>/dev/null | \
    sort -t/ -k1 | tail -1)

[[ -n "$APP" ]] || fail "Built .app not found after ios-build.sh. Check logs in unity-games/BlockShift/*.log"
success "Built app: $APP"

# ── Step 5: Install + launch on simulator ─────────────────────────────────

echo ""
info "[4/5] Launching on iOS simulator..."
mkdir -p "$ARTIFACTS"

# Find or boot a simulator
UDID=$(xcrun simctl list devices booted -j 2>/dev/null | \
    python3 -c "import json,sys; d=[x for r in json.load(sys.stdin)['devices'].values() for x in r if x['state']=='Booted']; print(d[0]['udid'] if d else '')" 2>/dev/null || true)

if [[ -z "$UDID" ]]; then
    info "No booted simulator — looking for any available iPhone..."
    UDID=$(xcrun simctl list devices -j | \
        python3 -c "
import json,sys
data=json.load(sys.stdin)
all_devs=[d for devs in data['devices'].values() for d in devs]
avail=[d for d in all_devs if d.get('isAvailable',False) and 'iPhone' in d.get('name','')]
if not avail:
    print('NO_RUNTIME', end='')
else:
    pref=[d for d in avail if 'iPhone 16' in d['name'] and 'Pro' not in d['name'] and 'Plus' not in d['name']]
    print((pref or avail)[0]['udid'], end='')
")
    [[ -n "$UDID" && "$UDID" != "NO_RUNTIME" ]] || fail "No available iPhone simulator found."
    xcrun simctl boot "$UDID"
    sleep 5
fi
info "Using simulator: $UDID"

BUNDLE_ID=$(defaults read "$APP/Info" CFBundleIdentifier 2>/dev/null || echo "com.apppractice.blockshift")
info "Bundle ID: $BUNDLE_ID"

xcrun simctl install "$UDID" "$APP"
xcrun simctl launch "$UDID" "$BUNDLE_ID"
sleep 4

# Screenshot
info "[5/5] Capturing screenshot..."
SCREENSHOT="$ARTIFACTS/unity-ios-launch.png"
xcrun simctl io "$UDID" screenshot "$SCREENSHOT"
success "Screenshot: $SCREENSHOT"

# Binary size
APP_SIZE_KB=$(du -sk "$APP" | cut -f1)
echo ""
echo "=================================================="
echo -e "  ${GREEN}SUCCESS — Unity BlockShift built and running!${NC}"
echo "=================================================="
echo ""
echo "  Unity:    $UNITY_PATH"
echo "  App:      $APP"
echo "  Size:     ~$(( APP_SIZE_KB / 1024 )) MB"
echo "  Proof:    $SCREENSHOT"
echo ""
