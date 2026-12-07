// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "neopbx_car",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "neopbx-car", targets: ["neopbx_car"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "neopbx_car",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ],
            linkerSettings: [
                .linkedFramework("CarPlay", .when(platforms: [.iOS])),
                .linkedFramework("Intents", .when(platforms: [.iOS]))
            ]
        )
    ]
)
