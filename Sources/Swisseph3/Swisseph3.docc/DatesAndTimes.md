# Dates and Times

Julian days, UTC, UT1 and TT, and Foundation `Date`.

## Julian days

The methods take Julian days: in UT1 for the methods ending in `UT` and
for houses, in TT (ET) for the others. ``Swisseph/julday(year:month:day:hour:gregorian:)``
converts a calendar date without changing the time scale.

A clock time is UTC plus the time zone offset. To compute a chart for a
clock time, convert it to UTC (``Swisseph/utcTimeZone(_:timezone:)``) and
then with ``Ephemeris/utcToJd(_:gregorian:)`` to TT and UT1; leap seconds
and Delta T are taken into account (manual 9.2). A time returned by a
function in UT, such as a rising, is converted back with
``Ephemeris/jdut1ToUtc(_:gregorian:)``.

## Foundation Date

For a Swift `Date`, e.g. the current time `Date()`:

```swift
let now = try eph.julianDays(from: Date())
let moon = try eph.calcUT(now.ut, body: .moon)
if let set = try eph.riseTrans(now.ut, of: .body(.moon), event: .set, geo: zurich) {
  print(eph.date(fromJulianDayUT: set))
}
```

See ``Ephemeris/julianDays(from:)``, ``Ephemeris/date(fromJulianDayUT:)``
and ``Ephemeris/date(fromJulianDayET:)``.
