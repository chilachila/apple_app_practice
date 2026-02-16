// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name : "CoreLogging" ,
    platforms : [
        .iOS(.v18) ,
        .macOS(.v15) ,
    ] ,
    products : [
        .library(name : "CoreLogging" , targets : ["CoreLogging"]) ,
    ] ,
    targets : [
        .target(name : "CoreLogging") ,
        .testTarget(name : "CoreLoggingTests" , dependencies : ["CoreLogging"]) ,
    ]
)
