# Project Guidelines for AI Agents

This file contains mandatory rules for AI agents working on this project.

---

## Resource Management

### Simulators
- **Always shutdown iOS simulators after completing related tasks**
- Use `xcrun simctl shutdown all` or `xcrun simctl shutdown <udid>`
- Only one simulator should be active at a time
- Shutdown before switching between tasks or Xcode versions

---

## Code Quality

### Linting
- **Always run SwiftLint before committing code**
- Fix all errors, address warnings when practical
- Command: `swiftlint lint --quiet`
- Configuration: `.swiftlint.yml`

### Formatting
- Run SwiftFormat on modified files when appropriate
- Command: `swiftformat <path>`
- Configuration: `.swiftformat`

---

## Testing

### Unit Test Coverage (80/20 Rule)
- **Always add unit tests for new code**
- Focus on critical paths and business logic (80%)
- Skip trivial code: getters, simple properties, UI glue (20%)
- Test files location:
  - SPM packages: `Tests/<PackageName>Tests/`
  - Apps: XCUITest in `ios-apps/UITests/`

**What to test:**
- Public API methods and functions
- Business logic and algorithms
- Error handling and edge cases
- State management and data transformations

**What to skip:**
- Simple property getters/setters
- UI layout code
- Initialization without logic
- Generated code

---

## Documentation

### Module Overview
- **Always maintain module documentation in `docs/` folder**
- Create `docs/<ModuleName>-overview.md` for new modules
- Update when structure or behavior changes significantly

**Required sections:**
- **Purpose:** What the module does
- **Architecture:** Key components and their relationships
- **Public API:** Main interfaces and usage examples
- **Dependencies:** What it depends on
- **Testing:** How to test the module

### File Headers
- Add brief description comments to non-trivial files
- Document public interfaces and complex logic
- Keep comments up-to-date with code changes

**Example:**
```swift
// ChatViewModel.swift
// Manages chat state, handles user input, and coordinates with AIRouter
// for message processing. Integrates with CoreAI and CoreLogging.
```

---

## Workflow Summary

**When creating new code:**
1. Implement with tests (80/20 rule)
2. Run SwiftLint and fix issues
3. Create/update module overview in `docs/`
4. Commit with descriptive message
5. Shutdown simulators if used

**When modifying existing code:**
1. Update tests as needed
2. Run SwiftLint on changed files
3. Update module overview if architecture changed
4. Commit changes
5. Shutdown simulators if used

---

## Quick Reference

```bash
# Lint code
swiftlint lint --quiet

# Format code
swiftformat ios-apps/

# Run tests
swift test  # For SPM packages
xcodebuild test -workspace ... -scheme ...  # For apps

# Shutdown simulators
xcrun simctl shutdown all

# Check module docs
ls docs/*-overview.md
```

---

**Last Updated:** 2026-02-16
