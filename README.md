# Swisseph3 - Swift binding for Swiss Ephemeris 3

Swift package for the Swiss Ephemeris 3 of Astrodienst: compute
astrological charts with planets, houses and asteroids.

- Swiss Ephemeris version: **3.02.00** (the C library is compiled into the package)
- Thread safe by design: built on the state contexts of Swiss Ephemeris 3
- Swift 6 (swift-tools-version 6.0), macOS 10.15 or newer; tested on Linux
  (Swift 6.4.4), macOS 15 (Intel, Swift 6.1.2), macOS 26 (Apple
  Silicon, Swift 6.3.3) and iOS 26.5 (Simulator, Xcode 26.6)

> Status (18 Dec 2026): development state, not released.

## Installation

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
  .package(url: "https://github.com/aloistr/swisseph3-swift", from: "3.2.0"),
],
targets: [
  .target(name: "MyApp", dependencies: [
    .product(name: "Swisseph3", package: "swisseph3-swift"),
  ]),
]
```

The package version is the Swiss Ephemeris version: package 3.2.0 contains
Swiss Ephemeris 3.02.00.

## Calculating a chart

The usual planets, geocentric and tropical (the defaults), and the houses:

```swift
import Swisseph3

// birth time as UTC clock time -> Julian days (TT and UT1)
let eph = try Ephemeris()
let jd = try eph.utcToJd(DateTime(year: 1997, month: 9, day: 30, hour: 14))
let signs = ["Ari", "Tau", "Gem", "Cnc", "Leo", "Vir", "Lib", "Sco", "Sgr", "Cap", "Aqr", "Psc"]
// the usual planets: geocentric, tropical (the defaults)
let planets: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto, .meanNode]
for body in planets {
  let p = try eph.calcUT(jd.ut, body: body)
  let d = eph.splitDeg(p.longitude, options: [.zodiacal, .roundSeconds])
  let retro = p.longitudeSpeed < 0 ? " R" : ""
  print(eph.name(of: body), d.degrees, signs[d.sign], d.minutes, d.seconds, retro)
}
// houses: Placidus, Zollikon 47n20 8e35; cusps[1] = house 1 .. cusps[12]
let h = try eph.housesEx2(jd.ut, latitude: 47 + 20.0 / 60, longitude: 8 + 35.0 / 60, system: .placidus)
print("ASC", h.ascendant, "MC", h.mc)
for i in 1...12 { print(i, h.cusps[i]) }
```

- `longitude` is the ecliptic longitude in degrees (0 = 0 Aries); a
  negative `longitudeSpeed` means retrograde.
- House cusps are numbered as in the C library: `cusps[1]` is house 1 ..
  `cusps[12]` house 12, `cusps[0]` is 0.
- Julian days are in UT for the methods ending in `UT` and for houses, else
  in TT.
- Errors throw `SwissephError` with the error text of the C library.

## Asteroids

Chiron, Pholus, Ceres, Pallas, Juno and Vesta are built in and computed
like the planets:

```swift
let asteroids: [Body] = [.chiron, .pholus, .ceres, .pallas, .juno, .vesta]
for body in asteroids {
  let p = try eph.calcUT(jd.ut, body: body)
  print(eph.name(of: body), p.longitude)
}
```

## Example program

`Examples/ChartExample` prints a complete natal chart (planets, Placidus
houses, aspects); without arguments the Swiss Ephemeris birth chart, 30
Sep 1997, 14:00 UTC, Zollikon. Its output is the same as that of
`chart_example` of the other Swiss Ephemeris 3 bindings (Python, Node.js,
Rust, Dart):

```
swift run ChartExample [date [time [lat [lon [place]]]]]
swift run ChartExample 2000-01-01 12:00 51n30 0w07 London
```

## Dates and times

For a Swift `Date` (Foundation), e.g. the current time `Date()`,
`julianDays(from:)` gives the Julian days in UT1 and TT;
`date(fromJulianDayUT:)` converts a result back:

```swift
import Foundation

let now = try eph.julianDays(from: Date())
let moon = try eph.calcUT(now.ut, body: .moon)
print(eph.date(fromJulianDayUT: now.ut), moon.longitude)
```

The conversions use `swe_utc_to_jd` and `swe_jdut1_to_utc` (leap seconds,
Delta T; manual 9.2).

## Thread safety

Swiss Ephemeris 3 keeps all its state (ephemeris path, sidereal mode,
observer, open files, cached positions) in a *context*. An `Ephemeris`
owns one context; contexts are independent of each other.

- Create one `Ephemeris` per task or thread.
- A context must not be used by two threads at the same time. `Ephemeris`
  is therefore not `Sendable`: the Swift 6 compiler refuses to share one
  between concurrent tasks. It may be handed over to another task.
- The classic C functions without context, which keep their state per
  thread, are not part of this package's API.

```swift
let longitudes = try await withThrowingTaskGroup(of: Double.self) { group in
  for body in [Body.sun, .moon, .mars] {
    group.addTask {
      let eph = try Ephemeris()      // one context per task
      return try eph.calcUT(jd.ut, body: body).longitude
    }
  }
  var result: [Double] = []
  for try await lon in group { result.append(lon) }
  return result
}
```

## Ephemeris files

The planets of 1200 - 2400 CE, the built-in asteroids, the fixed stars and
the fictitious bodies need no files. Other years need the data files of
the Swiss Ephemeris 3 repository (`ephe/`); the built-in data is used when
the ephemeris path has no such file:

```swift
eph.setEphePath("/path/to/ephe")
```

## Other functions

The package wraps all functions of the C library: sidereal zodiac, fixed
stars, numbered asteroids, topocentric and heliocentric positions,
eclipses, risings and settings, heliacal events, crossings, orbital
elements and more. Each method names the C function it calls; the manuals
describe them: <https://www.astro.com/swisseph/swephprg3.htm> (programmer's
manual), <https://www.astro.com/swisseph/swisseph3.htm> (general
documentation).

## Documentation

API documentation of the current release:
<https://www.astro.com/swisseph/bindings/swift/documentation/swisseph3/>

It is built with DocC from the doc comments and the catalog
`Sources/Swisseph3/Swisseph3.docc`; `tools/build-docs.sh OUTDIR [BASE]`
builds it as a static website.

## Building and testing

```
swift build
swift test
```

The C library is compiled from the sources of the Swiss Ephemeris 3
release, copied into `Sources/_CSwisseph3/swisseph3` by
`tools/import-se.sh` (repository, tag and commit in
`Sources/_CSwisseph3/SE_SOURCE`); `tools/gen-constants.sh` generates the
Swift constants from `swephexp.h`.

## License

As the Swiss Ephemeris itself: dual license, either the GNU Affero
General Public License (AGPL) or the Swiss Ephemeris Professional License;
see the file `LICENSE`.
