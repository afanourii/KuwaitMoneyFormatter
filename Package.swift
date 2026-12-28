// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KuwaitMoneyFormatter",
    platforms: [.iOS(.v13), .macOS(.v10_15)],
    products: [
        .library(name: "KuwaitMoneyFormatter", targets: ["KuwaitMoneyFormatter"])
    ],
    targets: [
        .target(name: "KuwaitMoneyFormatter"),
        .testTarget(name: "KuwaitMoneyFormatterTests", dependencies: ["KuwaitMoneyFormatter"])
    ]
)
