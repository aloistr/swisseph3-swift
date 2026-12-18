# House Cusps

House cusps are numbered as in the C library.

## Numbering

``Houses/cusps`` follows the C library and the other Swiss Ephemeris 3
bindings: `cusps[1]` is the cusp of house 1 .. `cusps[12]` the cusp of
house 12, `cusps[0]` is 0. With ``HouseSystem/gauquelinSectors`` the array
has 37 elements, `cusps[1...36]`. ``Houses/cuspSpeeds`` has the same
layout. The angles have names: ``Houses/ascendant``, ``Houses/mc``,
``Houses/armc``, ``Houses/vertex`` and others.

## Polar regions

Placidus and Koch house cusps as well as Gauquelin sectors cannot be
computed beyond the polar circle. The C library then gives Porphyry
houses and reports an error (manual chapter 15). The house methods of
this package do not throw in this case: they return the Porphyry cusps
and set ``Houses/error``.

```swift
let h = try eph.houses(tjd, latitude: 80, longitude: 0, system: .placidus)
if let error = h.error {
  print(error)                       // Porphyry houses were returned
}
```
