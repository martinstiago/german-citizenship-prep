// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Einbuergerungstest",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        // xtool wants exactly one library product: the app.
        .library(
            name: "Einbuergerungstest",
            targets: ["Einbuergerungstest"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/hotwired/hotwire-native-ios", exact: "1.3.1"),
    ],
    targets: [
        .target(
            name: "Einbuergerungstest",
            dependencies: [
                .product(name: "HotwireNative", package: "hotwire-native-ios"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
