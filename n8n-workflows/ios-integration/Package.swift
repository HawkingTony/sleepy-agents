// swift-tools-version: 5.9
// Package.swift - Swift Package Manager configuration
// Déménagement Express Québec - iOS SDK

import PackageDescription

let package = Package(
    name: "DemenagementExpressSDK",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "DemenagementExpressSDK",
            targets: ["DemenagementExpressSDK"]
        ),
    ],
    dependencies: [
        // Dépendances externes si nécessaire
        // Exemple: .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0"),
    ],
    targets: [
        .target(
            name: "DemenagementExpressSDK",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "DemenagementExpressSDKTests",
            dependencies: ["DemenagementExpressSDK"],
            path: "Tests"
        ),
    ]
)
