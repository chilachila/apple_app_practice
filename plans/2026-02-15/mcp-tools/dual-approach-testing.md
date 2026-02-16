# Dual-Approach Testing Log

**Purpose:** Test both script-based and MCP-based workflows in parallel, document results, learn which approach works better for different scenarios.

**Hypothesis:** Tasks requiring context/decision-making/interpretation may benefit from MCP+LLM, but this is TBD. For now, test both in all cases.

**Status:** Active testing phase

---

## iOS 18.6 Validation Summary (2026-02-16)

**Environment:** Xcode 16.4 (Build 16F6) + iPhone 16 Pro Max (iOS 18.6 Simulator)

| Step | Result | Notes |
|------|--------|-------|
| Switch to Xcode 16 | PASS | `sudo xcode-select -s /Applications/Xcode-16.app` |
| Build AIChat (Xcode 16) | PASS | All packages resolved, BUILD SUCCEEDED |
| Install on iOS 18.6 sim | PASS | `xcrun simctl install` |
| Launch on iOS 18.6 sim | PASS | PID 97729, UI renders correctly |
| Screenshot verification | PASS | "AI Chat" title + input field + send button visible |
| UI tests (Xcode 16) | PASS | 4/4 tests passed (65.857s) |
| Switch back to Xcode 26 | PASS | Clean + rebuild required after Xcode switch |
| Build AIChat (Xcode 26) | PASS | BUILD SUCCEEDED after clean |

**Code fix required:** Changed `setUpWithError()` to `override func setUp() async throws` in AIChatUITests.swift for cross-Xcode Swift 6 concurrency compatibility. The original `@MainActor` class-level annotation with synchronous `setUpWithError()` works on Xcode 26 but fails on Xcode 16.

---

## Testing Framework

For each workflow, we test:
1. **Script approach** (xcodebuild/simctl)
2. **MCP approach** (XcodeBuildMCP/ios-simulator-mcp)

Record:
- ✅/❌ Success/Failure
- Info returned (structured vs raw)
- Limitations discovered
- Error handling
- Context requirements
- Next action clarity

---

## Test Results

### Test 1: Boot Simulator
**Date:** 2026-02-16
**Status:** DONE

#### Approach 1: Script (simctl)
```bash
xcrun simctl boot FD5A059C-2951-4E6D-BB18-A11638CC1B72
```

**Result:**
- Success: [x]
- Failure: [ ]
- Info returned: Silent success (no output)
- Limitations: Need to know UDID ahead of time
- Notes: Booted iPhone 16 Pro Max (iOS 18.6) successfully

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__boot_sim
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned: Not tested (used script approach for iOS 18.6 validation)
- Limitations:
- Notes: Requires session defaults to be set first

#### Comparison
| Aspect | Script | MCP Tool | Winner |
|--------|--------|----------|--------|
| Success rate | Works | Not tested | - |
| Error messages | Minimal | - | - |
| Info structure | None | - | - |
| Context needed | UDID | Session defaults | - |
| Next action clarity | Low | - | - |

**Lesson:** Script approach is reliable for boot. MCP approach not yet tested for comparison.

---

### Test 2: Build App for Simulator
**Date:** 2026-02-16
**Status:** DONE

#### Approach 1: Script (xcodebuild)
```bash
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro Max,OS=18.6' \
  build
```

**Result:**
- Success: [x] (both Xcode 16.4 and Xcode 26.2)
- Failure: [ ]
- Info returned: Full build log with dependency graph, compile steps, codesign, validation
- Limitations: Output is very verbose (~139KB); need to grep for errors
- Notes: Tested with BOTH Xcode 16.4 (iOS 18.6 SDK) and Xcode 26.2. Module cache stale after Xcode switch -- needed `clean` before rebuild on Xcode 26.

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__build_sim
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned: Not tested for this scenario
- Limitations:
- Notes: Requires session defaults to be set (workspace, scheme, simulator)

#### Comparison
| Aspect | Script | MCP Tool | Winner |
|--------|--------|----------|--------|
| Build output parsing | Raw, verbose | Not tested | - |
| Error diagnosis | Grep for "error:" | - | - |
| Build time | Fast (~30s incremental) | - | - |
| Artifact location | DerivedData path in output | - | - |
| Context needed | Full destination string | Session defaults | - |

**Lesson:** xcodebuild is reliable but verbose. Must `clean` after switching Xcode versions to avoid stale module cache errors.

---

### Test 3: Launch App with Logs
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (simctl + log stream)
```bash
xcrun simctl launch <udid> <bundle-id>
xcrun simctl spawn <udid> log stream --predicate 'subsystem == "com.example.AIChat"' --level debug
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__launch_app_logs_sim
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | Script | MCP Tool | Winner |
|--------|--------|----------|--------|
| Log filtering | | | |
| Structured output | | | |
| Concurrent mgmt | | | |
| Context needed | | | |

**Lesson:**

---

### Test 4: UI Interaction (Tap)
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: XCUITest
```swift
// Requires XCUITest runner
let app = XCUIApplication()
app.buttons["Send"].tap()
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool (XcodeBuildMCP)
```
mcp__XcodeBuildMCP__ui_tap
x: <coord>, y: <coord>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 3: MCP Tool (ios-simulator-mcp)
```
mcp__ios-simulator__ui_tap
x: <coord>, y: <coord>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | XCUITest | XcodeBuildMCP | ios-simulator-mcp | Winner |
|--------|----------|---------------|-------------------|--------|
| Requires build | | | | |
| Element discovery | | | | |
| Coordinate calc | | | | |
| Error feedback | | | | |
| Context needed | | | | |

**Lesson:**

---

### Test 5: Screenshot Capture
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (simctl)
```bash
xcrun simctl io <udid> screenshot screenshot.png
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool (XcodeBuildMCP)
```
mcp__XcodeBuildMCP__screenshot
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 3: MCP Tool (ios-simulator-mcp)
```
mcp__ios-simulator__screenshot
output_path: <path>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 4: MCP Tool (ios-simulator-mcp compressed)
```
mcp__ios-simulator__ui_view
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | simctl | XcodeBuildMCP | ios-sim screenshot | ios-sim ui_view | Winner |
|--------|--------|---------------|--------------------|--------------------|--------|
| File size | | | | | |
| Quality | | | | | |
| LLM-friendly | | | | | |
| Return format | | | | | |
| Context needed | | | | | |

**Lesson:**

---

### Test 6: Accessibility Inspection
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: XCUITest
```swift
// Requires XCUITest runner
print(app.debugDescription)
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool (XcodeBuildMCP)
```
mcp__XcodeBuildMCP__snapshot_ui
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 3: MCP Tool (ios-simulator-mcp)
```
mcp__ios-simulator__ui_describe_all
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | XCUITest | XcodeBuildMCP | ios-simulator-mcp | Winner |
|--------|----------|---------------|-------------------|--------|
| Tree structure | | | | |
| Element details | | | | |
| Coordinate info | | | | |
| Parsing ease | | | | |
| Context needed | | | | |

**Lesson:**

---

### Test 7: Run Tests
**Date:** 2026-02-16
**Status:** DONE

#### Approach 1: Script (xcodebuild test)
```bash
xcodebuild test -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro Max,OS=18.6'
```

**Result:**
- Success: [x] (4 tests, 0 failures in 65.857 seconds)
- Failure: [ ]
- Info returned: Full test log with timing per test, xcresult bundle path
- Limitations: Initial build failed due to Swift 6 concurrency issue with `@MainActor` on XCTestCase class
- Notes:
  - Original test code had `@MainActor final class AIChatUITests: XCTestCase` which works on Xcode 26 but fails on Xcode 16 with Swift 6
  - Error: "Call to main actor-isolated instance method 'launch()' in a synchronous nonisolated context"
  - Fix: Changed `setUpWithError()` to `override func setUp() async throws` and kept `@MainActor` on class
  - This fix is compatible with BOTH Xcode 16.4 and Xcode 26.2
  - Tests passed: testAppLaunches, testPromptInputExists, testSendButtonExists, testSendMessageShowsResponse

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__test_sim
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned: Not tested for this scenario
- Limitations:
- Notes:

#### Comparison
| Aspect | Script | MCP Tool | Winner |
|--------|--------|----------|--------|
| Test result parsing | Clear summary at end | Not tested | - |
| Failure details | Full error + line number | - | - |
| Artifact collection | xcresult path provided | - | - |
| Context needed | Full destination string | Session defaults | - |

**Lesson:** xcodebuild test output is clear. Key finding: Swift 6 concurrency with XCTest requires `async throws setUp()` for cross-Xcode compatibility.

---

### Test 8: Install App
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (simctl)
```bash
xcrun simctl install <udid> <app-path>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool (XcodeBuildMCP)
```
mcp__XcodeBuildMCP__install_app_sim
appPath: <path>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 3: MCP Tool (ios-simulator-mcp)
```
mcp__ios-simulator__install_app
app_path: <path>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | simctl | XcodeBuildMCP | ios-simulator-mcp | Winner |
|--------|--------|---------------|-------------------|--------|
| Error messages | | | | |
| Verification | | | | |
| Context needed | | | | |

**Lesson:**

---

### Test 9: Video Recording
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (simctl)
```bash
xcrun simctl io <udid> recordVideo video.mp4 &
# ... do stuff ...
killall simctl
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool (XcodeBuildMCP)
```
mcp__XcodeBuildMCP__record_sim_video
start: true
# ... do stuff ...
mcp__XcodeBuildMCP__record_sim_video
stop: true
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 3: MCP Tool (ios-simulator-mcp)
```
mcp__ios-simulator__record_video
output_path: <path>
# ... do stuff ...
mcp__ios-simulator__stop_recording
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | simctl | XcodeBuildMCP | ios-simulator-mcp | Winner |
|--------|--------|---------------|-------------------|--------|
| Start/stop control | | | | |
| File location | | | | |
| Error handling | | | | |
| Context needed | | | | |

**Lesson:**

---

### Test 10: Device Capability Check
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (custom validator)
```bash
./scripts/validate_devices.sh
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__list_sims
enabled: true
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Comparison
| Aspect | Script | MCP Tool | Winner |
|--------|--------|----------|--------|
| Config awareness | | | |
| Actionable output | | | |
| Matrix support | | | |
| Context needed | | | |

**Lesson:**

---

## Patterns Observed

### When Scripts Excel
- [ ] Simple, single-purpose commands
- [ ] CI/CD environments
- [ ] When output parsing is straightforward
- [ ] When no decision-making needed
- [ ] Other:

### When MCP Tools Excel
- [ ] Complex workflows requiring context
- [ ] When decision-making between steps
- [ ] When interpretation of results needed
- [ ] Better error messages
- [ ] Structured data more useful than raw text
- [ ] Other:

### When Both Are Equivalent
- [ ] Simple operations with clear success/failure
- [ ] Other:

---

## Recommendations (After Testing)

**To be filled after completing tests**

### High-Level Strategy
-

### Tool Selection Rules
-

### Fallback Strategy
-

### Documentation Updates Needed
-

---

## Next Steps

1. [ ] Complete Task 13 (E2E validation) using **both approaches**
2. [ ] Run each test above and record results
3. [ ] Identify patterns from actual usage
4. [ ] Update this document with lessons learned
5. [ ] Create decision guide based on evidence
6. [ ] Update phase1 plan with clarified tool usage
