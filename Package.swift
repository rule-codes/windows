// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "windows",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Windows Kernel",
            targets: ["Windows Kernel"]
        ),
        .library(
            name: "Windows Kernel Descriptor",
            targets: ["Windows Kernel Descriptor"]
        ),
        .library(
            name: "Windows Kernel Socket",
            targets: ["Windows Kernel Socket"]
        ),
        .library(
            name: "Windows Kernel Clock",
            targets: ["Windows Kernel Clock"]
        ),
        .library(
            name: "Windows Kernel File",
            targets: ["Windows Kernel File"]
        ),
        .library(
            name: "Windows Kernel Lock",
            targets: ["Windows Kernel Lock"]
        ),
        .library(
            name: "Windows Kernel Thread",
            targets: ["Windows Kernel Thread"]
        ),
        .library(
            name: "Windows Kernel Process",
            targets: ["Windows Kernel Process"]
        ),
        .library(
            name: "Windows Test Support",
            targets: ["Windows Test Support"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/microsoft-windows-32", branch: "main"),

        .package(
            url: "https://github.com/rule-codes/glob",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/random",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/clock",
            branch: "main"
        ),
    ],
    targets: [

        .target(
            name: "Windows Kernel Descriptor",
            dependencies: [
                .product(name: "Windows 32 Kernel", package: "microsoft-windows-32"),
                .product(name: "Error", package: "error"),
            ]
        ),
        .target(
            name: "Windows Kernel",
            dependencies: [
                .target(name: "Windows Kernel Descriptor"),
                .product(name: "Windows 32 Kernel", package: "microsoft-windows-32"),
                .product(name: "Windows 32 Kernel File", package: "microsoft-windows-32"),
                .product(name: "Glob", package: "glob"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Random", package: "random"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Windows Kernel Socket",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Windows Kernel"),
                .target(name: "Windows Kernel Descriptor"),
                .product(name: "Windows 32 Kernel Socket", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Clock",
            dependencies: [
                .product(name: "Windows 32 Kernel Clock", package: "microsoft-windows-32")
            ]
        ),

        .target(
            name: "Windows Kernel File",
            dependencies: [
                .target(name: "Windows Kernel"),
                .product(name: "Windows 32 Kernel File", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Lock",
            dependencies: [
                .target(name: "Windows Kernel"),

                .product(name: "Windows 32 Kernel Lock", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Thread",
            dependencies: [
                .target(name: "Windows Kernel"),
                .product(name: "Windows 32 Kernel", package: "microsoft-windows-32"),
                .product(name: "Windows 32 Kernel Thread", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Process",
            dependencies: [
                .target(name: "Windows Kernel"),
                .product(name: "Windows 32 Kernel Process", package: "microsoft-windows-32"),
            ]
        ),
        .target(
            name: "Windows Test Support",
            dependencies: [
                .target(name: "Windows Kernel")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Windows Kernel File Tests",
            dependencies: [
                .target(name: "Windows Kernel File"),
                .product(name: "Windows 32 Kernel File", package: "microsoft-windows-32"),
            ]
        ),
        .testTarget(
            name: "Windows Kernel Tests",
            dependencies: [
                .target(name: "Windows Kernel"),

                .product(name: "Glob", package: "glob"),

                .product(name: "Path", package: "path"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
