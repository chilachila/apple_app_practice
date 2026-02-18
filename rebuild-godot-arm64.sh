#!/usr/bin/env bash
# rebuild-godot-arm64.sh
# Fixes the Godot 4.6 iOS simulator template bug:
#   ios-arm64_x86_64-simulator/libgodot.a is x86_64-only (arm64 slice missing)
# Rebuilds the arm64 slice from source and patches the template with lipo.
# ONE-TIME operation — only needs to be rerun when upgrading Godot versions.
#
# Usage: bash rebuild-godot-arm64.sh
# Time:  30-60 minutes (Godot compilation)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
GODOT_BIN="/opt/homebrew/bin/godot"
BUILD_DIR="/tmp/godot-source"
EXPORT_OUT="/tmp/BlockShift-patched"
ARTIFACTS="$REPO_ROOT/TestArtifacts/screenshots"

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
fail()    { echo -e "${RED}[FAIL]${NC}  $*"; exit 1; }

echo ""
echo "=================================================="
echo "  Godot arm64 iOS Simulator Template Patcher"
echo "=================================================="
echo ""

# ── Step 0: Preflight checks ────────────────────────────────────────────────

info "Checking Godot installation..."
[[ -f "$GODOT_BIN" ]] || fail "Godot not found at $GODOT_BIN"
GODOT_VERSION=$("$GODOT_BIN" --version 2>/dev/null | head -1 | cut -d'.' -f1-2 | tr -d ' ')
info "Godot version: $("$GODOT_BIN" --version 2>/dev/null | head -1)"

info "Checking Xcode..."
xcode-select -p &>/dev/null || fail "Xcode not found. Run: xcode-select --install"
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

info "Checking disk space..."
FREE_KB=$(df / | tail -1 | awk '{print $4}')
FREE_GB=$(echo "scale=1; $FREE_KB/1048576" | bc)
info "Free space: ${FREE_GB} GB"
(( FREE_KB > 10485760 )) || warn "Low disk space (${FREE_GB} GB). Build needs ~4 GB."

info "Checking template directory..."
TEMPLATE_DIR=$(ls -d ~/Library/Application\ Support/Godot/export_templates/*/ 2>/dev/null | head -1)
[[ -n "$TEMPLATE_DIR" ]] || fail "No Godot export templates found. Run: godot --headless --export-templates"
IOS_ZIP="${TEMPLATE_DIR}ios.zip"
[[ -f "$IOS_ZIP" ]] || fail "iOS template zip not found at: $IOS_ZIP"
success "Found template zip: $IOS_ZIP"

info "Verifying arm64 status in ios.zip..."
# Extract just the debug simulator .a to check architectures
mkdir -p /tmp/godot-template-check
unzip -p "$IOS_ZIP" \
    "libgodot.ios.debug.xcframework/ios-arm64_x86_64-simulator/libgodot.a" \
    > /tmp/godot-template-check/libgodot_sim.a 2>/dev/null

CURRENT_ARCHS=$(lipo -info /tmp/godot-template-check/libgodot_sim.a 2>&1)
info "Current template archs: $CURRENT_ARCHS"
if echo "$CURRENT_ARCHS" | grep -q "arm64"; then
    success "arm64 already present in template — no rebuild needed!"
    success "Skipping to export + test steps..."
    SKIP_BUILD=1
else
    warn "Confirmed bug: simulator template is x86_64-only. Proceeding with fix."
    SKIP_BUILD=0
fi

# ── Steps 1-4: Only needed if arm64 is missing ─────────────────────────────

if [[ "${SKIP_BUILD:-0}" == "0" ]]; then

echo ""
info "[1/6] Installing SCons (Godot build system)..."
if command -v scons &>/dev/null; then
    success "SCons already installed: $(scons --version 2>&1 | head -1)"
else
    brew install scons
    success "SCons installed."
fi

# ── Step 2: Clone Godot source ──────────────────────────────────────────────

echo ""
info "[2/6] Cloning Godot $GODOT_VERSION source (shallow clone ~200MB)..."
FULL_VERSION=$("$GODOT_BIN" --version 2>/dev/null | head -1 | awk '{print $1}')
GIT_TAG="${FULL_VERSION}.stable"

if [[ -d "$BUILD_DIR/.git" ]]; then
    warn "Source already exists at $BUILD_DIR — reusing."
else
    git clone --depth 1 \
        --branch "$GIT_TAG" \
        https://github.com/godotengine/godot.git \
        "$BUILD_DIR" \
        || git clone --depth 1 \
            --branch "4.6-stable" \
            https://github.com/godotengine/godot.git \
            "$BUILD_DIR"
fi
success "Source ready at $BUILD_DIR"

# ── Step 3: Build arm64 iOS simulator slice ─────────────────────────────────

echo ""
CPU_CORES=$(sysctl -n hw.logicalcpu)
info "[3/6] Building iOS simulator arm64 template using $CPU_CORES cores..."
info "      This takes 30-60 minutes. Go get coffee ☕"
echo ""

cd "$BUILD_DIR"

info "Building debug template..."
scons platform=ios target=template_debug arch=arm64 ios_simulator=yes \
    -j"$CPU_CORES" 2>&1 | grep -E "scons:|error:|warning:|Linking|Compiling.*\.cpp" | tail -5 || true

info "Building release template..."
scons platform=ios target=template_release arch=arm64 ios_simulator=yes \
    -j"$CPU_CORES" 2>&1 | grep -E "scons:|error:|warning:|Linking|Compiling.*\.cpp" | tail -5 || true

# Find the built .a files
DEBUG_A=$(find "$BUILD_DIR/bin" -name "libgodot.ios.template_debug*.a" | grep -v xcframework | head -1)
RELEASE_A=$(find "$BUILD_DIR/bin" -name "libgodot.ios.template_release*.a" | grep -v xcframework | head -1)

[[ -n "$DEBUG_A" ]]   || fail "Debug .a not found after build. Check $BUILD_DIR/bin/"
[[ -n "$RELEASE_A" ]] || fail "Release .a not found after build. Check $BUILD_DIR/bin/"

success "Debug:   $DEBUG_A"
success "Release: $RELEASE_A"

# ── Step 4: Patch templates with lipo ──────────────────────────────────────

echo ""
info "[4/6] Patching templates with lipo..."

# Backup originals
cp "$BROKEN_LIB" "${BROKEN_LIB}.bak.x86_64"
success "Backed up original to ${BROKEN_LIB}.bak.x86_64"

# Merge arm64 + x86_64 into fat binary (debug)
RELEASE_LIB="${TEMPLATE_DIR}ios/ios-arm64_x86_64-simulator/libgodot.a"
lipo -create "$DEBUG_A" "${BROKEN_LIB}.bak.x86_64" -output "$BROKEN_LIB"
success "Patched debug template."

# Patch release template if separate
RELEASE_TEMPLATE_LIB="${TEMPLATE_DIR}ios/ios-arm64_x86_64-simulator/libgodot.release.a"
if [[ -f "$RELEASE_TEMPLATE_LIB" ]]; then
    cp "$RELEASE_TEMPLATE_LIB" "${RELEASE_TEMPLATE_LIB}.bak.x86_64"
    lipo -create "$RELEASE_A" "${RELEASE_TEMPLATE_LIB}.bak.x86_64" -output "$RELEASE_TEMPLATE_LIB"
    success "Patched release template."
fi

info "Verifying patch..."
PATCHED_ARCHS=$(lipo -info "$BROKEN_LIB" 2>&1)
echo "  Patched archs: $PATCHED_ARCHS"
echo "$PATCHED_ARCHS" | grep -q "arm64" || fail "arm64 still missing after patch!"
success "Template now contains arm64 + x86_64."

fi  # end SKIP_BUILD

# ── Step 5: Re-export BlockShift ────────────────────────────────────────────

echo ""
info "[5/6] Re-exporting BlockShift with patched templates..."
mkdir -p "$EXPORT_OUT"

cd "$REPO_ROOT"
"$GODOT_BIN" --headless --path godot-games/BlockShift \
    --export-debug "iOS" "$EXPORT_OUT/BlockShift.xcodeproj" 2>&1 | tail -10

[[ -d "$EXPORT_OUT/BlockShift.xcodeproj" ]] || fail "Xcode project export failed."
success "Exported to $EXPORT_OUT"

# ── Step 6: Build + test on simulator ──────────────────────────────────────

echo ""
info "[6/6] Building and launching on iOS simulator..."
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
# Check if ANY runtimes exist
all_devs=[d for devs in data['devices'].values() for d in devs]
avail=[d for d in all_devs if d.get('isAvailable',False) and 'iPhone' in d.get('name','')]
if not avail:
    print('NO_RUNTIME', end='')
else:
    # Prefer iPhone 16 (non-Pro), fall back to any iPhone
    pref=[d for d in avail if 'iPhone 16' in d['name'] and 'Pro' not in d['name'] and 'Plus' not in d['name']]
    print((pref or avail)[0]['udid'], end='')
")
    [[ -n "$UDID" && "$UDID" != "NO_RUNTIME" ]] || fail "No available iPhone simulator found."
    xcrun simctl boot "$UDID"
    sleep 5
fi
info "Using simulator: $UDID"

cd "$EXPORT_OUT"
xcodebuild \
    -project BlockShift.xcodeproj \
    -scheme BlockShift \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination "id=$UDID" \
    -derivedDataPath DerivedData \
    CODE_SIGNING_ALLOWED=NO \
    build 2>&1 | grep -E "error:|warning:|BUILD SUCCEEDED|BUILD FAILED" | tail -10

APP=$(find DerivedData -name "BlockShift.app" -not -path "*/PlugIns/*" 2>/dev/null | head -1)
[[ -n "$APP" ]] || fail "Built .app not found in DerivedData."

BUNDLE_ID=$(defaults read "$APP/Info" CFBundleIdentifier 2>/dev/null || echo "com.apppractice.blockshift")
info "Bundle ID: $BUNDLE_ID"

xcrun simctl install "$UDID" "$APP"
xcrun simctl launch "$UDID" "$BUNDLE_ID"
sleep 4

SCREENSHOT="$ARTIFACTS/godot-ios-arm64-fixed.png"
xcrun simctl io "$UDID" screenshot "$SCREENSHOT"
success "Screenshot: $SCREENSHOT"

echo ""
echo "=================================================="
echo -e "  ${GREEN}SUCCESS — Godot arm64 template patched!${NC}"
echo "=================================================="
echo ""
echo "  Template: $BROKEN_LIB"
echo "  App:      $APP"
echo "  Proof:    $SCREENSHOT"
echo ""
