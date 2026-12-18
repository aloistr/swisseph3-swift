// Types of the Swift API: bodies, flag sets, house systems, positions,
// observer data. Values are the constants of swephexp.h (Constants.swift);
// names and meanings from the manual (swephprg3) and the C source.
/// A body: planet, node, apogee, asteroid, fictitious body, planetary moon.
/// rawValue is the SE body number (ipl).
public struct Body: RawRepresentable, Hashable, Sendable {
  public let rawValue: Int32
  public init(rawValue: Int32) { self.rawValue = rawValue }
  public static let sun = Body(rawValue: SE_SUN)
  public static let moon = Body(rawValue: SE_MOON)
  public static let mercury = Body(rawValue: SE_MERCURY)
  public static let venus = Body(rawValue: SE_VENUS)
  public static let mars = Body(rawValue: SE_MARS)
  public static let jupiter = Body(rawValue: SE_JUPITER)
  public static let saturn = Body(rawValue: SE_SATURN)
  public static let uranus = Body(rawValue: SE_URANUS)
  public static let neptune = Body(rawValue: SE_NEPTUNE)
  public static let pluto = Body(rawValue: SE_PLUTO)
  public static let meanNode = Body(rawValue: SE_MEAN_NODE)
  public static let trueNode = Body(rawValue: SE_TRUE_NODE)
  public static let meanApogee = Body(rawValue: SE_MEAN_APOG)
  public static let osculatingApogee = Body(rawValue: SE_OSCU_APOG)
  public static let earth = Body(rawValue: SE_EARTH)
  public static let chiron = Body(rawValue: SE_CHIRON)
  public static let pholus = Body(rawValue: SE_PHOLUS)
  public static let ceres = Body(rawValue: SE_CERES)
  public static let pallas = Body(rawValue: SE_PALLAS)
  public static let juno = Body(rawValue: SE_JUNO)
  public static let vesta = Body(rawValue: SE_VESTA)
  public static let interpolatedApogee = Body(rawValue: SE_INTP_APOG)
  public static let interpolatedPerigee = Body(rawValue: SE_INTP_PERG)
  /// fictitious bodies (seorbel.txt)
  public static let cupido = Body(rawValue: SE_CUPIDO)
  public static let hades = Body(rawValue: SE_HADES)
  public static let zeus = Body(rawValue: SE_ZEUS)
  public static let kronos = Body(rawValue: SE_KRONOS)
  public static let apollon = Body(rawValue: SE_APOLLON)
  public static let admetos = Body(rawValue: SE_ADMETOS)
  public static let vulkanus = Body(rawValue: SE_VULKANUS)
  public static let poseidon = Body(rawValue: SE_POSEIDON)
  public static let isis = Body(rawValue: SE_ISIS)
  public static let nibiru = Body(rawValue: SE_NIBIRU)
  public static let harrington = Body(rawValue: SE_HARRINGTON)
  public static let neptuneLeverrier = Body(rawValue: SE_NEPTUNE_LEVERRIER)
  public static let neptuneAdams = Body(rawValue: SE_NEPTUNE_ADAMS)
  public static let plutoLowell = Body(rawValue: SE_PLUTO_LOWELL)
  public static let plutoPickering = Body(rawValue: SE_PLUTO_PICKERING)
  public static let vulcan = Body(rawValue: SE_VULCAN)
  public static let whiteMoon = Body(rawValue: SE_WHITE_MOON)
  public static let proserpina = Body(rawValue: SE_PROSERPINA)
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
  public let rawValue: Int32
  public init(rawValue: Int32) { self.rawValue = rawValue }
  public static let jplEphemeris = CalcFlags(rawValue: SEFLG_JPLEPH)
  public static let swissEphemeris = CalcFlags(rawValue: SEFLG_SWIEPH)
  public static let heliocentric = CalcFlags(rawValue: SEFLG_HELCTR)
  public static let truePosition = CalcFlags(rawValue: SEFLG_TRUEPOS)
  public static let j2000 = CalcFlags(rawValue: SEFLG_J2000)
  public static let noNutation = CalcFlags(rawValue: SEFLG_NONUT)
  public static let speed = CalcFlags(rawValue: SEFLG_SPEED)
  public static let noGravitationalDeflection = CalcFlags(rawValue: SEFLG_NOGDEFL)
  public static let noAberration = CalcFlags(rawValue: SEFLG_NOABERR)
  public static let astrometric = CalcFlags(rawValue: SEFLG_ASTROMETRIC)
  public static let equatorial = CalcFlags(rawValue: SEFLG_EQUATORIAL)
  public static let xyz = CalcFlags(rawValue: SEFLG_XYZ)
  public static let radians = CalcFlags(rawValue: SEFLG_RADIANS)
  public static let barycentric = CalcFlags(rawValue: SEFLG_BARYCTR)
  public static let topocentric = CalcFlags(rawValue: SEFLG_TOPOCTR)
  public static let sidereal = CalcFlags(rawValue: SEFLG_SIDEREAL)
  public static let icrs = CalcFlags(rawValue: SEFLG_ICRS)
  public static let jplHorizons = CalcFlags(rawValue: SEFLG_JPLHOR)
  public static let jplHorizonsApprox = CalcFlags(rawValue: SEFLG_JPLHOR_APPROX)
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
  public let rawValue: Character
  public init(rawValue: Character) { self.rawValue = rawValue }
  public static let equal = HouseSystem(rawValue: "A")
  public static let alcabitius = HouseSystem(rawValue: "B")
  public static let campanus = HouseSystem(rawValue: "C")
  public static let equalMC = HouseSystem(rawValue: "D")
  public static let carterPoliEquatorial = HouseSystem(rawValue: "F")
  public static let gauquelinSectors = HouseSystem(rawValue: "G")
  public static let horizon = HouseSystem(rawValue: "H")
  public static let sunshine = HouseSystem(rawValue: "I")
  public static let sunshineAlt = HouseSystem(rawValue: "i")
  public static let savardA = HouseSystem(rawValue: "J")
  public static let koch = HouseSystem(rawValue: "K")
  public static let pullenSD = HouseSystem(rawValue: "L")
  public static let morinus = HouseSystem(rawValue: "M")
  public static let equalAries = HouseSystem(rawValue: "N")
  public static let porphyry = HouseSystem(rawValue: "O")
  public static let placidus = HouseSystem(rawValue: "P")
  public static let pullenSR = HouseSystem(rawValue: "Q")
  public static let regiomontanus = HouseSystem(rawValue: "R")
  public static let sripati = HouseSystem(rawValue: "S")
  public static let polichPage = HouseSystem(rawValue: "T")
  public static let krusinskiPisaGoelzer = HouseSystem(rawValue: "U")
  public static let equalVehlow = HouseSystem(rawValue: "V")
  public static let wholeSign = HouseSystem(rawValue: "W")
  public static let meridian = HouseSystem(rawValue: "X")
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
  public let rawValue: Int32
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
  public var values: [Double]
  public var flags: CalcFlags
  public var warning: String?
  public var longitude: Double { values[0] }
  public var latitude: Double { values[1] }
  public var distance: Double { values[2] }
  public var longitudeSpeed: Double { values[3] }
  public var latitudeSpeed: Double { values[4] }
  public var distanceSpeed: Double { values[5] }
}
/// Geographic position of an observer: longitude (east positive),
/// latitude (north positive) in degrees, altitude above sea in meters.
public struct GeoPos: Sendable, Equatable {
  public var longitude: Double
  public var latitude: Double
  public var altitude: Double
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
  public var pressure: Double
  public var temperature: Double
  public var humidity: Double
  /// >= 1: meteorological range in km; 0 < x < 1: total atmospheric
  /// coefficient ktot; 0: computed from the other values
  public var extinction: Double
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
  public var age: Double
  public var snellenRatio: Double
  public var binocular: Bool
  public var magnification: Double
  public var aperture: Double
  public var transmission: Double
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
  public let rawValue: Int32
  public init(rawValue: Int32) { self.rawValue = rawValue }
  public static let central = EclipseType(rawValue: SE_ECL_CENTRAL)
  public static let nonCentral = EclipseType(rawValue: SE_ECL_NONCENTRAL)
  public static let total = EclipseType(rawValue: SE_ECL_TOTAL)
  public static let annular = EclipseType(rawValue: SE_ECL_ANNULAR)
  public static let partial = EclipseType(rawValue: SE_ECL_PARTIAL)
  public static let hybrid = EclipseType(rawValue: SE_ECL_HYBRID)
  public static let penumbral = EclipseType(rawValue: SE_ECL_PENUMBRAL)
  public static let allSolar = EclipseType(rawValue: SE_ECL_ALLTYPES_SOLAR)
  public static let allLunar = EclipseType(rawValue: SE_ECL_ALLTYPES_LUNAR)
  public static let visible = EclipseType(rawValue: SE_ECL_VISIBLE)
  public static let maximumVisible = EclipseType(rawValue: SE_ECL_MAX_VISIBLE)
  public static let partialBeginVisible = EclipseType(rawValue: SE_ECL_PARTBEG_VISIBLE)
  public static let totalBeginVisible = EclipseType(rawValue: SE_ECL_TOTBEG_VISIBLE)
  public static let totalEndVisible = EclipseType(rawValue: SE_ECL_TOTEND_VISIBLE)
  public static let partialEndVisible = EclipseType(rawValue: SE_ECL_PARTEND_VISIBLE)
  public static let penumbralBeginVisible = EclipseType(rawValue: SE_ECL_PENUMBBEG_VISIBLE)
  public static let penumbralEndVisible = EclipseType(rawValue: SE_ECL_PENUMBEND_VISIBLE)
  public static let occultationBeginsDaylight = EclipseType(rawValue: SE_ECL_OCC_BEG_DAYLIGHT)
  public static let occultationEndsDaylight = EclipseType(rawValue: SE_ECL_OCC_END_DAYLIGHT)
}
