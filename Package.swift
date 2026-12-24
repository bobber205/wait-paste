// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WaitPaste",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "WaitPaste", targets: ["WaitPaste"]),
        .executable(name: "WaitPasteOCRHelper", targets: ["WaitPasteOCRHelper"])
    ],
    targets: [
        .target(
            name: "WaitPasteCore",
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .executableTarget(
            name: "WaitPaste",
            dependencies: ["WaitPasteCore"]
        ),
        .executableTarget(
            name: "WaitPasteOCRHelper"
        ),
        .testTarget(
            name: "WaitPasteTests",
            dependencies: ["WaitPasteCore"]
        )
    ]
)
