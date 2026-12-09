// swift-tools-version: 6.2
import PackageDescription
import Foundation

// Safe build: only the search engine library. The command-line tool and the MCP
// server (and its third-party SDK) were removed, so the package has no external
// dependencies.
var targets: [Target] = [
    .target(name: "IndexCore"),
]
if FileManager.default.fileExists(atPath: "Tests/IndexCoreTests") {
    targets.append(.testTarget(name: "IndexCoreTests", dependencies: ["IndexCore"]))
}

let package = Package(
    name: "IndexCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "IndexCore", targets: ["IndexCore"]),
    ],
    targets: targets
)
