# Swisseph3 - Swift binding for Swiss Ephemeris 3

Swift package for the Swiss Ephemeris 3 of Astrodienst: planets, Moon,
asteroids, fixed stars, houses, eclipses, risings and settings, heliacal
events, crossings, Delta T and time conversion.

- Swiss Ephemeris version: **3.02.00** (the C library is compiled into the package)
- Thread safe by design: built on the state contexts of Swiss Ephemeris 3
- Swift 6 (swift-tools-version 6.0); tested on Linux with Swift 6.4.4

> Status (16 Dec 2026): development state, not released.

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

## Example

```swift
import Foundation
import Swisseph3

let eph = try Ephemeris()
let tjd = Swisseph.julday(year: 2000, month: 1, day: 1, hour: 12)
// Sun, ecliptic longitude, latitude, distance and speeds
let sun = try eph.calcUT(tjd, body: .sun)
print(sun.longitude, sun.longitudeSpeed)   // 280.3689185...
// houses (Placidus) for Zurich
let h = try eph.housesEx2(tjd, latitude: 47.38, longitude: 8.54, system: .placidus)
print(h.cusps[1], h.mc)              // cusp of house 1 (= ascendant), MC
// next sunrise
let zurich = GeoPos(longitude: 8.54, latitude: 47.38, altitude: 400)
if let rise = try eph.riseTrans(tjd, of: .body(.sun), event: .rise, geo: zurich) {
  print(Swisseph.revjul(rise))
}
```

## Dates and times

The methods take Julian days. For a Swift `Date` (Foundation), e.g. the
current time `Date()`, `julianDays(from:)` gives the Julian days in UT1
and TT; `date(fromJulianDayUT:)` converts a result back, e.g. a rising
time:

```swift
let now = try eph.julianDays(from: Date())
let moon = try eph.calcUT(now.ut, body: .moon)
if let set = try eph.riseTrans(now.ut, of: .body(.moon), event: .set, geo: zurich) {
  print(eph.date(fromJulianDayUT: set))
}
```

The conversion uses `swe_utc_to_jd` (leap seconds, Delta T; manual 9.2).

## Thread safety

Swiss Ephemeris 3 keeps all its state (ephemeris path, sidereal mode,
observer, open files, cached positions) in a *context*. An `Ephemeris`
owns one context; contexts are independent of each other.

- Create one `Ephemeris` per task or thread. Settings such as
  `setSidMode` or `setTopo` apply only to that `Ephemeris`.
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
      return try eph.calcUT(tjd, body: body).longitude
    }
  }
  var result: [Double] = []
  for try await lon in group { result.append(lon) }
  return result
}
```

## Ephemeris files

Built into the package, no files needed: the planetary ephemeris for 1200
to 2400 CE (`sepl_18`, `sepl_12`), the fixed stars (`sefstars.txt`) and
the fictitious bodies (`seorbel.txt`).

Other years and asteroids need the data files of the Swiss Ephemeris 3
repository (`ephe/`). The built-in data is used when the ephemeris path
has no such file:

```swift
eph.setEphePath("/path/to/ephe")
let star = try eph.fixstar2UT("Aldebaran", tjd)
```

## API

| Type | Content |
|---|---|
| `Ephemeris` | One context. Methods for all context functions of the C library, named after them (`calcUT` = `swe_calc_ut`, `housesEx2` = `swe_houses_ex2`, `solEclipseWhenGlob` = `swe_sol_eclipse_when_glob` ...): positions, fixed stars, ayanamsa, houses, time and Delta T, crossings, eclipses and occultations, rising/setting/transits, horizontal coordinates, phenomena, heliacal events, nodes and apsides, orbital elements, settings. |
| `Swisseph` | The functions without state: `julday`, `revjul`, `dateConversion`, `utcTimeZone`, `dayOfWeek`, `degnorm`, `difdeg2n`, `cotrans`, `refrac`, `houseName`, `ayanamsaName`, `version` ... |
| Parameters | `Body` (`.sun`, `.moon`, `.asteroid(433)`, `.planetaryMoon(of: .jupiter, 1)`, any SE number with `Body(rawValue:)`), `CalcFlags` (`.speed`, `.equatorial`, `.sidereal`, `.topocentric` ...), `HouseSystem` (`.placidus`, `.koch`, `.wholeSign` ...), `SiderealMode` (`.lahiri`, `.faganBradley` ...), `Target` (`.body(...)` or `.star("Aldebaran")`), `RiseTransEvent`, `EclipseType`, `GeoPos`, `Atmosphere`, `Observer`. |
| Results | `Position` (longitude, latitude, distance and speeds, flags used, warning), `Houses` (cusps, named angles), `GlobalEclipse`, `LocalEclipse`, `LunarEclipse`, `Phenomena`, `Horizontal`, `OrbitalElements`, `NodesApsides`, `HeliacalEvent` ...: named fields for the values of the C arrays, which stay available. |
| `SwissephError` | Thrown when the C function returns an error; `message` is its error text. |

Conventions:

- Each method documents the C function it calls. The meaning of the
  parameters and results is described in the Swiss Ephemeris programmer's
  manual: <https://www.astro.com/swisseph/swephprg3.htm>
- House cusps are numbered as in the C library: `cusps[1]` is house 1 ..
  `cusps[12]` house 12, `cusps[0]` is 0 (`cusps[1...36]` for Gauquelin
  sectors).
- Julian days in UT for the methods ending in `UT`, else in TT (ET).
- Errors throw `SwissephError` with the error text of the C library. A
  text the C library gives on success is returned as `warning`.
- As in the C library: the house methods return Porphyry houses and set
  `Houses.error` where the house system cannot be computed (e.g. Placidus
  beyond the polar circle); `riseTrans` returns `nil` for a circumpolar
  body.

## Example chart

`Examples/ChartExample` computes a natal chart (planets, Placidus houses,
aspects); without arguments the Swiss Ephemeris birth chart, 30 Sep 1997,
14:00 UTC, Zollikon. Its output is the same as that of `chart_example` of
the other Swiss Ephemeris 3 bindings (Python, Node.js, Rust, Dart):

```
swift run ChartExample [date [time [lat [lon [place]]]]]
swift run ChartExample 2000-01-01 12:00 51n30 0w07 London
```

`EPHE_PATH` names a directory with ephemeris files; without them the
built-in data is used.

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
