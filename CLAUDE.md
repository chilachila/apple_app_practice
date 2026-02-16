# Project Guidelines for AI Agents

This file contains mandatory rules for AI agents working on this project.

---

## Team Collaboration

### Using Teams of Agents
- **Always use teams of agents for parallel work whenever possible**
- Create a plan before executing with teams
- Delegate independent tasks to specialized agents
- Coordinate through team lead for dependencies

**When to use teams:**
- Multiple independent tasks (iOS testing + code formatting)
- Different technology domains (Swift + Godot/Unity)
- Research + implementation in parallel
- Large features requiring specialization

**Team workflow:**
1. Create team with `TeamCreate`
2. Define clear tasks with `TaskCreate`
3. Spawn agents with specific responsibilities
4. Assign tasks to agents
5. Coordinate and review agent work
6. Shutdown team with graceful cleanup

---

## Planning

### Plan File Naming Convention
- **Always store plans in structured directories with consistent naming**
- Location: `plans/YYYY-MM-DD-general-description/###-detailed-description.md`
- Numbering: 3 digits starting from 001 (001, 002, 003, etc.)
- Date format: YYYY-MM-DD (e.g., 2026-02-16)

**Examples:**
- `plans/2026-02-15/project-setup-design.md` - High-level design
- `plans/2026-02-15/phase1-swift-apps-plan.md` - Phase 1 implementation plan
- `plans/2026-02-16/phase2-godot-blockshift/001-milestone1-vertical-slice.md`
- `plans/2026-02-16/phase2-godot-blockshift/002-milestone2-full-flow.md`

**Purpose:**
- Chronological organization by date
- Related plans grouped in subdirectories
- Sequential numbering for multi-part plans
- Clear, searchable naming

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

### Logging
- **Always add logging for debugging and monitoring**
- Use structured logging with appropriate levels
- Log at decision points, state changes, and error conditions
- Include context: relevant IDs, parameters, state values
- Never log sensitive data (passwords, tokens, PII)

**Swift logging:**
```swift
// Use AppLog for structured logging
AppLog.ai.logger.info("Routing request to provider", metadata: [
    "provider": "\(provider.name)",
    "privacy": "\(request.privacy)"
])

AppLog.ai.logger.error("Provider failed", metadata: [
    "error": "\(error.localizedDescription)",
    "provider": "\(provider.name)"
])
```

**Log levels:**
- `debug`: Detailed diagnostic information
- `info`: Significant events and state changes
- `warning`: Unexpected but recoverable conditions
- `error`: Failures requiring attention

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

### Docstrings
- **Always add docstrings to public APIs, complex functions, and classes**
- Include purpose, parameters, return values, and examples
- Use markdown formatting for readability
- Document error conditions and edge cases

**Swift docstrings:**
```swift
/// Routes AI requests to available providers based on privacy and capability requirements.
///
/// The router maintains a list of providers and selects the first available provider
/// that satisfies the request's privacy requirements. If no provider is available,
/// throws `AIError.noProviderAvailable`.
///
/// - Parameter request: The AI request containing prompt and privacy requirements
/// - Returns: AI response from the selected provider
/// - Throws: `AIError.noProviderAvailable` if no suitable provider found
///          `AIError.privacyViolation` if privacy requirements cannot be met
///
/// Example:
/// ```swift
/// let router = AIRouter()
/// router.addProvider(mlxProvider)
///
/// let request = AIRequest(
///     prompt: "Hello",
///     privacy: .requireOnDevice
/// )
/// let response = try await router.chat(request: request)
/// print(response.content)
/// ```
public func chat(request: AIRequest) async throws -> AIResponse {
    // Implementation
}
```

**C# docstrings (XML documentation):**
```csharp
/// <summary>
/// Manages player inventory and item transactions.
/// </summary>
/// <remarks>
/// Thread-safe implementation using lock-free collections.
/// Items are persisted to disk on every change.
/// </remarks>
/// <example>
/// <code>
/// var inventory = new Inventory(player);
/// inventory.AddItem(sword, quantity: 1);
/// var hasItem = inventory.Contains(sword);
/// </code>
/// </example>
public class Inventory {
    /// <summary>
    /// Adds an item to the inventory.
    /// </summary>
    /// <param name="item">The item to add</param>
    /// <param name="quantity">Number of items to add (default: 1)</param>
    /// <returns>True if item was added, false if inventory is full</returns>
    public bool AddItem(Item item, int quantity = 1) {
        // Implementation
    }
}
```

**GDScript docstrings:**
```gdscript
## Manages the game grid and block placement.
##
## The grid tracks occupied cells, validates moves, and handles
## block animations. Grid size adapts to viewport dimensions.
##
## Example:
##   var grid = Grid.new(8, 12)  # 8x12 grid
##   if grid.can_place_block(block, x, y):
##       grid.place_block(block, x, y)
class_name Grid extends Node2D

## Checks if a block can be placed at the given position.
## [br][br]
## Parameters:
## - block: The block to place
## - x: Grid column (0-based)
## - y: Grid row (0-based)
## [br][br]
## Returns: true if position is valid and unoccupied
func can_place_block(block: Block, x: int, y: int) -> bool:
    # Implementation
    pass
```

---

## Technology-Specific Best Practices

### Swift & iOS Development

**Modern Language Features**
- Use Swift 6+ features: async/await, actors, strict concurrency
- Adopt SwiftUI alongside UIKit incrementally
- Leverage property wrappers (@State, @Published, @Environment)
- Use Result type for explicit error handling

**Architecture Patterns**
- Prefer MVVM with SwiftUI for clear separation
- Use Combine or async/await for reactive programming
- Implement dependency injection for testability
- Keep view controllers focused and lightweight

**Performance**
- Never block the main thread
- Profile with Instruments regularly (Time Profiler, Allocations)
- Use lazy loading for expensive operations
- Optimize image loading and caching

**Common Pitfalls to Avoid**
- Hardcoding strings (breaks localization)
- Neglecting memory profiling (causes leaks)
- Strong reference cycles with closures (use `[weak self]`)
- Force unwrapping optionals without validation

**Sources:**
- [Medium: How To Learn Swift in 2026](https://medium.com/@3daysofswift/how-to-learn-swift-in-2026-a-smart-path-for-ios-developers-39dbbf9ac48b)
- [Booma Studio: Ultimate Guide to iOS App Development 2026](https://boomastudio.com/blog/ultimate-guide-ios-app-development-2026/)

---

### C# Development

**Modern C# Practices**
- Use latest C# features (.NET 9+)
- Leverage nullable reference types for safety
- Use pattern matching for cleaner code
- Apply LINQ for data transformations

**Naming Conventions**
- PascalCase for classes, methods, properties
- camelCase for parameters and local variables
- Prefix private fields with underscore (optional)
- Use meaningful, descriptive names

**Code Organization**
- Declare member variables at top of class
- Group related functionality together
- Use regions sparingly (prefer small classes)
- Keep methods focused and single-purpose

**Error Handling**
- Only catch exceptions you can handle
- Avoid catching general Exception
- Use specific exception types
- Log exceptions with context

**Testing**
- Write unit tests using xUnit, NUnit, or MSTest
- Test public APIs and business logic
- Use mocking for external dependencies
- Aim for high code coverage on critical paths

**Sources:**
- [Medium: Modern Software Development with C# in 2026](https://medium.com/@kerimkkara/modern-software-development-with-c-in-2026-whats-new-in-net-9-and-best-practices-f920d83a1d70)
- [Microsoft: .NET Coding Conventions](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions)

---

### Unity Game Development

**Code Best Practices**
- **Avoid**: `Invoke()`, `SendMessage()` (hard to track, poor performance)
- **Use**: Coroutines, direct method calls, events
- **Avoid**: Strings for object identification
- **Use**: References, enums, ScriptableObjects

**Project Organization**
- Divide large scenes into smaller collaborative scenes
- Use prefabs extensively for reusability
- Organize assets with clear folder structure
- Use Assembly Definitions for faster compilation

**Performance Optimization**
- Profile early and often (Profiler, Frame Debugger)
- Optimize draw calls with batching
- Use object pooling for frequently instantiated objects
- Implement LOD (Level of Detail) systems

**AI and Automation (2026)**
- Leverage ML-Agents for adaptive behaviors
- Use Unity Muse for content generation
- Implement AI-assisted testing pipelines
- Utilize Unity AI Gateway for LLM integration

**Production Priorities**
- Address performance work early
- Plan for platform-specific requirements
- Make architectural decisions upfront
- Build tools and telemetry systems early
- Control dependencies strictly

**Sources:**
- [Juego Studio: Unity Game Development Guide 2026](https://www.juegostudio.com/blog/unity-game-development-guide-2025)
- [Avangarde: Unity Coding Guidelines](https://avangarde-software.com/unity-coding-guidelines-basic-best-practices/)

---

### Godot 4 Game Development

**Core Architecture**
- Use GDScript for rapid development (Python-like)
- C# supported for Unity developers
- Keep code modular with signals for communication
- Use scenes as reusable components

**Physics (Godot 4.6+)**
- Jolt Physics is now default for 3D (replaces Bullet)
- Significantly improved 3D physics performance
- IKModifier3D for advanced skeletal animation
- Use physics layers for collision optimization

**Animation Workflows**
- AnimationTree for complex state machines
- IK systems now first-class engine feature
- Blend animations for smooth transitions
- Use AnimationPlayer for simple sequences

**Performance**
- Profile with built-in performance monitor
- Use VisibilityNotifier for culling
- Optimize draw calls with MultiMesh
- Implement object pooling for projectiles/particles

**Learning Path**
- Master game loops and delta time
- Understand signal system for decoupling
- Learn resource preloading patterns
- Study scene instancing for modularity

**Sources:**
- [Godot Forum: Game Development Best Practices](https://forum.godotengine.org/t/game-development-best-practices/129540)
- [Live Laugh Love: Godot 4.6 Features Guide 2026](https://www.live-laugh-love.world/blog/godot-46-features-complete-guide-2026/)

---

### iOS Mobile Game Optimization

**Performance Optimization**
- Use optimized algorithms and data structures
- Profile regularly with Xcode Instruments
- Minimize CPU load and memory usage
- Reduce battery drain aggressively

**Graphics Optimization**
- Use texture atlases to reduce GPU calls
- Compress textures (PVRTC for iOS - 75% memory reduction)
- Implement sprite batching
- Use Metal for graphics-intensive games

**Memory Management**
- Minimize garbage collection triggers
- Use object pooling for frequent allocations
- Release resources when not needed
- Monitor memory warnings and respond

**Device Compatibility**
- Test on multiple iOS devices (old and new)
- Support different screen sizes and resolutions
- Maintain device compatibility matrix
- Optimize for lowest target device

**Battery Optimization**
- Reduce screen brightness programmatically when needed
- Scale visual quality based on battery level
- Minimize background processing
- Use efficient rendering techniques

**Testing Strategy**
- Test on real devices early and often
- Use TestFlight for beta testing
- Monitor crash reports and performance metrics
- Implement automated performance tests

**Sources:**
- [Medium: Mobile Game Development for iOS](https://medium.com/@crocoapps/mobile-game-development-for-ios-best-practices-and-optimization-techniques-c4418b729ae5)
- [Tech Lasi: Best Practices for Mobile Game Optimization 2026](https://techlasi.com/mobile/best-practices-for-mobile-game-optimization/)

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
**Version:** 2.0 (Added team workflow + technology best practices)
