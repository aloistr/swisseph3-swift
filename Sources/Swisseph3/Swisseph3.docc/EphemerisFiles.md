# Ephemeris Files

Which data is built in, and where files are searched.

## Built-in data

Built into the package, no files needed: the planetary ephemeris for 1200
to 2400 CE, the fixed stars (`sefstars.txt`) and the fictitious bodies
(`seorbel.txt`).

## Files

Other years and asteroids need the data files of the Swiss Ephemeris 3
repository (`ephe/`). ``Ephemeris/setEphePath(_:)`` names a directory, or
several separated by ":" (";" on Windows). The built-in data is used when
the path has no such file. A new ``Ephemeris`` uses the default path of
the C library (manual 2.2).

```swift
eph.setEphePath("/path/to/ephe")
let star = try eph.fixstar2UT("Aldebaran", tjd)
```

``Ephemeris/currentFileData(_:)`` tells which file was used in the last
calculation; the built-in data is reported with its bare file name, e.g.
`sepl_18.se3`.
