// swift-tools-version: 6.2

import Foundation
import PackageDescription

let hasLocalTests = FileManager.default.fileExists(atPath: "Tests/ThinkTankCoreTests")

var packageTargets: [Target] = [
    .target(
        name: "ThinkTankCore"
    ),
    .executableTarget(
        name: "ThinkTank",
        dependencies: ["ThinkTankCore"]
    ),
]

if hasLocalTests {
    packageTargets.append(
        .testTarget(
            name: "ThinkTankCoreTests",
            dependencies: ["ThinkTankCore"]
        )
    )
}

let package = Package(
    name: "ThinkTank",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "ThinkTankCore",
            targets: ["ThinkTankCore"]
        ),
        .executable(
            name: "ThinkTank",
            targets: ["ThinkTank"]
        ),
    ],
    targets: packageTargets
)
