# ios-simulator-mcp — Detailed Reference

**Status:** Highly recommended. Install in Phase 1.
**GitHub:** https://github.com/joshuayoes/ios-simulator-mcp
**npm:** https://www.npmjs.com/package/ios-simulator-mcp
**Latest:** v1.5.2
**Author:** Joshua Yoes (Staff Engineer, Infinite Red)

---

## What It Does

MCP server for interacting with iOS simulators — focused on QA and UI validation. After your agent builds and launches an app, this tool lets it interact with the running app: tap buttons, verify UI elements, take screenshots, record video. Featured in Anthropic's Claude Code Best Practices article.

**Complementary to XcodeBuildMCP:** XcodeBuildMCP handles build/test/debug lifecycle. ios-simulator-mcp handles runtime UI interaction and QA.

---

## Installation

### Prerequisites
- macOS (required)
- Xcode with iOS simulators
- Node.js
- **Facebook IDB** (required dependency):
  ```bash
  brew install python
  pip3 install fb-idb
  # Verify: idb --version
  ```

### Claude Code (one-liner)
```bash
claude mcp add ios-simulator npx ios-simulator-mcp
```

### Claude Code (local dev)
```bash
git clone https://github.com/joshuayoes/ios-simulator-mcp.git
cd ios-simulator-mcp && npm install && npm run build
claude mcp add ios-simulator node /absolute/path/to/ios-simulator-mcp/build/index.js
```

### Environment Variables
| Variable | Purpose | Default |
|---|---|---|
| `IOS_SIMULATOR_MCP_FILTERED_TOOLS` | Comma-separated tool names to disable | All enabled |
| `IOS_SIMULATOR_MCP_DEFAULT_OUTPUT_DIR` | Screenshot/video output directory | `~/Downloads` |
| `IOS_SIMULATOR_MCP_IDB_PATH` | Custom path to IDB executable | `idb` (uses PATH) |

---

## Complete Tool List (12 tools)

| # | Tool | Description |
|---|------|-------------|
| 1 | `get_booted_sim_id` | Get currently booted simulator's UDID |
| 2 | `open_simulator` | Launch Simulator.app (v1.5.0+) |
| 3 | `ui_describe_all` | Accessibility info for entire screen |
| 4 | `ui_describe_point` | Accessibility element at specific x,y coordinates |
| 5 | `ui_tap` | Tap at coordinates with optional press duration (long-press) |
| 6 | `ui_type` | Input ASCII text into focused field |
| 7 | `ui_swipe` | Swipe gesture with customizable duration and delta |
| 8 | `ui_view` | Compressed screenshot (PNG → JPEG, smaller payload for LLM) (v1.4.0+) |
| 9 | `screenshot` | Formatted screenshot (png/tiff/bmp/gif/jpeg) with display+mask options |
| 10 | `record_video` | Record simulator video (h264 or hevc) |
| 11 | `install_app` | Deploy .app or .ipa to simulator (v1.5.0+) |
| 12 | `launch_app` | Start app by bundle ID (force-terminate, debug, console options) (v1.5.0+) |

---

## Security

### CVE-2025-52573 (Fixed in v1.3.3)

- **Severity:** Moderate (CVSS 6.0/10)
- **CWE:** CWE-78 (OS Command Injection)
- **Affected:** All versions before v1.3.3
- **Vector:** `ui_tap` and 7 other tools used `child_process.exec()` with string interpolation. Attackers could inject shell metacharacters via LLM prompt injection.
- **Fix:** Replaced `exec` with `execFile`, added Zod input validation, added `--` argument separator.
- **Action:** Always use v1.3.3 or later. Current latest (v1.5.2) is safe.

---

## Known Limitations

| Limitation | Details |
|---|---|
| **macOS only** | iOS simulators unavailable on other platforms |
| **ASCII text only** | `ui_type` supports ASCII printable chars only — no Unicode, emoji |
| **Coordinate precision** | Screenshots at 3x resolution can cause coordinate misalignment |
| **Facebook IDB dependency** | Must install separately; official IDB docs may be outdated |
| **Single-file architecture** | All logic in `src/index.ts` — limits extensibility |
| **No automated tests** | QA requires manual testing with macOS + Xcode + simulators + IDB |
| **Simulator must be booted** | Must manually launch simulator first |
| **No multi-touch** | Pinch, rotate gestures not supported |
| **No hardware buttons** | Home, power, volume simulation not available |
| **No clipboard** | Pasteboard operations not supported |
| **No biometric sim** | Face ID / Touch ID simulation not available |
| **No push notifications** | Cannot inject push notifications |
| **No network conditions** | Cannot simulate slow/offline network |

---

## How It Complements XcodeBuildMCP

| Task | XcodeBuildMCP | ios-simulator-mcp |
|---|---|---|
| Build app | `build_sim` | N/A |
| Launch app | `launch_app_sim` | `launch_app` |
| Tap UI element | `tap` (coordinate-based) | `ui_tap` (with accessibility) |
| Describe screen | `snapshot_ui` | `ui_describe_all` (accessibility tree) |
| Screenshot | `screenshot` | `screenshot` + `ui_view` (compressed) |
| Record video | `record_sim_video` | `record_video` |
| Type text | `type_text` | `ui_type` |
| Swipe | `swipe` | `ui_swipe` |

**Use together:** XcodeBuildMCP for the build → test → debug loop. ios-simulator-mcp for detailed UI inspection and accessibility validation.

---

## Project-Specific Use Cases

### AIChat App Validation
- Launch app → `ui_describe_all` → verify chat UI elements present
- `ui_tap` on text field → `ui_type` prompt → `ui_tap` send button
- `screenshot` to capture result
- `ui_describe_point` on response area → verify text content

### Block Shift Game Testing
- `ui_swipe` to move blocks
- `ui_describe_all` to verify block positions
- `screenshot` before/after moves for comparison
- `record_video` of gameplay for visual regression
