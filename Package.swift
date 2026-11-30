// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WasmClient",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "WasmClient", targets: ["WasmClient"]),
        .library(name: "WasmClientLive", targets: ["WasmClientLive"]),
        .library(name: "WasmClientWebKit", targets: ["WasmClientWebKit"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/swift-dependencies.git",
            from: "1.9.0"
        ),
        // Exact pin keeps sibling FlowKit consumers on one shared engine build.
        .package(
            url: "https://github.com/mahainc/flow-kit.git",
            exact: "1.2.67-27.2-ffi"
        ),
        // FlowKit 1.2.67 embeds SwiftProtobuf 1.38.1; 1.40.0 changed AnyMessageStorage's
        // layout, so unpacking a FlowKit-built Any crashes. Move this range with FlowKit.
        .package(
            url: "https://github.com/apple/swift-protobuf.git",
            "1.38.1"..<"1.40.0"
        ),
    ],
    targets: [
        .target(
            name: "WasmClient",
            dependencies: [
                .product(name: "Dependencies", package: "swift-dependencies"),
                .product(name: "DependenciesMacros", package: "swift-dependencies"),
            ]
        ),
        .target(
            name: "WasmClientLive",
            dependencies: [
                .product(name: "Dependencies", package: "swift-dependencies"),
                .product(name: "FlowKit", package: "flow-kit"),
                .product(name: "SwiftProtobuf", package: "swift-protobuf"),
                "WasmClient",
            ]
        ),
        .target(
            name: "WasmClientWebKit",
            dependencies: [
                .product(name: "FlowKit", package: "flow-kit"),
                // FlowKit's binary swiftmodule declares a module dependency on
                // SwiftProtobuf; under explicit-modules builds every target that
                // imports FlowKit must resolve it, even though this target's own
                // source only imports FlowKit + WebKit.
                .product(name: "SwiftProtobuf", package: "swift-protobuf"),
            ]
        ),
        .testTarget(
            name: "WasmClientTests",
            dependencies: [
                "WasmClient",
                .product(name: "Dependencies", package: "swift-dependencies"),
            ]
        ),
        .testTarget(
            name: "WasmClientLiveTests",
            dependencies: [
                "WasmClient",
                "WasmClientLive",
                .product(name: "Dependencies", package: "swift-dependencies"),
            ]
        ),
    ]
)
