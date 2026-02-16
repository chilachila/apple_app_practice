// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name : "CoreAI" ,
    platforms : [
        .iOS(.v18) ,
        .macOS(.v15) ,
    ] ,
    products : [
        .library(name : "CoreAI" , targets : ["CoreAI"]) ,
    ] ,
    dependencies : [
        .package(path : "../CoreLogging") ,
    ] ,
    targets : [
        .target(
            name : "CoreAI" ,
            dependencies : ["CoreLogging"]
        ) ,
        .testTarget(
            name : "CoreAITests" ,
            dependencies : ["CoreAI"]
        ) ,
    ]
)
