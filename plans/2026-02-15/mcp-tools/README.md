# MCP Tools for iOS Development

## Overview

Three MCP tools power our AI-agent-driven iOS development workflow.

| Tool | Status | Purpose | Install Phase |
|------|--------|---------|---------------|
| [XcodeBuildMCP](xcodebuildmcp.md) | Must-have | Build, test, debug, deploy — full Xcode automation (59 tools) | Phase 1 |
| [ios-simulator-mcp](ios-simulator-mcp.md) | Highly recommended | UI interaction, QA, accessibility inspection (12 tools) | Phase 1 |
| [Xcode MCP Bridge](xcode-mcp-bridge.md) | Nice-to-have later | SwiftUI previews, Apple docs search, code snippets (20 tools) | Later |

## How They Work Together

```
Claude Terminal
    │
    ├── XcodeBuildMCP (59 tools)
    │   ├── Build lifecycle: discover → build → test → debug
    │   ├── Simulator management: boot → install → launch → log
    │   ├── UI automation: tap, swipe, type, screenshot
    │   ├── LLDB debugging: breakpoints, variables, stack
    │   └── Bridge to Xcode IDE MCP (when running)
    │
    ├── ios-simulator-mcp (12 tools)
    │   ├── Accessibility inspection: describe_all, describe_point
    │   ├── UI interaction: tap, type, swipe
    │   ├── Visual capture: screenshot, ui_view (compressed), record_video
    │   └── App management: install_app, launch_app
    │
    └── Xcode MCP Bridge (20 tools) [later]
        ├── SwiftUI Preview rendering (unique)
        ├── Apple Documentation search (unique)
        └── Code snippet execution (unique)
```

## Overlap & Division of Responsibility

XcodeBuildMCP and ios-simulator-mcp have some overlap (both can screenshot, tap, launch apps). Division:

| Task | Primary Tool | Why |
|------|-------------|-----|
| Build + run app | XcodeBuildMCP | Has full build pipeline |
| Run tests | XcodeBuildMCP | Integrates with xcodebuild test |
| Debug (breakpoints) | XcodeBuildMCP | Has LLDB integration |
| Accessibility audit | ios-simulator-mcp | Richer `ui_describe_all` tree |
| Compressed screenshots for LLM | ios-simulator-mcp | `ui_view` optimizes for context |
| Quick screenshot | Either | Both work |
| Video recording | Either | Both work |
| Detailed UI element info | ios-simulator-mcp | `ui_describe_point` |
| Swift package builds | XcodeBuildMCP | `swift_package_*` tools |
| SwiftUI previews | Xcode MCP Bridge | Only tool that can do this |
| Apple docs search | Xcode MCP Bridge | Only tool that can do this |

## Installation Commands

Run these after Xcode is installed (Task 0 of Phase 1):

```bash
# 1. XcodeBuildMCP (via Homebrew — recommended)
brew tap getsentry/xcodebuildmcp
brew install xcodebuildmcp
claude mcp add --transport stdio XcodeBuildMCP -- xcodebuildmcp mcp

# 2. ios-simulator-mcp (via npx)
# First: install Facebook IDB dependency
pip3 install fb-idb
# Then: add to Claude Code
claude mcp add ios-simulator npx ios-simulator-mcp

# 3. (Later) Xcode MCP Bridge — requires Xcode 26.3+
# claude mcp add --transport stdio xcode -- xcrun mcpbridge
```

## Impact on Our Automation Scripts

Our `scripts/` (run.sh, test.sh, etc.) become **thin wrappers** that configure which MCP tools agents use:

**Before:** Agent → bash script → xcodebuild/simctl → parse raw output
**After:** Agent → MCP tool call → structured response → act on result

The scripts still have value for:
- Device matrix testing (iterate over simulator_config.json)
- Artifact collection to unified TestArtifacts/ directory
- CI/CD environments where MCP isn't available
