// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "ondato_flutter_document_autoresolver",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "ondato-flutter-document-autoresolver", targets: ["ondato_flutter_document_autoresolver"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/ondato/ondato-sdk-ios.git", exact: "3.7.0")
    ],
    targets: [
        .target(
            name: "ondato_flutter_document_autoresolver",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "OndatoAutocapture", package: "ondato-sdk-ios")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy"),
            ]
        )
    ]
)
