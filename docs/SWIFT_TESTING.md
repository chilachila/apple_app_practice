# Swift Testing Guide

Swift Testing is Apple's modern testing framework, available in Swift 5.9+ and fully integrated with Xcode 26.

---

## Overview

**Swift Testing** is an alternative/complement to XCTest with:
- Cleaner syntax using macros (`@Test`, `@Suite`)
- Better async/await support
- More expressive assertions (`#expect`, `#require`)
- Parallel test execution by default
- Tagging and organization

**XCTest** (our current framework) remains fully supported and is battle-tested.

**Recommendation:** Use XCTest for UI tests (XCUITest), Swift Testing for unit tests (optional).

---

## Current Project Status

### Existing Tests (XCTest)

- **CoreLogging:** 2 tests ✅
- **CoreAI:** 16 tests ✅
- **AIChatUITests:** 4 UI tests ✅

All use XCTest and work correctly. No migration needed.

---

## Swift Testing Syntax

### XCTest vs Swift Testing

**XCTest:**
```swift
import XCTest

final class MyTests: XCTestCase {
    func testExample() {
        XCTAssertEqual(2 + 2, 4)
    }
}
```

**Swift Testing:**
```swift
import Testing

@Suite("My Tests")
struct MyTests {
    @Test("Addition works")
    func addition() {
        #expect(2 + 2 == 4)
    }
}
```

---

## Adding Swift Testing to Packages

### 1. Update Package.swift

Add Swift Testing dependency:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MyPackage",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MyPackage", targets: ["MyPackage"])
    ],
    dependencies: [
        // No external dependency needed - Swift Testing is built-in
    ],
    targets: [
        .target(name: "MyPackage"),
        .testTarget(
            name: "MyPackageTests",
            dependencies: ["MyPackage"]
        )
    ]
)
```

### 2. Write Tests

Create `Tests/MyPackageTests/MyTests.swift`:

```swift
import Testing
@testable import MyPackage

@Suite("My Feature Tests")
struct MyFeatureTests {

    @Test("Basic functionality")
    func basicTest() {
        #expect(someFunction() == expectedValue)
    }

    @Test("Async operation")
    func asyncTest() async {
        let result = await asyncFunction()
        #expect(result != nil)
    }

    @Test("Error handling")
    func errorTest() {
        #expect(throws: MyError.self) {
            try throwingFunction()
        }
    }

    @Test(arguments: [1, 2, 3, 4, 5])
    func parameterizedTest(value: Int) {
        #expect(value > 0)
    }
}
```

### 3. Run Tests

```bash
cd ios-apps/Packages/MyPackage
swift test
```

---

## Assertions

### Swift Testing

| Assertion | Purpose |
|-----------|---------|
| `#expect(condition)` | Assert condition is true |
| `#expect(value == expected)` | Assert equality |
| `#expect(throws: Error.self) { }` | Assert throws specific error |
| `#require(optional)` | Unwrap or fail test |

### XCTest (for comparison)

| Assertion | Purpose |
|-----------|---------|
| `XCTAssertTrue(condition)` | Assert condition is true |
| `XCTAssertEqual(value, expected)` | Assert equality |
| `XCTAssertThrowsError { }` | Assert throws any error |
| `XCTUnwrap(optional)` | Unwrap or fail test |

---

## Migration Strategy

### Current Approach: Keep XCTest

**Pros:**
- Working and stable
- UI tests require XCUITest (XCTest-based)
- No migration effort needed

**Cons:**
- Slightly more verbose syntax

### Optional: Add Swift Testing for New Tests

**When to use Swift Testing:**
- New unit tests in packages
- Complex async testing
- Parameterized tests

**When to keep XCTest:**
- UI tests (required)
- Existing tests (don't fix what works)

---

## Example: Adding Swift Testing to CoreAI

If we wanted to add Swift Testing alongside existing XCTest:

```bash
cd ios-apps/Packages/CoreAI
```

Create `Tests/CoreAITests/SwiftTestingExample.swift`:

```swift
import Testing
@testable import CoreAI

@Suite("AIRouter Swift Testing Examples")
struct AIRouterSwiftTests {

    @Test("Router initialization")
    func routerInit() {
        let router = AIRouter()
        #expect(router.providers.isEmpty)
    }

    @Test("Privacy requirement validation")
    func privacyValidation() async {
        let router = AIRouter()
        router.addProvider(MockProvider(available: true, privacy: .onDevice))

        let request = AIRequest(
            prompt: "test",
            privacy: .requireOnDevice
        )

        #expect(throws: Never.self) {
            try await router.chat(request: request)
        }
    }
}
```

Run both test frameworks:

```bash
swift test  # Runs both XCTest and Swift Testing
```

---

## Resources

- [Swift Testing Documentation](https://developer.apple.com/documentation/testing)
- [WWDC 2024: Meet Swift Testing](https://developer.apple.com/wwdc24/10179)
- [Migration Guide](https://developer.apple.com/documentation/testing/migratingfromxctest)

---

## Decision

**For this project:** Continue using XCTest. Swift Testing is available if needed for future unit tests.

No action required - documentation only.
