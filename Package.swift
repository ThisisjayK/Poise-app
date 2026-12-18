// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Poise",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "PoiseCore",
            targets: ["PoiseCore"]
        ),
        .executable(
            name: "Poise",
            targets: ["PoiseApp"]
        ),
        .executable(
            name: "PoiseEvals",
            targets: ["PoiseEvals"]
        )
    ],
    targets: [
        .target(
            name: "PoiseCore",
            path: "Sources/PoiseCore"
        ),
        .executableTarget(
            name: "PoiseApp",
            dependencies: ["PoiseCore"],
            path: "Sources/PoiseApp",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ScreenCaptureKit"),
                .linkedFramework("Speech"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreMedia"),
                .linkedFramework("Carbon")
            ]
        ),
        .executableTarget(
            name: "PoiseEvals",
            dependencies: ["PoiseCore"],
            path: "Sources/PoiseEvals"
        ),
        .testTarget(
            name: "PoiseCoreTests",
            dependencies: ["PoiseCore"],
            path: "Tests/PoiseCoreTests"
        )
    ]
)
