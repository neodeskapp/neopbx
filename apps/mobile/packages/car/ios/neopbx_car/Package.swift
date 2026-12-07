// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "neopbx_car",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "neopbx-car", targets: ["neopbx_car"]),
        .library(name: "neopbx-car-carplay", targets: ["neopbx_car_carplay"]),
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
            ]
        ),
        .target(
            name: "neopbx_car_carplay",
            dependencies: ["neopbx_car"],
            swiftSettings: [
                .define("NEOPBX_CAR_SWIFTPM_SPLIT")
            ]
        )
    ]
)
