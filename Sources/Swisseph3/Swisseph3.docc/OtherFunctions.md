# Other Functions

Functions of lower importance for a chart: numbered asteroids, sidereal
zodiac, fixed stars, topocentric and heliocentric positions, eclipses,
risings and settings, heliacal events, crossings, orbits and settings.

## Numbered asteroids

Asteroids other than the built-in ones are given by their number, e.g.
`.asteroid(433)` (Eros). Each needs its own data file in the ephemeris
path (``Ephemeris/setEphePath(_:)``); without it
``Ephemeris/calcUT(_:body:flags:)`` throws ``SwissephError``. Which files
exist, their names and where to put them:

- general documentation, section 2.3 "Asteroids" (2.3.1 "Which asteroids
  are available"): <https://www.astro.com/swisseph/swisseph3.htm>
- programmer's manual, section 3.2.1 "Additional Asteroids, Comets,
  Interstellar Objects": <https://www.astro.com/swisseph/swephprg3.htm>

## Other kinds of positions

``CalcFlags`` selects them: `.sidereal` (with
``Ephemeris/setSidMode(_:options:t0:ayanT0:)``), `.topocentric` (with
``Ephemeris/setTopo(_:)``), `.heliocentric`, `.equatorial` and others.

## Topics

### Sidereal Zodiac

- ``Ephemeris/ayanamsaEx(_:flags:)``
- ``Ephemeris/ayanamsaExUT(_:flags:)``
- ``Ephemeris/ayanamsa(_:)``
- ``Ephemeris/ayanamsaUT(_:)``
- ``Ephemeris/setSidMode(_:options:t0:ayanT0:)``
- ``SiderealMode``
- ``SiderealOptions``

### Fixed Stars

- ``Ephemeris/fixstar2(_:_:flags:)``
- ``Ephemeris/fixstar2UT(_:_:flags:)``
- ``Ephemeris/fixstar(_:_:flags:)``
- ``Ephemeris/fixstarUT(_:_:flags:)``
- ``Ephemeris/fixstar2Mag(_:)``
- ``Ephemeris/fixstarMag(_:)``
- ``StarPosition``
- ``Target``

### Topocentric, Heliocentric and Other Positions

- ``Ephemeris/calcPctr(_:body:center:flags:)``
- ``Ephemeris/setTopo(_:)``
- ``CalcFlags``
- ``GeoPos``
- ``Spherical``

### Houses: Other Functions

- ``Ephemeris/housesEx(_:flags:latitude:longitude:system:)``
- ``Ephemeris/housesArmc(armc:latitude:eps:system:)``
- ``Ephemeris/housesArmcEx2(armc:latitude:eps:system:)``
- ``Ephemeris/housePos(armc:latitude:eps:system:eclipticLongitude:eclipticLatitude:)``
- ``Ephemeris/gauquelinSector(_:of:flags:method:geo:atpress:attemp:)``
- ``GauquelinMethod``

### Eclipses and Occultations

- ``Ephemeris/solEclipseWhenGlob(_:flags:type:backward:)``
- ``Ephemeris/solEclipseWhenLoc(_:flags:geo:backward:)``
- ``Ephemeris/solEclipseWhere(_:flags:)``
- ``Ephemeris/solEclipseHow(_:flags:geo:)``
- ``Ephemeris/lunEclipseWhen(_:flags:type:backward:)``
- ``Ephemeris/lunEclipseWhenLoc(_:flags:geo:backward:)``
- ``Ephemeris/lunEclipseHow(_:flags:geo:)``
- ``Ephemeris/lunOccultWhenGlob(_:of:flags:type:backward:oneTry:)``
- ``Ephemeris/lunOccultWhenLoc(_:of:flags:geo:backward:oneTry:)``
- ``Ephemeris/lunOccultWhere(_:of:flags:)``
- ``EclipseType``
- ``GlobalEclipse``
- ``LocalEclipse``
- ``LunarEclipse``
- ``EclipseWhere``
- ``EclipseHow``
- ``EclipseAttributes``
- ``LunarEclipseAttributes``

### Rising, Setting, Horizon, Phenomena

- ``Ephemeris/riseTrans(_:of:event:flags:geo:atpress:attemp:horizonHeight:)``
- ``Ephemeris/azalt(_:from:geo:atpress:attemp:position:)``
- ``Ephemeris/azaltRev(_:to:geo:azimuth:trueAltitude:)``
- ``Ephemeris/pheno(_:body:flags:)``
- ``Ephemeris/phenoUT(_:body:flags:)``
- ``RiseTransEvent``
- ``CoordinateSystem``
- ``Horizontal``
- ``Phenomena``

### Heliacal Events

- ``Ephemeris/heliacalUT(_:of:event:geo:atmosphere:observer:flags:options:)``
- ``Ephemeris/heliacalPhenoUT(_:of:event:geo:atmosphere:observer:flags:options:)``
- ``Ephemeris/visLimitMag(_:of:geo:atmosphere:observer:flags:options:)``
- ``Ephemeris/heliacalAngle(_:geo:atmosphere:observer:flags:options:magnitude:aziObject:aziSun:aziMoon:altMoon:)``
- ``Ephemeris/topoArcusVisionis(_:geo:atmosphere:observer:flags:options:magnitude:aziObject:altObject:aziSun:aziMoon:altMoon:)``
- ``HeliacalEventType``
- ``HeliacalOptions``
- ``HeliacalEvent``
- ``HeliacalDetails``
- ``HeliacalAngle``
- ``VisibilityLimit``
- ``Atmosphere``
- ``Observer``

### Crossings

- ``Ephemeris/solcross(_:after:flags:)``
- ``Ephemeris/solcrossUT(_:after:flags:)``
- ``Ephemeris/mooncross(_:after:flags:)``
- ``Ephemeris/mooncrossUT(_:after:flags:)``
- ``Ephemeris/mooncrossNode(after:flags:)``
- ``Ephemeris/mooncrossNodeUT(after:flags:)``
- ``Ephemeris/helioCross(body:_:from:flags:backward:)``
- ``Ephemeris/helioCrossUT(body:_:from:flags:backward:)``

### Nodes, Apsides, Orbits

- ``Ephemeris/nodAps(_:body:flags:method:)``
- ``Ephemeris/nodApsUT(_:body:flags:method:)``
- ``Ephemeris/orbitalElements(_:body:flags:)``
- ``Ephemeris/orbitMaxMinTrueDistance(_:body:flags:)``
- ``NodesMethod``
- ``NodesApsides``
- ``OrbitalElements``

### Time, Delta T, Sidereal Time

- ``Ephemeris/deltat(_:)``
- ``Ephemeris/deltatEx(_:flags:)``
- ``Ephemeris/timeEqu(_:)``
- ``Ephemeris/lmtToLat(_:geolon:)``
- ``Ephemeris/latToLmt(_:geolon:)``
- ``Ephemeris/sidtime(_:)``
- ``Ephemeris/sidtime0(_:eps:nut:)``
- ``SplitDegOptions``
- ``SplitDeg``

### Settings and Files

- ``Ephemeris/setJplFile(_:)``
- ``Ephemeris/close()``
- ``Ephemeris/setLapseRate(_:)``
- ``Ephemeris/tidalAcceleration``
- ``Ephemeris/setInterpolateNut(_:)``
- ``Ephemeris/setAstroModels(_:flags:)``
- ``Ephemeris/getAstroModels(_:flags:)``
- ``Ephemeris/setDeltaTUserdef(_:)``
- ``Ephemeris/denum``
- ``Ephemeris/currentFileData(_:)``
- ``EphemerisFile``

### C Constants

- <doc:CConstants>

### Functions Without Context

- ``Swisseph``
- ``Refraction``
- ``RefractionDirection``
