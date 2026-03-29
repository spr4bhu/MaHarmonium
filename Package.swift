// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MaHarmonium",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MaHarmonium",
            path: "MaHarmonium",
            exclude: ["Resources/lid_angle_stream.py", "Info.plist", "MaHarmonium.entitlements"],
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("AudioToolbox"),
                .linkedFramework("AppKit"),
                .linkedFramework("Carbon"),
            ]
        )
    ]
)
