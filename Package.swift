// swift-tools-version: 6.1

import PackageDescription

let macroTargets: [Target] = [
    .target(
        name: "AppIntentsMacros",
        dependencies: [
            "OpenAppleMacrosBase",
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
        ],
    ),
    .target(
        name: "FoundationMacros",
        dependencies: [
            "OpenAppleMacrosBase",
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
            .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
            .product(name: "SwiftIfConfig", package: "swift-syntax"),
        ],
        exclude: [
            "Vendored/LICENSE.md",
            "Vendored/NOTICE.txt",
            "Vendored/REF",
        ],
        swiftSettings: [
            // explicitly enable the mode where we codegen for Apple Foundation
            .define("FOUNDATION_FRAMEWORK"),
        ],
    ),
    .target(
        name: "FoundationModelsMacros",
        dependencies: [
            "OpenAppleMacrosBase",
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
        ],
    ),
    .target(
        name: "PreviewsMacros",
        dependencies: ["OpenAppleMacrosBase"],
    ),
    .target(
        name: "SwiftDataMacros",
        dependencies: [
            "OpenAppleMacrosBase",
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
        ],
    ),
    .target(
        name: "SwiftUIMacros",
        dependencies: [
            "OpenAppleMacrosBase",
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
        ],
    ),
]

let macroDependencies = macroTargets.map {
    Target.Dependency.byName(name: $0.name)
}

let package = Package(
    name: "OpenAppleMacros",
    platforms: [
        .macOS(.v10_15),
    ],
    products: [
        .library(
            name: "OpenAppleMacrosKit",
            targets: ["OpenAppleMacrosKit"]
        ),
        .executable(
            name: "OpenAppleMacrosServer",
            targets: ["OpenAppleMacrosServer"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "604.0.0"),
    ],
    targets: [
        .target(
            name: "OpenAppleMacrosBase",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "_SwiftCompilerPluginMessageHandling", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "OpenAppleMacrosKit",
            dependencies: [
                "OpenAppleMacrosBase",
                .product(name: "_SwiftCompilerPluginMessageHandling", package: "swift-syntax"),
            ] + macroDependencies
        ),
        .executableTarget(
            name: "OpenAppleMacrosServer",
            dependencies: [
                "OpenAppleMacrosKit",
            ]
        ),
        .testTarget(
            name: "AppIntentsMacrosTests",
            dependencies: [
                "AppIntentsMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ] + macroTargets
)
