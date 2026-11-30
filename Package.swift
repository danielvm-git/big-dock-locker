// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DockLocker",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "DockLocker",
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Info.plist"
                ])
            ]
        ),
        .testTarget(
            name: "DockLockerTests",
            dependencies: ["DockLocker"]
        )
    ]
)
