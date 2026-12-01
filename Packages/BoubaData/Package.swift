// swift-tools-version: 6.2
import PackageDescription

// Bouba's data layer: repository protocols and their implementations.
// Today only an in-memory one, seeded with sample pets; Supabase comes later.
let package = Package(
    name: "BoubaData",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "BoubaData", targets: ["BoubaData"]),
    ],
    dependencies: [
        .package(path: "../BoubaDomain"),
    ],
    targets: [
        .target(name: "BoubaData", dependencies: ["BoubaDomain"]),
        .testTarget(name: "BoubaDataTests", dependencies: ["BoubaData"]),
    ]
)
