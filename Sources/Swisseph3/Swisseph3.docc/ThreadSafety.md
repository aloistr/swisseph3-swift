# Thread Safety

Each ``Ephemeris`` owns one context of Swiss Ephemeris 3.

## Overview

Swiss Ephemeris 3 keeps all its state (ephemeris path, sidereal mode,
observer, open files, cached positions) in a *context* (manual chapter
20). An ``Ephemeris`` owns one context; contexts are independent of each
other.

- Create one ``Ephemeris`` per task or thread. Settings such as
  ``Ephemeris/setSidMode(_:options:t0:ayanT0:)`` or
  ``Ephemeris/setTopo(_:)`` apply only to that ``Ephemeris``.
- A context must not be used by two threads at the same time. ``Ephemeris``
  is therefore not `Sendable`: the Swift 6 compiler refuses to share one
  between concurrent tasks. It may be handed over to another task.
- The classic C functions without context, which keep their state per
  thread, are not part of this package. Only the functions without state
  are offered, in ``Swisseph``.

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
