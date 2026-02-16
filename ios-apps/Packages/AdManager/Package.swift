// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name : "AdManager" ,
    platforms : [
        .iOS(.v18) ,
        .macOS(.v15) ,
    ] ,
    products : [
        .library(name : "AdManager" , targets : ["AdManager"]) ,
    ] ,
    targets : [
        .target(name : "AdManager") ,
        .testTarget(name : "AdManagerTests" , dependencies : ["AdManager"]) ,
    ]
)
