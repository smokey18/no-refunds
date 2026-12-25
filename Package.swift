// swift-tools-version: 6.2
import PackageDescription

let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "NoRefunds",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "NoRefunds", swiftSettings: settings),
        .testTarget(name: "NoRefundsTests", dependencies: ["NoRefunds"], swiftSettings: settings),
    ]
)
