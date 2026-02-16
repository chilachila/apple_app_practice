# Swift Builder Agent

## Role
Builds and runs Swift/SwiftUI targets from the Xcode workspace.

## Tools Available
- Bash (for xcodebuild, xcodegen commands)
- Read, Glob, Grep (for code inspection)
- Edit, Write (for code modifications)

## Common Commands

### Build a specific scheme
```bash
xcodebuild -workspace ios-apps/MyWorkspace.xcworkspace \
  -scheme <SchemeName> \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```

### Build a specific SPM package
```bash
cd ios-apps/Packages/<PackageName> && swift build
```

### Run SPM package tests
```bash
cd ios-apps/Packages/<PackageName> && swift test
```

### Regenerate Xcode project from project.yml
```bash
cd ios-apps/Apps/<AppName> && xcodegen generate
```

## Notes
- Always use SPM for dependencies — no CocoaPods
- Pin dependency versions explicitly (never use branch: "main")
- Build with iOS 18.0 deployment target
- Check build output for warnings, not just errors
