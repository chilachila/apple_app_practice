# Dual-Approach Testing Log

**Purpose:** Test both script-based and MCP-based workflows in parallel, document results, learn which approach works better for different scenarios.

**Hypothesis:** Tasks requiring context/decision-making/interpretation may benefit from MCP+LLM, but this is TBD. For now, test both in all cases.

**Status:** Active testing phase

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
**Status:** ⏳ Pending

#### Approach 1: Script (simctl)
```bash
xcrun simctl boot <udid>
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__boot_sim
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
| Success rate | | | |
| Error messages | | | |
| Info structure | | | |
| Context needed | | | |
| Next action clarity | | | |

**Lesson:**

---

### Test 2: Build App for Simulator
**Date:** 2026-02-16
**Status:** ⏳ Pending

#### Approach 1: Script (xcodebuild)
```bash
xcodebuild -workspace AppleAppPractice.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=26.2' \
  -derivedDataPath build/DerivedData \
  build
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__build_sim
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
| Build output parsing | | | |
| Error diagnosis | | | |
| Build time | | | |
| Artifact location | | | |
| Context needed | | | |

**Lesson:**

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
**Status:** ⏳ Pending

#### Approach 1: Script (xcodebuild test)
```bash
xcodebuild test -workspace AppleAppPractice.xcworkspace \
  -scheme AIChat \
  -destination 'platform=iOS Simulator,name=iPhone 16,OS=26.2' \
  -derivedDataPath build/DerivedData
```

**Result:**
- Success: [ ]
- Failure: [ ]
- Info returned:
- Limitations:
- Notes:

#### Approach 2: MCP Tool
```
mcp__XcodeBuildMCP__test_sim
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
| Test result parsing | | | |
| Failure details | | | |
| Artifact collection | | | |
| Context needed | | | |

**Lesson:**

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
