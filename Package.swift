// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClipboardBoard",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ClipboardBoard",
            path: "Sources"
        )
    ]
)
