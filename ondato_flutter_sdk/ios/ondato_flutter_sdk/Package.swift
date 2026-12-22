// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "ondato_flutter_sdk",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "ondato-flutter-sdk", targets: ["ondato_flutter_sdk"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/ondato/ondato-sdk-ios.git", exact: "3.7.0")
    ],
    targets: [
        .target(
            name: "ondato_flutter_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "OndatoSDK", package: "ondato-sdk-ios")
            ]
        )
    ]
)
