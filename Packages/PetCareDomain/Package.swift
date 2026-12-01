// swift-tools-version: 6.2
import PackageDescription

// The pet-care domain: plain value types and pure rules.
// No SwiftUI, UIKit or network code belongs here.
let package = Package(
    name: "PetCareDomain",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "PetCareDomain", targets: ["PetCareDomain"]),
    ],
    targets: [
        .target(name: "PetCareDomain"),
        .testTarget(name: "PetCareDomainTests", dependencies: ["PetCareDomain"]),
    ]
)
