// swift-tools-version: 6.2
import PackageDescription

// Bouba's domain: plain value types and pure rules.
// No SwiftUI, UIKit or network code belongs here.
let package = Package(
    name: "BoubaDomain",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "BoubaDomain", targets: ["BoubaDomain"]),
    ],
    targets: [
        .target(name: "BoubaDomain"),
        .testTarget(name: "BoubaDomainTests", dependencies: ["BoubaDomain"]),
    ]
)
