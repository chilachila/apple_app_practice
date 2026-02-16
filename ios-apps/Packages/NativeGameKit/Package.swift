// swift-tools-version: 6.0
import PackageDescription

// NOTE: This package is a placeholder pending the game engine decision
// (Godot vs Unity comparison). If an external engine wins, this package
// may never be fully implemented. Minimal cost to keep as skeleton.

let package = Package(
    name : "NativeGameKit" ,
    platforms : [
        .iOS(.v18) ,
        .macOS(.v15) ,
    ] ,
    products : [
        .library(name : "NativeGameKit" , targets : ["NativeGameKit"]) ,
    ] ,
    targets : [
        .target(name : "NativeGameKit") ,
        .testTarget(name : "NativeGameKitTests" , dependencies : ["NativeGameKit"]) ,
    ]
)
