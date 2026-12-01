// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "subtraction",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Subtraction", targets: ["Subtraction"]),

        .library(name: "Subtraction Foundation Integration", targets: ["Subtraction Foundation Integration"]),
        .library(name: "Subtraction Test Support", targets: ["Subtraction Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/addition", branch: "main"),
        .package(url: "https://github.com/rule-codes/polarity", branch: "main"),
    ],
    targets: [
        .target(
            name: "Subtraction",
            dependencies: [
                .product(name: "Addition", package: "addition"),
                .product(name: "Polarity", package: "polarity"),
            ],
            path: "Sources/Subtraction"
        ),

        .target(
            name: "Subtraction Foundation Integration",
            dependencies: [
                .target(name: "Subtraction")
            ],
            path: "Sources/Subtraction Foundation Integration"
        ),
        .target(
            name: "Subtraction Test Support",
            dependencies: [
                .target(name: "Subtraction")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Subtraction Tests",
            dependencies: [
                .target(name: "Subtraction"),
                .product(name: "Polarity", package: "polarity"),
                .target(name: "Subtraction Test Support"),
            ],
            path: "Tests/Subtraction Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
