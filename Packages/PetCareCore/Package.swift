// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PetCareCore",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "PetCareCore", targets: ["PetCareCore"]),
    ],
    targets: [
        .target(name: "PetCareCore"),
        .testTarget(name: "PetCareCoreTests", dependencies: ["PetCareCore"]),
    ]
)
