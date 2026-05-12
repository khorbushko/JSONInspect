// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "JSONInspector",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(name: "JSONInspector", targets: ["JSONInspector"])
    ],
    targets: [
        .target(name: "JSONInspector"),
        .testTarget(name: "JSONInspectorTests", dependencies: ["JSONInspector"])
    ]
)
