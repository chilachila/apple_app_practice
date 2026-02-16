# XcodeBuildMCP — Detailed Reference

**Status:** Must-have. Install in Phase 1.
**GitHub:** https://github.com/getsentry/XcodeBuildMCP (originally cameroncooke, acquired by Sentry)
**Latest:** v2.0.7 (Feb 10, 2026)
**License:** MIT
**Language:** TypeScript (87.6%), JavaScript, Swift, Shell

---

## What It Does

MCP server and CLI that gives AI agents full control over Xcode — build, test, debug, deploy, and automate iOS/macOS/visionOS/watchOS apps. 59 unique tools (reduced from 81 in v1, 27% context reduction).

---

## Installation

### Homebrew (recommended — no Node.js dependency)
```bash
brew tap getsentry/xcodebuildmcp
brew install xcodebuildmcp
```

### Claude Code (one-liner)
```bash
claude mcp add --transport stdio XcodeBuildMCP -- npx -y xcodebuildmcp@latest mcp
```

### Agent Skills (optional, recommended for CLI mode)
```bash
curl -fsSL https://raw.githubusercontent.com/getsentry/XcodeBuildMCP/v2.0.7/scripts/install-skill.sh -o install-skill.sh && bash install-skill.sh
```

Two skills available (only one at a time):
- **MCP Skill** — Primes agent for MCP server tool usage
- **CLI Skill** — Primes agent for CLI command usage (recommended for Claude Code terminal)

### System Requirements
- macOS 14.5+
- Xcode 16+
- Node.js 18+ (not needed for Homebrew install)

---

## Complete Tool List (59 unique tools)

### Build Utilities
| Tool | Description |
|------|-------------|
| `clean` | Clean build artifacts |

### iOS Simulator Development
| Tool | Description |
|------|-------------|
| `boot_sim` | Boot an iOS simulator |
| `build_sim` | Build for iOS simulator |
| `build_run_sim` | Build and run on simulator |
| `get_sim_app_path` | Get app path in simulator |
| `install_app_sim` | Install app on simulator |
| `launch_app_sim` | Launch app on simulator |
| `launch_app_logs_sim` | Launch app with log capture |
| `list_sims` | List available simulators |
| `open_sim` | Open Simulator.app |
| `record_sim_video` | Record simulator video |
| `screenshot` | Capture simulator screenshot |
| `snapshot_ui` | Capture accessibility/UI hierarchy |
| `start_sim_log_cap` | Start simulator log capture |
| `stop_app_sim` | Stop app on simulator |
| `stop_sim_log_cap` | Stop simulator log capture |
| `test_sim` | Run tests on simulator |

### iOS Device Development
| Tool | Description |
|------|-------------|
| `build_device` | Build for physical iOS device |
| `get_device_app_path` | Get installed app path on device |
| `install_app_device` | Install app on physical device |
| `launch_app_device` | Launch app on physical device |
| `list_devices` | List connected physical devices |
| `start_device_log_cap` | Start device log capture |
| `stop_app_device` | Stop app on device |
| `stop_device_log_cap` | Stop device log capture |
| `test_device` | Run tests on physical device |

### LLDB Debugging
| Tool | Description |
|------|-------------|
| `debug_attach_sim` | Attach LLDB debugger to simulator process |
| `debug_breakpoint_add` | Add a breakpoint |
| `debug_breakpoint_remove` | Remove a breakpoint |
| `debug_continue` | Continue execution past breakpoint |
| `debug_detach` | Detach debugger |
| `debug_lldb_command` | Execute arbitrary LLDB command |
| `debug_stack` | Inspect call stack |
| `debug_variables` | Inspect variables |

### macOS Development
| Tool | Description |
|------|-------------|
| `build_macos` | Build for macOS |
| `build_run_macos` | Build and run macOS app |
| `get_mac_app_path` | Get macOS app path |
| `get_mac_bundle_id` | Get macOS bundle ID |
| `launch_mac_app` | Launch macOS app |
| `stop_mac_app` | Stop macOS app |
| `test_macos` | Run tests for macOS |

### Project Discovery
| Tool | Description |
|------|-------------|
| `discover_projs` | Discover Xcode projects/workspaces |
| `get_app_bundle_id` | Extract bundle ID from app |
| `list_schemes` | List available build schemes |
| `show_build_settings` | Show Xcode build settings |

### Project Scaffolding
| Tool | Description |
|------|-------------|
| `scaffold_ios_project` | Create new iOS project from scratch |
| `scaffold_macos_project` | Create new macOS project from scratch |

### Session Management
| Tool | Description |
|------|-------------|
| `session_set_defaults` | Set session defaults (scheme, simulator) |
| `session_show_defaults` | Show current session defaults |
| `session_clear_defaults` | Clear saved session defaults |
| `sync_xcode_defaults` | Sync defaults from Xcode IDE |

### Simulator Management
| Tool | Description |
|------|-------------|
| `erase_sims` | Erase simulator content and settings |
| `reset_sim_location` | Reset simulated location |
| `set_sim_appearance` | Set light/dark appearance |
| `set_sim_location` | Set simulated GPS location |
| `sim_statusbar` | Override simulator status bar |

### Swift Package Development
| Tool | Description |
|------|-------------|
| `swift_package_build` | Build a Swift package |
| `swift_package_clean` | Clean Swift package build |
| `swift_package_list` | List Swift packages |
| `swift_package_run` | Run a Swift package executable |
| `swift_package_stop` | Stop a running Swift package |
| `swift_package_test` | Test a Swift package |

### UI Automation
| Tool | Description |
|------|-------------|
| `button` | Press a button |
| `gesture` | Perform a gesture |
| `key_press` | Press a keyboard key |
| `key_sequence` | Type a key sequence |
| `long_press` | Long press on element |
| `swipe` | Swipe gesture |
| `tap` | Tap on element |
| `touch` | Touch at coordinates |
| `type_text` | Type text into field |

### Xcode IDE Integration (Bridge to Apple's MCP)
| Tool | Description |
|------|-------------|
| `xcode_ide_call_tool` | Call Xcode IDE MCP tool via bridge |
| `xcode_ide_list_tools` | List tools from Xcode's MCP server |
| `xcode_tools_bridge_disconnect` | Disconnect from Xcode bridge |
| `xcode_tools_bridge_status` | Check bridge connection status |
| `xcode_tools_bridge_sync` | Sync state with Xcode IDE |

### Other
| Tool | Description |
|------|-------------|
| `doctor` | Diagnose environment issues |
| `manage-workflows` | Select which workflow groups are active |

---

## CLI vs MCP Mode

| Aspect | MCP Server Mode | CLI Mode |
|--------|----------------|----------|
| Invocation | `xcodebuildmcp mcp` | `xcodebuildmcp <command>` |
| Primary user | AI agents | Developers, CI/CD |
| Token usage | Higher (tool descriptions) | More efficient |
| Predictability | Higher (stateful) | Lower |
| Best for | Full agentic loops | Scripting, quick builds |

---

## Known Limitations

1. **Device code signing** must be configured manually in Xcode first
2. **Swift Macro validation** is automatically skipped (workaround)
3. **Sentry telemetry** enabled by default (error-level only, opt-out in docs/PRIVACY.md)
4. **59 tools consume significant context** — use `manage-workflows` to load only needed groups
5. **Xcode IDE bridge** requires Xcode 26.3+ for native integration
6. **Restricted PATH** when used inside Xcode's Claude agent — must set PATH explicitly

---

## How It Replaces Our Scripts

| Current Script | XcodeBuildMCP Replacement | Benefit |
|---|---|---|
| `run.sh` (xcodebuild + simctl) | `build_run_sim` | Agent auto-fixes build errors |
| `test.sh` (xcodebuild test) | `test_sim` | Structured test results |
| `collect_artifacts.sh` (simctl screenshot) | `screenshot` + `start_sim_log_cap` | Richer capture |
| Manual simulator boot | `boot_sim` + `open_sim` | Automated |
| Log streaming (xcrun simctl spawn) | `launch_app_logs_sim` | Integrated with launch |

**Note:** Our scripts don't become obsolete — they become thin wrappers that configure XcodeBuildMCP. The architecture shifts from parsing raw CLI output to structured MCP responses.
