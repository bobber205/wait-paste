// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WaitPaste",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "WaitPaste", targets: ["WaitPaste"])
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
        .testTarget(
            name: "WaitPasteTests",
            dependencies: ["WaitPasteCore"]
        )
    ]
)
