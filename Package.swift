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
        .library(name: "Windows", targets: ["Windows"]),
        .library(name: "Windows Kernel Descriptor", targets: ["Windows Kernel Descriptor"]),
        .library(name: "Windows Kernel File", targets: ["Windows Kernel File"]),
        .library(name: "Windows Kernel Directory", targets: ["Windows Kernel Directory"]),
        .library(name: "Windows Kernel Lock", targets: ["Windows Kernel Lock"]),
        .library(name: "Windows Kernel Socket", targets: ["Windows Kernel Socket"]),
        .library(name: "Windows Kernel Process", targets: ["Windows Kernel Process"]),
        .library(name: "Windows Kernel Thread", targets: ["Windows Kernel Thread"]),
        .library(name: "Windows Kernel Completion", targets: ["Windows Kernel Completion"]),
        .library(name: "Windows Kernel Environment", targets: ["Windows Kernel Environment"]),
        .library(name: "Windows Kernel System", targets: ["Windows Kernel System"]),
        .library(name: "Windows Kernel Glob", targets: ["Windows Kernel Glob"]),
        .library(name: "Windows Kernel Identity", targets: ["Windows Kernel Identity"]),
    ],
    traits: [
        .trait(name: "Glob", description: "Glob pattern matching over the file system (Windows Kernel Glob)"),
        .trait(name: "Socket", description: "Sockets, whose byte counts are a Cardinal, and their completion port (Windows Kernel Socket, Windows Kernel Completion)"),
        .trait(name: "Random", description: "Random.fill from the system generator (Windows Kernel System)"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/string", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/microsoft-windows-32",
            branch: "main",
            traits: [
                "Kernel", "Clock", "Directory", "File", "Environment", "System", "StandardLibraryExtensions",
                .trait(name: "IO", condition: .when(traits: ["Socket"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/glob",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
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
    ],
    targets: [

        .target(
            name: "Windows",
            dependencies: [
                .product(name: "Error", package: "error"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Descriptor",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Error", package: "error"),
                .product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel File",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Path", package: "path"),
                .product(name: "String", package: "string"),
                .product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Directory",
            dependencies: [
                .target(name: "Windows"),
                .target(name: "Windows Kernel Descriptor"),
                .product(name: "String", package: "string"),
                .product(name: "Microsoft Windows 32 Kernel Directory", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Lock",
            dependencies: [
                .target(name: "Windows"),
                .target(name: "Windows Kernel Descriptor"),
                .product(name: "Microsoft Windows 32 Kernel Lock", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Socket",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions", condition: .when(traits: ["Socket"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Socket"])),
                .target(name: "Windows"),
                .target(name: "Windows Kernel Descriptor"),
                .product(name: "Microsoft Windows 32 Kernel Socket", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
            ]
        ),

        .target(
            name: "Windows Kernel Process",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Microsoft Windows 32 Kernel Process", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Thread",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32"),
                .product(name: "Microsoft Windows 32 Kernel System", package: "microsoft-windows-32"),
                .product(name: "Microsoft Windows 32 Kernel Thread", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel Completion",
            dependencies: [
                .target(name: "Windows"),
                .target(name: "Windows Kernel Descriptor"),
                .target(name: "Windows Kernel File"),
                .target(name: "Windows Kernel Socket"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Socket"])),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Socket"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Socket"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel Clock", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel IO", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel Socket", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
            ]
        ),

        .target(
            name: "Windows Kernel Environment",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Microsoft Windows 32 Kernel Environment", package: "microsoft-windows-32"),
            ]
        ),

        .target(
            name: "Windows Kernel System",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Random", package: "random", condition: .when(traits: ["Random"])),
                .product(name: "Microsoft Windows 32 Kernel System", package: "microsoft-windows-32", condition: .when(traits: ["Random"])),
            ]
        ),

        .target(
            name: "Windows Kernel Glob",
            dependencies: [
                .product(name: "String", package: "string", condition: .when(traits: ["Glob"])),
                .target(name: "Windows"),
                .product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32", condition: .when(traits: ["Glob"])),
                .product(name: "Glob", package: "glob", condition: .when(traits: ["Glob"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Glob"])),
            ]
        ),

        .target(
            name: "Windows Kernel Identity",
            dependencies: [
                .target(name: "Windows"),
                .product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32"),
            ]
        ),

        .testTarget(
            name: "Windows Kernel File Tests",
            dependencies: [
                .target(name: "Windows Kernel File"),
                .product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32"),
            ]
        ),

        .testTarget(
            name: "Windows Kernel Completion Tests",
            dependencies: [
                .target(name: "Windows"),
                .target(name: "Windows Kernel Completion"),
                .target(name: "Windows Kernel File"),
                .target(name: "Windows Kernel Socket"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Socket"])),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Socket"])),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Socket"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Socket"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel Clock", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
                .product(name: "Microsoft Windows 32 Kernel Socket", package: "microsoft-windows-32", condition: .when(traits: ["Socket"])),
            ]
        ),

        .testTarget(
            name: "Windows Kernel Thread Tests",
            dependencies: [
                .target(name: "Windows"),
                .target(name: "Windows Kernel Thread"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),

        .testTarget(
            name: "Windows Kernel Glob Tests",
            dependencies: [
                .target(name: "Windows Kernel Glob"),
                .product(name: "Glob", package: "glob", condition: .when(traits: ["Glob"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Glob"])),
            ]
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
