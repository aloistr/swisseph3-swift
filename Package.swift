// swift-tools-version:6.0
// Swisseph3: Swift binding for Swiss Ephemeris 3 (SE 3.02.00).
import PackageDescription
// the C library: SWEOBJ of the SE3 makefile (3.02.00), compiled from the
// swisseph3 sources copied by tools/import-se.sh from a release tag into
// Sources/_CSwisseph3/swisseph3 (SE_SOURCE: tag and commit)
let seSources = [
  "swecl.c", "sweph.c", "swephlib.c", "swejpl.c", "swemmoon.c", "swemplan.c",
  "swedate.c", "swehouse.c", "swehel.c", "swecross.c", "swefixstar.c",
  "swesid.c", "swefile.c", "sweapp.c", "sepl_18.c", "sepl_12.c",
  // built-in data of sefstars.txt and seorbel.txt (since 3.02.00)
  "sefstars_dat.c", "seorbel_dat.c",
].map { "swisseph3/" + $0 }
let package = Package(
  name: "Swisseph3",
  // swift-testing (the tests) needs Swift concurrency, available from
  // macOS 10.15 (compiler errors on macOS 15.8.3 / Swift 6.1.2 without it,
  // 18-dec-2026)
  platforms: [
    .macOS(.v10_15),
  ],
  products: [
    .library(name: "Swisseph3", targets: ["Swisseph3"]),
  ],
  targets: [
    // the SE3 C library; not a product: its functions without context
    // are not part of the API (thread safety by design)
    .target(
      name: "_CSwisseph3",
      exclude: ["SE_SOURCE"],
      sources: seSources,
      publicHeadersPath: "include",
      cSettings: [
        .headerSearchPath("swisseph3"),
      ],
      linkerSettings: [
        // libm; libdl for dladdr() in swe_get_library_path (the SE3
        // makefile links -lm -ldl)
        .linkedLibrary("m", .when(platforms: [.linux, .android])),
        .linkedLibrary("dl", .when(platforms: [.linux, .android])),
      ]
    ),
    // Swift API
    .target(
      name: "Swisseph3",
      dependencies: ["_CSwisseph3"]
    ),
    .testTarget(
      name: "Swisseph3Tests",
      dependencies: ["Swisseph3"]
    ),
    // example program (not a product): swift run ChartExample
    .executableTarget(
      name: "ChartExample",
      dependencies: ["Swisseph3"],
      path: "Examples/ChartExample"
    ),
    // compares its chart with chart_example.txt of the other bindings
    .testTarget(
      name: "ChartExampleTests",
      dependencies: ["ChartExample"],
      exclude: ["chart_example.txt"]
    ),
  ]
)
