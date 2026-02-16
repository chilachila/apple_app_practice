# Xcode Native MCP Bridge (xcrun mcpbridge) — Detailed Reference

**Status:** Nice-to-have later. Requires Xcode 26.3+ (currently RC).
**Source:** Apple first-party, ships with Xcode 26.3
**Binary:** `xcrun mcpbridge`

---

## What It Does

Built-in MCP server in Xcode 26.3 that exposes 20 native tools via XPC to the running Xcode process. Unique capabilities not available elsewhere: SwiftUI Preview rendering, Apple Documentation search, and code snippet execution.

---

## Requirements

- **Xcode 26.3+** (RC as of Feb 2026)
- **macOS 26 (Tahoe)** for full AI/agentic features
- **Xcode must be running** with a project open (XPC communication)
- **Local connections only** (not exposed to network)

---

## Installation

### Step 1: Enable in Xcode
1. Xcode → Settings (Cmd+,)
2. Intelligence tab
3. Under Model Context Protocol, enable "Xcode Tools"

### Step 2: Register with Claude Code
```bash
claude mcp add --transport stdio xcode -- xcrun mcpbridge
```

### Environment Variables
| Variable | Purpose |
|---|---|
| `MCP_XCODE_PID` | Specify which Xcode process to connect to (for multiple Xcode versions) |
| `MCP_XCODE_SESSION_ID` | UUID for Xcode tool session (auto-generated, rarely needed) |

---

## Complete Tool List (20 tools)

### File Operations (9 tools)
| Tool | Description |
|------|-------------|
| `XcodeRead` | Read file contents within Xcode project (up to 600 lines) |
| `XcodeWrite` | Create/overwrite files, auto-adds to project |
| `XcodeUpdate` | Edit files via str_replace patches |
| `XcodeGlob` | Find files matching wildcard patterns |
| `XcodeGrep` | Search text patterns using regex |
| `XcodeLS` | List files/directories in project |
| `XcodeMakeDir` | Create directories and groups in navigator |
| `XcodeRM` | Remove files/directories from project |
| `XcodeMV` | Move, rename, or copy files |

### Build & Diagnostics (4 tools)
| Tool | Description |
|------|-------------|
| `BuildProject` | Build for specific scheme/destination |
| `GetBuildLog` | Retrieve build logs with filtering |
| `XcodeListNavigatorIssues` | List workspace issues from Issue Navigator |
| `XcodeRefreshCodeIssuesInFile` | Live compiler diagnostics for a file |

### Testing (3 tools)
| Tool | Description |
|------|-------------|
| `RunAllTests` | Execute all tests from active test plan |
| `RunSomeTests` | Run specific tests by targetName + testIdentifier |
| `GetTestList` | List all available tests |

### Unique Capabilities (4 tools)
| Tool | Description |
|------|-------------|
| `RenderPreview` | Build and render SwiftUI Preview as snapshot image |
| `DocumentationSearch` | Search Apple docs and WWDC videos (semantic matching) |
| `ExecuteSnippet` | Run code snippet in context of a specific file (REPL-like) |
| `XcodeListWindows` | List current Xcode windows and workspaces |

---

## Known Limitations

### MCP Spec Compliance Issue (Major)
Apple's bridge has a **specification violation**: `outputSchema` tools don't return `structuredContent` field.
- **Claude Code:** Works (special handling)
- **Cursor:** Fails with error `-32600`
- **Workaround:** [XcodeMCPWrapper](https://github.com/SoundBlaster/XcodeMCPWrapper) copies content → structuredContent

### Operational Limitations
| Limitation | Details |
|---|---|
| **Xcode must be running** | Bridge communicates via XPC to running Xcode process |
| **Project must be open** | Tools operate on the active project |
| **macOS 26 required** | Full AI features need Tahoe |
| **No headless mode** | Cannot run in CI/CD without GUI |
| **Permission prompts** | Must manually approve access from each new agent process |
| **Restricted environment** | Does not inherit shell config (.zshrc) — must use absolute paths |
| **No simulator UI automation** | Unlike XcodeBuildMCP, no tap/swipe/screenshot of running app |
| **No LLDB debugging** | Unlike XcodeBuildMCP, no breakpoints/variable inspection |
| **No device deployment** | Unlike XcodeBuildMCP, no USB/WiFi device support |

---

## How It Differs from XcodeBuildMCP

| Feature | Apple mcpbridge | XcodeBuildMCP |
|---------|----------------|---------------|
| Source | Apple first-party | Open source (Sentry) |
| Requires Xcode running | Yes | No (headless) |
| SwiftUI Preview rendering | Yes (unique) | No |
| Documentation search | Yes (unique) | No |
| Code snippet execution | Yes (unique) | No |
| LLDB Debugging | No | Yes |
| Simulator UI Automation | No | Yes |
| Device deployment | No | Yes |
| Works headless/CI | No | Yes |
| MCP spec compliant | No (workaround needed) | Yes |

**Key insight:** XcodeBuildMCP can proxy Apple's native MCP via its bridge tools (`xcode_ide_call_tool`, etc.), providing a unified single-server configuration that includes both sets of capabilities.

---

## When to Use for Our Project

### Now (Phase 1)
Not needed. XcodeBuildMCP covers all build/test/debug needs without requiring Xcode GUI.

### Later (when useful)
- **SwiftUI Preview rendering** (`RenderPreview`) — Claude can see what a view looks like without building and running the full app. Very useful for iterating on UI.
- **Documentation search** (`DocumentationSearch`) — search Apple API docs and WWDC transcripts directly. Useful when implementing Apple-specific APIs.
- **Code snippet testing** (`ExecuteSnippet`) — test Swift expressions in context without full rebuild.

### Setup for later
```bash
# When Xcode 26.3 is installed and project is open:
claude mcp add --transport stdio xcode -- xcrun mcpbridge
```

Or let XcodeBuildMCP proxy it (unified config):
```bash
# XcodeBuildMCP's bridge tools automatically detect and proxy Xcode's MCP
# No additional config needed if XcodeBuildMCP is already installed
```
