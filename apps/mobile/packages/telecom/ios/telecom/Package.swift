// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "telecom",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .library(name: "telecom", targets: ["telecom"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "telecom",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
