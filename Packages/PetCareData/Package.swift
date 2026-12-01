// swift-tools-version: 6.2
import PackageDescription

// The data layer: repository protocols and their implementations.
// Today only an in-memory one, seeded with sample pets; Supabase comes later.
let package = Package(
    name: "PetCareData",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "PetCareData", targets: ["PetCareData"]),
    ],
    dependencies: [
        .package(path: "../PetCareDomain"),
    ],
    targets: [
        .target(name: "PetCareData", dependencies: ["PetCareDomain"]),
        .testTarget(name: "PetCareDataTests", dependencies: ["PetCareData"]),
    ]
)
