# Calculating a Chart

The usual planets, geocentric and tropical, and the houses of a birth chart.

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

## Birth time

The birth time as UTC clock time (local time minus the time zone offset)
is converted to Julian days with ``Ephemeris/utcToJd(_:gregorian:)``: `ut`
(UT1) for planets with ``Ephemeris/calcUT(_:body:flags:)`` and for houses,
`et` (TT) for ``Ephemeris/calc(_:body:flags:)``. See <doc:DatesAndTimes>.

## Planets and houses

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

- ``Position/longitude`` is the ecliptic longitude in degrees (0 = 0
  Aries); a negative ``Position/longitudeSpeed`` means retrograde.
- ``Ephemeris/splitDeg(_:options:)`` with `.zodiacal` gives sign, degrees,
  minutes and seconds.
- House cusps are numbered as in the C library: `cusps[1]` is house 1
  (<doc:HouseCusps>).

This example gives the Swiss Ephemeris birth chart (30 Sep 1997, 14:00
UTC, Zollikon). The program `Examples/ChartExample` of the package prints
the complete chart with aspects (`swift run ChartExample`), with the same
output as the `chart_example` programs of the other Swiss Ephemeris 3
bindings; those take the UTC clock time directly as UT, so the angles
differ from this example by a few arcseconds (the difference UT1 - UTC,
manual 9.2).

## No files needed

The planets of 1200 - 2400 CE, Chiron, Pholus, Ceres, Pallas, Juno,
Vesta and the fixed stars are built into the package. Other years and the
other asteroids need data files: <doc:EphemerisFiles>, <doc:Asteroids>.
