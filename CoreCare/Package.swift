// swift-tools-version:5.9
// CoreCare: Amandas eget verktyg för Mac-vård.
// Öppna den här filen i Xcode och tryck på ▶ (Cmd + R) för att starta appen.
import PackageDescription

let package = Package(
    name: "CoreCare",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "CoreCare", path: "Sources/CoreCare")
    ]
)
