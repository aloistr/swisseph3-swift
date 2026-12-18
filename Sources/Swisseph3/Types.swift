// Types of the Swift API: bodies, flag sets, house systems, positions,
// observer data. Values are the constants of swephexp.h (Constants.swift);
// names and meanings from the manual (swephprg3) and the C source.
/// A body: planet, node, apogee, asteroid, fictitious body, planetary moon.
/// rawValue is the SE body number (ipl).
public struct Body: RawRepresentable, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// C: `SE_SUN` (swephexp.h).
  public static let sun = Body(rawValue: SE_SUN)
  /// C: `SE_MOON` (swephexp.h).
  public static let moon = Body(rawValue: SE_MOON)
  /// C: `SE_MERCURY` (swephexp.h).
  public static let mercury = Body(rawValue: SE_MERCURY)
  /// C: `SE_VENUS` (swephexp.h).
  public static let venus = Body(rawValue: SE_VENUS)
  /// C: `SE_MARS` (swephexp.h).
  public static let mars = Body(rawValue: SE_MARS)
  /// C: `SE_JUPITER` (swephexp.h).
  public static let jupiter = Body(rawValue: SE_JUPITER)
  /// C: `SE_SATURN` (swephexp.h).
  public static let saturn = Body(rawValue: SE_SATURN)
  /// C: `SE_URANUS` (swephexp.h).
  public static let uranus = Body(rawValue: SE_URANUS)
  /// C: `SE_NEPTUNE` (swephexp.h).
  public static let neptune = Body(rawValue: SE_NEPTUNE)
  /// C: `SE_PLUTO` (swephexp.h).
  public static let pluto = Body(rawValue: SE_PLUTO)
  /// C: `SE_MEAN_NODE` (swephexp.h).
  public static let meanNode = Body(rawValue: SE_MEAN_NODE)
  /// C: `SE_TRUE_NODE` (swephexp.h).
  public static let trueNode = Body(rawValue: SE_TRUE_NODE)
  /// C: `SE_MEAN_APOG` (swephexp.h).
  public static let meanApogee = Body(rawValue: SE_MEAN_APOG)
  /// C: `SE_OSCU_APOG` (swephexp.h).
  public static let osculatingApogee = Body(rawValue: SE_OSCU_APOG)
  /// C: `SE_EARTH` (swephexp.h).
  public static let earth = Body(rawValue: SE_EARTH)
  /// C: `SE_CHIRON` (swephexp.h).
  public static let chiron = Body(rawValue: SE_CHIRON)
  /// C: `SE_PHOLUS` (swephexp.h).
  public static let pholus = Body(rawValue: SE_PHOLUS)
  /// C: `SE_CERES` (swephexp.h).
  public static let ceres = Body(rawValue: SE_CERES)
  /// C: `SE_PALLAS` (swephexp.h).
  public static let pallas = Body(rawValue: SE_PALLAS)
  /// C: `SE_JUNO` (swephexp.h).
  public static let juno = Body(rawValue: SE_JUNO)
  /// C: `SE_VESTA` (swephexp.h).
  public static let vesta = Body(rawValue: SE_VESTA)
  /// C: `SE_INTP_APOG` (swephexp.h).
  public static let interpolatedApogee = Body(rawValue: SE_INTP_APOG)
  /// C: `SE_INTP_PERG` (swephexp.h).
  public static let interpolatedPerigee = Body(rawValue: SE_INTP_PERG)
  /// fictitious bodies (seorbel.txt)
  public static let cupido = Body(rawValue: SE_CUPIDO)
  /// C: `SE_HADES` (swephexp.h).
  public static let hades = Body(rawValue: SE_HADES)
  /// C: `SE_ZEUS` (swephexp.h).
  public static let zeus = Body(rawValue: SE_ZEUS)
  /// C: `SE_KRONOS` (swephexp.h).
  public static let kronos = Body(rawValue: SE_KRONOS)
  /// C: `SE_APOLLON` (swephexp.h).
  public static let apollon = Body(rawValue: SE_APOLLON)
  /// C: `SE_ADMETOS` (swephexp.h).
  public static let admetos = Body(rawValue: SE_ADMETOS)
  /// C: `SE_VULKANUS` (swephexp.h).
  public static let vulkanus = Body(rawValue: SE_VULKANUS)
  /// C: `SE_POSEIDON` (swephexp.h).
  public static let poseidon = Body(rawValue: SE_POSEIDON)
  /// C: `SE_ISIS` (swephexp.h).
  public static let isis = Body(rawValue: SE_ISIS)
  /// C: `SE_NIBIRU` (swephexp.h).
  public static let nibiru = Body(rawValue: SE_NIBIRU)
  /// C: `SE_HARRINGTON` (swephexp.h).
  public static let harrington = Body(rawValue: SE_HARRINGTON)
  /// C: `SE_NEPTUNE_LEVERRIER` (swephexp.h).
  public static let neptuneLeverrier = Body(rawValue: SE_NEPTUNE_LEVERRIER)
  /// C: `SE_NEPTUNE_ADAMS` (swephexp.h).
  public static let neptuneAdams = Body(rawValue: SE_NEPTUNE_ADAMS)
  /// C: `SE_PLUTO_LOWELL` (swephexp.h).
  public static let plutoLowell = Body(rawValue: SE_PLUTO_LOWELL)
  /// C: `SE_PLUTO_PICKERING` (swephexp.h).
  public static let plutoPickering = Body(rawValue: SE_PLUTO_PICKERING)
  /// C: `SE_VULCAN` (swephexp.h).
  public static let vulcan = Body(rawValue: SE_VULCAN)
  /// C: `SE_WHITE_MOON` (swephexp.h).
  public static let whiteMoon = Body(rawValue: SE_WHITE_MOON)
  /// C: `SE_PROSERPINA` (swephexp.h).
  public static let proserpina = Body(rawValue: SE_PROSERPINA)
  /// C: `SE_WALDEMATH` (swephexp.h).
  public static let waldemath = Body(rawValue: SE_WALDEMATH)
  /// obliquity and nutation (SE_ECL_NUT): longitude = true obliquity,
  /// latitude = mean obliquity, distance = nutation in longitude,
  /// longitudeSpeed = nutation in obliquity (manual 3.2.4, x[0..3])
  public static let eclipticNutation = Body(rawValue: SE_ECL_NUT)
  /// asteroid with MPC number n (SE_AST_OFFSET + n)
  public static func asteroid(_ n: Int32) -> Body { Body(rawValue: SE_AST_OFFSET + n) }
  /// planetary moon: SE_PLMOON_OFFSET + planet * 100 + moon number
  /// (manual: e.g. Io = 9501; 99 = center of body of the planet)
  public static func planetaryMoon(of planet: Body, _ moon: Int32) -> Body {
    Body(rawValue: SE_PLMOON_OFFSET + planet.rawValue * 100 + moon)
  }
}
/// Flags of the position functions (iflag, SEFLG_*). The ephemeris is
/// .swissEphemeris unless .jplEphemeris is given.
public struct CalcFlags: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// Use JPL ephemeris.
  /// C: `SEFLG_JPLEPH` (swephexp.h).
  public static let jplEphemeris = CalcFlags(rawValue: SEFLG_JPLEPH)
  /// Use SWISSEPH ephemeris.
  /// C: `SEFLG_SWIEPH` (swephexp.h).
  public static let swissEphemeris = CalcFlags(rawValue: SEFLG_SWIEPH)
  /// Heliocentric position.
  /// C: `SEFLG_HELCTR` (swephexp.h).
  public static let heliocentric = CalcFlags(rawValue: SEFLG_HELCTR)
  /// True/geometric position, not apparent position.
  /// C: `SEFLG_TRUEPOS` (swephexp.h).
  public static let truePosition = CalcFlags(rawValue: SEFLG_TRUEPOS)
  /// No precession, i.e. give J2000 equinox.
  /// C: `SEFLG_J2000` (swephexp.h).
  public static let j2000 = CalcFlags(rawValue: SEFLG_J2000)
  /// No nutation, i.e. mean equinox of date.
  /// C: `SEFLG_NONUT` (swephexp.h).
  public static let noNutation = CalcFlags(rawValue: SEFLG_NONUT)
  /// High precision speed.
  /// C: `SEFLG_SPEED` (swephexp.h).
  public static let speed = CalcFlags(rawValue: SEFLG_SPEED)
  /// Ignore gravitational deflection.
  /// C: `SEFLG_NOGDEFL` (swephexp.h).
  public static let noGravitationalDeflection = CalcFlags(rawValue: SEFLG_NOGDEFL)
  /// Ignore 'annual' aberration of light.
  /// C: `SEFLG_NOABERR` (swephexp.h).
  public static let noAberration = CalcFlags(rawValue: SEFLG_NOABERR)
  /// Astrometric position, i.e. with light-time, but without aberration and light deflection.
  /// C: `SEFLG_ASTROMETRIC` (swephexp.h).
  public static let astrometric = CalcFlags(rawValue: SEFLG_ASTROMETRIC)
  /// Equatorial positions are wanted.
  /// C: `SEFLG_EQUATORIAL` (swephexp.h).
  public static let equatorial = CalcFlags(rawValue: SEFLG_EQUATORIAL)
  /// Cartesian, not polar, coordinates.
  /// C: `SEFLG_XYZ` (swephexp.h).
  public static let xyz = CalcFlags(rawValue: SEFLG_XYZ)
  /// Coordinates in radians, not degrees.
  /// C: `SEFLG_RADIANS` (swephexp.h).
  public static let radians = CalcFlags(rawValue: SEFLG_RADIANS)
  /// Barycentric position.
  /// C: `SEFLG_BARYCTR` (swephexp.h).
  public static let barycentric = CalcFlags(rawValue: SEFLG_BARYCTR)
  /// Topocentric position.
  /// C: `SEFLG_TOPOCTR` (swephexp.h).
  public static let topocentric = CalcFlags(rawValue: SEFLG_TOPOCTR)
  /// Sidereal position.
  /// C: `SEFLG_SIDEREAL` (swephexp.h).
  public static let sidereal = CalcFlags(rawValue: SEFLG_SIDEREAL)
  /// ICRS (DE4** reference frame), "International Celestial Reference System".
  /// C: `SEFLG_ICRS` (swephexp.h).
  public static let icrs = CalcFlags(rawValue: SEFLG_ICRS)
  /// C: `SEFLG_JPLHOR` (swephexp.h).
  public static let jplHorizons = CalcFlags(rawValue: SEFLG_JPLHOR)
  /// Approximate JPL Horizons 1962 - today.
  /// C: `SEFLG_JPLHOR_APPROX` (swephexp.h).
  public static let jplHorizonsApprox = CalcFlags(rawValue: SEFLG_JPLHOR_APPROX)
  /// Calculate position of center of body (COB).
  /// C: `SEFLG_CENTER_BODY` (swephexp.h).
  public static let centerOfBody = CalcFlags(rawValue: SEFLG_CENTER_BODY)
  /// Astronomical Almanac mode of orbitalElements (SEFLG_ORBEL_AA)
  public static let orbitalElementsAA = CalcFlags(rawValue: SEFLG_ORBEL_AA)
  /// the value passed to C: Swiss Ephemeris unless JPL is chosen
  var cValue: Int32 {
    contains(.jplEphemeris) ? rawValue : rawValue | SEFLG_SWIEPH
  }
}
/// House system (hsys); rawValue the letter of the C library. Names as
/// swe_house_name (swehouse.c).
public struct HouseSystem: RawRepresentable, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Character
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Character) { self.rawValue = rawValue }
  /// Equal houses, cusp 1 = ascendant ("A"; also "E").
  public static let equal = HouseSystem(rawValue: "A")
  /// Alcabitius ("B").
  public static let alcabitius = HouseSystem(rawValue: "B")
  /// Campanus ("C").
  public static let campanus = HouseSystem(rawValue: "C")
  /// Equal houses from the MC ("D").
  public static let equalMC = HouseSystem(rawValue: "D")
  /// Carter poli-equatorial ("F").
  public static let carterPoliEquatorial = HouseSystem(rawValue: "F")
  /// Gauquelin sectors, 36 ("G").
  public static let gauquelinSectors = HouseSystem(rawValue: "G")
  /// Horizon / azimuthal system ("H").
  public static let horizon = HouseSystem(rawValue: "H")
  /// Sunshine houses ("I").
  public static let sunshine = HouseSystem(rawValue: "I")
  /// Sunshine houses, alternative ("i").
  public static let sunshineAlt = HouseSystem(rawValue: "i")
  /// Savard-A ("J").
  public static let savardA = HouseSystem(rawValue: "J")
  /// Koch ("K").
  public static let koch = HouseSystem(rawValue: "K")
  /// Pullen SD, sinusoidal delta ("L").
  public static let pullenSD = HouseSystem(rawValue: "L")
  /// Morinus ("M").
  public static let morinus = HouseSystem(rawValue: "M")
  /// Equal houses, house 1 = Aries ("N").
  public static let equalAries = HouseSystem(rawValue: "N")
  /// Porphyry ("O").
  public static let porphyry = HouseSystem(rawValue: "O")
  /// Placidus ("P").
  public static let placidus = HouseSystem(rawValue: "P")
  /// Pullen SR ("Q").
  public static let pullenSR = HouseSystem(rawValue: "Q")
  /// Regiomontanus ("R").
  public static let regiomontanus = HouseSystem(rawValue: "R")
  /// Sripati ("S").
  public static let sripati = HouseSystem(rawValue: "S")
  /// Polich/Page ("T").
  public static let polichPage = HouseSystem(rawValue: "T")
  /// Krusinski-Pisa-Goelzer ("U").
  public static let krusinskiPisaGoelzer = HouseSystem(rawValue: "U")
  /// Equal houses, Vehlow ("V").
  public static let equalVehlow = HouseSystem(rawValue: "V")
  /// Whole sign houses ("W").
  public static let wholeSign = HouseSystem(rawValue: "W")
  /// Axial rotation system / meridian houses ("X").
  public static let meridian = HouseSystem(rawValue: "X")
  /// APC houses ("Y").
  public static let apc = HouseSystem(rawValue: "Y")
  /// number of cusps: 36 for Gauquelin sectors, else 12
  public var cuspCount: Int { self == .gauquelinSectors ? 36 : 12 }
  /// name as the C library gives it (swe_house_name)
  public var name: String { Swisseph.houseName(self) }
  var cValue: Int32 {
    get throws {
      guard let c = rawValue.asciiValue else {
        throw SwissephError(message: "house system must be an ASCII letter")
      }
      return Int32(c)
    }
  }
}
/// Sidereal mode (SE_SIDM_*), the named modes are in SiderealModes.swift
/// (generated). bits: SE_SIDBIT_* options.
public struct SiderealMode: RawRepresentable, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// name as the C library gives it (swe_get_ayanamsa_name)
  public var name: String? { Swisseph.ayanamsaName(self) }
}
/// Position of a body, as the 6 values of swe_calc: ecliptic longitude,
/// latitude, distance (AU) and their daily speeds; with .equatorial right
/// ascension and declination in the longitude/latitude fields, with .xyz
/// cartesian coordinates. flags: the flags the C library actually used;
/// warning: text of serr on success (e.g. a fallback), nil if none.
public struct Position: Sendable, Equatable {
  /// The 6 values of the C library (xx[6]).
  public var values: [Double]
  /// The flags the C library actually used (return value).
  public var flags: CalcFlags
  /// Text of serr on success (e.g. a fallback), nil if none.
  public var warning: String?
  /// Ecliptic longitude in degrees (right ascension with .equatorial, x with .xyz), xx[0].
  public var longitude: Double { values[0] }
  /// Ecliptic latitude (declination with .equatorial, y with .xyz), xx[1].
  public var latitude: Double { values[1] }
  /// Distance in AU (z with .xyz), xx[2].
  public var distance: Double { values[2] }
  /// Speed in longitude, degrees per day, xx[3].
  public var longitudeSpeed: Double { values[3] }
  /// Speed in latitude, degrees per day, xx[4].
  public var latitudeSpeed: Double { values[4] }
  /// Speed in distance, AU per day, xx[5].
  public var distanceSpeed: Double { values[5] }
}
/// Geographic position of an observer: longitude (east positive),
/// latitude (north positive) in degrees, altitude above sea in meters.
public struct GeoPos: Sendable, Equatable {
  /// Geographic longitude in degrees, east positive.
  public var longitude: Double
  /// Geographic latitude in degrees, north positive.
  public var latitude: Double
  /// Altitude above sea in meters.
  public var altitude: Double
  /// A geographic position; altitude defaults to 0.
  public init(longitude: Double, latitude: Double, altitude: Double = 0) {
    self.longitude = longitude
    self.latitude = latitude
    self.altitude = altitude
  }
  /// as the C array geopos[3]
  var cArray: [Double] { [longitude, latitude, altitude] }
}
/// Atmospheric conditions for the heliacal functions (datm[4], manual
/// 8.17); 0 = default (1013.25 mbar, 15 deg C, 40 %, computed extinction).
public struct Atmosphere: Sendable, Equatable {
  /// Atmospheric pressure in mbar (hPa), datm[0]; 0 = default 1013.25.
  public var pressure: Double
  /// Temperature in degrees Celsius, datm[1]; 0 = default 15.
  public var temperature: Double
  /// Relative humidity in %, datm[2]; 0 = default 40.
  public var humidity: Double
  /// >= 1: meteorological range in km; 0 < x < 1: total atmospheric
  /// coefficient ktot; 0: computed from the other values
  public var extinction: Double
  /// Atmospheric conditions; all 0 = the defaults of the C library (manual 8.17).
  public init(pressure: Double = 0, temperature: Double = 0, humidity: Double = 0, extinction: Double = 0) {
    self.pressure = pressure
    self.temperature = temperature
    self.humidity = humidity
    self.extinction = extinction
  }
  var cArray: [Double] { [pressure, temperature, humidity, extinction] }
}
/// Observer for the heliacal functions (dobs[6], manual 8.17); 0 = default
/// (age 36, Snellen ratio 1). The optical values are used only with
/// HeliacalFlags.opticalParams.
public struct Observer: Sendable, Equatable {
  /// Age of the observer in years, dobs[0]; 0 = default 36.
  public var age: Double
  /// Snellen ratio of the eyes, dobs[1]; 0 = default 1 (normal).
  public var snellenRatio: Double
  /// Binocular (true) or monocular, dobs[2].
  public var binocular: Bool
  /// Telescope magnification, dobs[3]; 0 = naked eye.
  public var magnification: Double
  /// Optical aperture (telescope diameter) in mm, dobs[4].
  public var aperture: Double
  /// Optical transmission, dobs[5].
  public var transmission: Double
  /// An observer; all 0 = the defaults of the C library (manual 8.17).
  public init(age: Double = 0, snellenRatio: Double = 0, binocular: Bool = false, magnification: Double = 0, aperture: Double = 0, transmission: Double = 0) {
    self.age = age
    self.snellenRatio = snellenRatio
    self.binocular = binocular
    self.magnification = magnification
    self.aperture = aperture
    self.transmission = transmission
  }
  var cArray: [Double] { [age, snellenRatio, binocular ? 1 : 0, magnification, aperture, transmission] }
}
/// Type of an eclipse or occultation (SE_ECL_* bits): return value of the
/// eclipse functions, and filter for the search.
public struct EclipseType: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// C: `SE_ECL_CENTRAL` (swephexp.h).
  public static let central = EclipseType(rawValue: SE_ECL_CENTRAL)
  /// C: `SE_ECL_NONCENTRAL` (swephexp.h).
  public static let nonCentral = EclipseType(rawValue: SE_ECL_NONCENTRAL)
  /// C: `SE_ECL_TOTAL` (swephexp.h).
  public static let total = EclipseType(rawValue: SE_ECL_TOTAL)
  /// C: `SE_ECL_ANNULAR` (swephexp.h).
  public static let annular = EclipseType(rawValue: SE_ECL_ANNULAR)
  /// C: `SE_ECL_PARTIAL` (swephexp.h).
  public static let partial = EclipseType(rawValue: SE_ECL_PARTIAL)
  /// = annular-total.
  /// C: `SE_ECL_HYBRID` (swephexp.h).
  public static let hybrid = EclipseType(rawValue: SE_ECL_HYBRID)
  /// C: `SE_ECL_PENUMBRAL` (swephexp.h).
  public static let penumbral = EclipseType(rawValue: SE_ECL_PENUMBRAL)
  /// C: `SE_ECL_ALLTYPES_SOLAR` (swephexp.h).
  public static let allSolar = EclipseType(rawValue: SE_ECL_ALLTYPES_SOLAR)
  /// C: `SE_ECL_ALLTYPES_LUNAR` (swephexp.h).
  public static let allLunar = EclipseType(rawValue: SE_ECL_ALLTYPES_LUNAR)
  /// C: `SE_ECL_VISIBLE` (swephexp.h).
  public static let visible = EclipseType(rawValue: SE_ECL_VISIBLE)
  /// C: `SE_ECL_MAX_VISIBLE` (swephexp.h).
  public static let maximumVisible = EclipseType(rawValue: SE_ECL_MAX_VISIBLE)
  /// Begin of partial eclipse.
  /// C: `SE_ECL_PARTBEG_VISIBLE` (swephexp.h).
  public static let partialBeginVisible = EclipseType(rawValue: SE_ECL_PARTBEG_VISIBLE)
  /// Begin of total eclipse.
  /// C: `SE_ECL_TOTBEG_VISIBLE` (swephexp.h).
  public static let totalBeginVisible = EclipseType(rawValue: SE_ECL_TOTBEG_VISIBLE)
  /// End of total eclipse.
  /// C: `SE_ECL_TOTEND_VISIBLE` (swephexp.h).
  public static let totalEndVisible = EclipseType(rawValue: SE_ECL_TOTEND_VISIBLE)
  /// End of partial eclipse.
  /// C: `SE_ECL_PARTEND_VISIBLE` (swephexp.h).
  public static let partialEndVisible = EclipseType(rawValue: SE_ECL_PARTEND_VISIBLE)
  /// Begin of penumbral eclipse.
  /// C: `SE_ECL_PENUMBBEG_VISIBLE` (swephexp.h).
  public static let penumbralBeginVisible = EclipseType(rawValue: SE_ECL_PENUMBBEG_VISIBLE)
  /// End of penumbral eclipse.
  /// C: `SE_ECL_PENUMBEND_VISIBLE` (swephexp.h).
  public static let penumbralEndVisible = EclipseType(rawValue: SE_ECL_PENUMBEND_VISIBLE)
  /// Occultation begins during the day.
  /// C: `SE_ECL_OCC_BEG_DAYLIGHT` (swephexp.h).
  public static let occultationBeginsDaylight = EclipseType(rawValue: SE_ECL_OCC_BEG_DAYLIGHT)
  /// Occultation ends during the day.
  /// C: `SE_ECL_OCC_END_DAYLIGHT` (swephexp.h).
  public static let occultationEndsDaylight = EclipseType(rawValue: SE_ECL_OCC_END_DAYLIGHT)
}
