// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RetroMac",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.7.0"),
    ],
    targets: [
        .target(
            name: "SkyLightBridge",
            path: "Sources/SkyLightBridge",
            publicHeadersPath: "include"
        ),
        .executableTarget(
            name: "RetroMac",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle"),
                "SkyLightBridge",
            ],
            path: "Sources",
            exclude: ["CameraExtension", "DALPlugin", "SkyLightBridge"],
            resources: [
                .copy("../Resources/Themes"),
                .copy("../Resources/TV"),
                .copy("../Resources/Widgets"),
                .copy("../Resources/Savers"),
                .copy("../Resources/Chrome")
            ],
            swiftSettings: [
                // The original code predates Swift's strict concurrency checking and has
                // no Sendable annotations. Newer toolchains (as used by the CI runner)
                // default to stricter checks and turn many previously-fine patterns
                // (e.g. capturing a 'var' in a Timer/Task closure) into hard errors.
                // "minimal" restores the old, permissive Swift 5 behavior.
                .unsafeFlags(["-strict-concurrency=minimal"])
            ],
            linkerSettings: [
                .linkedFramework("Metal"),
                .linkedFramework("MetalKit"),
                .linkedFramework("MetalPerformanceShaders"),
                .linkedFramework("ScreenCaptureKit"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ServiceManagement"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("IOSurface"),
                .linkedFramework("SystemExtensions"),
                .linkedFramework("WebKit"),
                // Private WindowServer framework for per-window borders (SkyLightBridge).
                .unsafeFlags(["-F", "/System/Library/PrivateFrameworks", "-framework", "SkyLight"]),
            ]
        ),
        .executableTarget(
            name: "RetroMacCameraExtension",
            path: "Sources/CameraExtension",
            swiftSettings: [
                .unsafeFlags(["-strict-concurrency=minimal"])
            ],
            linkerSettings: [
                .linkedFramework("CoreMediaIO"),
                .linkedFramework("CoreMedia"),
                .linkedFramework("CoreVideo"),
                .linkedFramework("IOSurface"),
                .linkedFramework("Foundation"),
            ]
        ),
        .testTarget(
            name: "RetroMacTests",
            dependencies: ["RetroMac"],
            path: "Tests/RetroMacTests"
        ),
    ]
)
