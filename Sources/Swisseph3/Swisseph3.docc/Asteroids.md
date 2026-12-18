# Asteroids

Chiron, Pholus, Ceres, Pallas, Juno and Vesta are built in.

## Built-in asteroids

They need no data file and are computed like the planets:

```swift
let asteroids: [Body] = [.chiron, .pholus, .ceres, .pallas, .juno, .vesta]
for body in asteroids {
  let p = try eph.calcUT(jd.ut, body: body)
  print(eph.name(of: body), p.longitude)
}
```

They are contained in the planetary ephemeris (general documentation,
section 2.3.1, <https://www.astro.com/swisseph/swisseph3.htm>). Other
asteroids, given by their number, need a data file each; see
<doc:OtherFunctions>.
