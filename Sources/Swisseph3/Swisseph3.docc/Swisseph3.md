# ``Swisseph3``

@Metadata {
  @DisplayName("Swift Swisseph3")
  @TitleHeading("Swift binding for Swiss Ephemeris 3")
}

Swift binding for the Swiss Ephemeris 3 of Astrodienst: compute
astrological charts with planets, houses and asteroids.

## Overview

A chart needs three things: an ``Ephemeris``, the positions of the planets
(``Ephemeris/calcUT(_:body:flags:)``, geocentric and tropical by default)
and the houses (``Ephemeris/housesEx2(_:flags:latitude:longitude:system:)``).
<doc:CalculatingAChart> shows the complete way, from the birth time to the
signs and house cusps.

```swift
import Swisseph3

let eph = try Ephemeris()
let jd = try eph.utcToJd(DateTime(year: 1997, month: 9, day: 30, hour: 14))
let sun = try eph.calcUT(jd.ut, body: .sun)
print(sun.longitude)
```

The planets of 1200 - 2400 CE, the main asteroids and the fixed stars are
built in: no data files are needed for an ordinary chart.

## Topics

### Calculating a Chart

- <doc:CalculatingAChart>
- ``Ephemeris``
- ``Body``
- ``Position``
- ``Houses``
- ``HouseSystem``
- ``DateTime``

### Asteroids

- <doc:Asteroids>

### More

- <doc:HouseCusps>
- <doc:DatesAndTimes>
- <doc:EphemerisFiles>
- <doc:ThreadSafety>
- ``SwissephError``

### Other Functions

Sidereal zodiac, fixed stars, eclipses, risings and settings, heliacal
events, crossings, orbital elements and more.

- <doc:OtherFunctions>
