// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "ondato_flutter_screen_recorder",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "ondato-flutter-screen-recorder", targets: ["ondato_flutter_screen_recorder"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/ondato/ondato-sdk-ios.git", exact: "3.7.0")
    ],
    targets: [
        .target(
            name: "ondato_flutter_screen_recorder",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "OndatoScreenRecorder", package: "ondato-sdk-ios")
            ]
        )
    ]
)
