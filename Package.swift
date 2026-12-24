// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Klean",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Klean", targets: ["Klean"])
    ],
    dependencies: [
        .package(url: "https://github.com/tmandry/AXSwift.git", exact: "0.3.2"),
        .package(url: "https://github.com/buh/CompactSlider.git", exact: "1.1.6"),
        .package(url: "https://github.com/ukushu/Ifrit.git", exact: "2.0.3")
    ],
    targets: [
        .executableTarget(
            name: "Klean",
            dependencies: [
                .product(name: "AXSwift", package: "AXSwift"),
                .product(name: "CompactSlider", package: "CompactSlider"),
                .product(name: "Ifrit", package: "Ifrit")
            ],
            path: "Klean",
            resources: [
                .process("BrandResources")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
