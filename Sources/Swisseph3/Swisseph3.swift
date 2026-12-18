// Swift API for Swiss Ephemeris 3, thread safe by design:
// - everything that uses the state of the library is a method of Ephemeris,
//   which owns one SE3 context (swe_ctx) and is not Sendable;
// - Swisseph has only functions that use no state (checked in the C source:
//   no access to swed, no static data, also in the functions they call);
// - the C module is imported internally: the C functions without context,
//   which use the default state of the calling thread (swephexp.h), are not
//   public. The C constants are public in Constants.swift (generated).
internal import _CSwisseph3
/// Error from the C library, with the text it wrote into serr.
public struct SwissephError: Error, CustomStringConvertible {
  /// The error text of the C library (serr).
  public let message: String
  /// The error text.
  public var description: String { message }
}
/// String from a NUL-terminated C buffer.
func cString(_ buf: [CChar]) -> String {
  let bytes = buf.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
  return String(decoding: bytes, as: UTF8.self)
}
/// Buffer for serr (AS_MAXCH characters).
func errBuf() -> [CChar] {
  [CChar](repeating: 0, count: Int(AS_MAXCH))
}
/// Text of serr after a successful call: a warning, nil if empty (D7).
func warning(_ serr: [CChar]) -> String? {
  let s = cString(serr)
  return s.isEmpty ? nil : s
}
/// Writable C string of AS_MAXCH characters holding s; for names the
/// library may overwrite (star names: at least 81 characters, manual 6).
func nameBuf(_ s: String?) -> [CChar] {
  var b = [CChar](repeating: 0, count: Int(AS_MAXCH))
  if let s {
    for (i, c) in s.utf8.prefix(Int(AS_MAXCH) - 1).enumerated() {
      b[i] = CChar(bitPattern: c)
    }
  }
  return b
}
/// Functions without state (no context needed).
public enum Swisseph {
  /// Version of the bundled C library, e.g. "3.02.00".
  public static var version: String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_version(&buf)
    return cString(buf)
  }
  /// Julian day number; gregorian = false for the Julian calendar (swe_julday).
  public static func julday(year: Int, month: Int, day: Int, hour: Double, gregorian: Bool = true) -> Double {
    let gregflag = gregorian ? SE_GREG_CAL : SE_JUL_CAL
    return swe_julday(Int32(year), Int32(month), Int32(day), hour, gregflag)
  }
  /// Calendar date and decimal hour of a Julian day number (swe_revjul).
  public static func revjul(_ jd: Double, gregorian: Bool = true) -> (year: Int, month: Int, day: Int, hour: Double) {
    var y: Int32 = 0
    var m: Int32 = 0
    var d: Int32 = 0
    var h = 0.0
    swe_revjul(jd, gregorian ? SE_GREG_CAL : SE_JUL_CAL, &y, &m, &d, &h)
    return (Int(y), Int(m), Int(d), h)
  }
  /// Julian day number of a date, checking that the date exists
  /// (swe_date_conversion); throws for an illegal date.
  public static func dateConversion(year: Int, month: Int, day: Int, hour: Double, gregorian: Bool = true) throws -> Double {
    var tjd = 0.0
    let c = CChar(UInt8(ascii: gregorian ? "g" : "j"))
    if swe_date_conversion(Int32(year), Int32(month), Int32(day), hour, c, &tjd) < 0 {
      throw SwissephError(message: "illegal date \(year)-\(month)-\(day)")
    }
    return tjd
  }
  /// Local civil time to UTC and back (swe_utc_time_zone): timezone in
  /// hours; +timezone converts local time to UTC, -timezone UTC to local
  /// time (manual 9.2).
  public static func utcTimeZone(_ d: DateTime, timezone: Double) -> DateTime {
    DateTime.fromC { y, mo, dd, h, mi, s in
      swe_utc_time_zone(Int32(d.year), Int32(d.month), Int32(d.day), Int32(d.hour), Int32(d.minute), d.second, timezone, y, mo, dd, h, mi, s)
    }
  }
  /// Day of week, Monday = 0 ... Sunday = 6 (swe_day_of_week).
  public static func dayOfWeek(_ jd: Double) -> Int {
    Int(swe_day_of_week(jd))
  }
  /// Angle normalized to 0 ..< 360 (swe_degnorm).
  public static func degnorm(_ x: Double) -> Double {
    swe_degnorm(x)
  }
  /// Difference p1 - p2 normalized to -180 ..< 180 (swe_difdeg2n).
  public static func difdeg2n(_ p1: Double, _ p2: Double) -> Double {
    swe_difdeg2n(p1, p2)
  }
  /// Difference p1 - p2 normalized to 0 ..< 360 (swe_difdegn).
  public static func difdegn(_ p1: Double, _ p2: Double) -> Double {
    swe_difdegn(p1, p2)
  }
  /// Midpoint of two angles in degrees (swe_deg_midp).
  public static func degMidp(_ x1: Double, _ x0: Double) -> Double {
    swe_deg_midp(x1, x0)
  }
  /// Angle in radians normalized to 0 ..< 2 pi (swe_radnorm).
  public static func radnorm(_ x: Double) -> Double {
    swe_radnorm(x)
  }
  /// Midpoint of two angles in radians (swe_rad_midp).
  public static func radMidp(_ x1: Double, _ x0: Double) -> Double {
    swe_rad_midp(x1, x0)
  }
  /// Difference p1 - p2 in radians normalized to -pi ..< pi (swe_difrad2n).
  public static func difrad2n(_ p1: Double, _ p2: Double) -> Double {
    swe_difrad2n(p1, p2)
  }
  /// Centiseconds normalized to 0 ..< 360 degrees (swe_csnorm).
  public static func csnorm(_ p: Int32) -> Int32 {
    swe_csnorm(p)
  }
  /// Difference in centiseconds normalized to 0 ..< 360 degrees (swe_difcsn).
  public static func difcsn(_ p1: Int32, _ p2: Int32) -> Int32 {
    swe_difcsn(p1, p2)
  }
  /// Difference in centiseconds normalized to -180 ..< 180 degrees (swe_difcs2n).
  public static func difcs2n(_ p1: Int32, _ p2: Int32) -> Int32 {
    swe_difcs2n(p1, p2)
  }
  /// Centiseconds rounded to seconds (swe_csroundsec).
  public static func csroundsec(_ x: Int32) -> Int32 {
    swe_csroundsec(x)
  }
  /// Double rounded to the nearest integer (swe_d2l).
  public static func d2l(_ x: Double) -> Int32 {
    swe_d2l(x)
  }
  /// Centiseconds of time as "hh:mm:ss", rounded to seconds
  /// (swe_cs2timestr); separator between the fields; suppressZero leaves
  /// out the seconds if they are 0 (never hours or minutes; swephlib.c).
  public static func cs2timestr(_ t: Int32, separator: Character = ":", suppressZero: Bool = false) -> String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_cs2timestr(t, Int32(separator.asciiValue ?? 58), suppressZero ? 1 : 0, &buf)
    return cString(buf)
  }
  /// Centiseconds of arc as longitude or latitude string, mask dddXmm'ss
  /// with X = plus for t >= 0, minus for t < 0, rounded to seconds,
  /// seconds left out if 0, leading blanks removed (swe_cs2lonlatstr;
  /// swephlib.c).
  public static func cs2lonlatstr(_ t: Int32, plus: Character, minus: Character) -> String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_cs2lonlatstr(t, CChar(bitPattern: plus.asciiValue ?? 43), CChar(bitPattern: minus.asciiValue ?? 45), &buf)
    return cString(buf)
  }
  /// Centiseconds of arc as degrees string within a sign (swe_cs2degstr).
  public static func cs2degstr(_ t: Int32) -> String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_cs2degstr(t, &buf)
    return cString(buf)
  }
  /// Name of a sidereal mode (swe_get_ayanamsa_name); nil if unknown.
  public static func ayanamsaName(_ mode: SiderealMode) -> String? {
    guard let p = swe_get_ayanamsa_name(mode.rawValue) else {
      return nil
    }
    return String(cString: p)
  }
  /// Path of the module that contains the library (swe_get_library_path):
  /// the DLL / shared library, or the executable if linked statically, as
  /// this package is (manual 2.6; sweph.c uses dladdr).
  public static var libraryPath: String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_get_library_path(&buf)
    return cString(buf)
  }
  /// Name of a house system, e.g. "Placidus" (swe_house_name).
  public static func houseName(_ system: HouseSystem) -> String {
    guard let c = system.rawValue.asciiValue, let p = swe_house_name(Int32(c)) else {
      return ""
    }
    return String(cString: p)
  }
  /// Coordinate transformation (swe_cotrans) of longitude, latitude,
  /// distance; eps in degrees, positive: equator -> ecliptic, negative:
  /// ecliptic -> equator (manual 18.6.1). Speeds are not transformed (0).
  public static func cotrans(_ x: Spherical, eps: Double) -> Spherical {
    var xpo = Array(x.cArray.prefix(3))
    var xpn = [Double](repeating: 0, count: 3)
    swe_cotrans(&xpo, &xpn, eps)
    return Spherical(xpn + [0, 0, 0])
  }
  /// Coordinate transformation of position and speed (swe_cotrans_sp).
  public static func cotransSp(_ x: Spherical, eps: Double) -> Spherical {
    var xpo = x.cArray
    var xpn = [Double](repeating: 0, count: 6)
    swe_cotrans_sp(&xpo, &xpn, eps)
    return Spherical(xpn)
  }
  /// Refraction (swe_refrac): apparent from true altitude or back.
  public static func refrac(_ altitude: Double, atpress: Double, attemp: Double, direction: RefractionDirection) -> Double {
    swe_refrac(altitude, atpress, attemp, direction.rawValue)
  }
  /// Refraction for an observer above sea level (swe_refrac_extended,
  /// dret[0...3] of an array of 20 as the manual requires).
  public static func refracExtended(_ altitude: Double, geoalt: Double, atpress: Double, attemp: Double, lapseRate: Double, direction: RefractionDirection) -> Refraction {
    var dret = [Double](repeating: 0, count: 20)
    let alt = swe_refrac_extended(altitude, geoalt, atpress, attemp, lapseRate, direction.rawValue, &dret)
    return Refraction(altitude: alt, trueAltitude: dret[0], apparentAltitude: dret[1], refraction: dret[2], dip: dret[3])
  }
}
/// Longitude, latitude, distance and their speeds (degrees, AU, per day).
public struct Spherical: Sendable, Equatable {
  /// Longitude (or right ascension) in degrees.
  public var longitude: Double
  /// Latitude (or declination) in degrees.
  public var latitude: Double
  /// Distance in AU.
  public var distance: Double
  /// Speed in longitude, degrees per day.
  public var longitudeSpeed: Double
  /// Speed in latitude, degrees per day.
  public var latitudeSpeed: Double
  /// Speed in distance, AU per day.
  public var distanceSpeed: Double
  /// Coordinates; distance defaults to 1, the speeds to 0.
  public init(longitude: Double, latitude: Double, distance: Double = 1, longitudeSpeed: Double = 0, latitudeSpeed: Double = 0, distanceSpeed: Double = 0) {
    self.longitude = longitude
    self.latitude = latitude
    self.distance = distance
    self.longitudeSpeed = longitudeSpeed
    self.latitudeSpeed = latitudeSpeed
    self.distanceSpeed = distanceSpeed
  }
  init(_ a: [Double]) {
    self.init(longitude: a[0], latitude: a[1], distance: a[2], longitudeSpeed: a[3], latitudeSpeed: a[4], distanceSpeed: a[5])
  }
  var cArray: [Double] { [longitude, latitude, distance, longitudeSpeed, latitudeSpeed, distanceSpeed] }
}
extension Position {
  /// the 6 values as Spherical (meaningful without .xyz)
  public var spherical: Spherical { Spherical(values) }
}
/// Direction of the refraction functions (SE_TRUE_TO_APP, SE_APP_TO_TRUE).
public enum RefractionDirection: Sendable {
  /// Apparent from true altitude (SE_TRUE_TO_APP).
  case trueToApparent
  /// True from apparent altitude (SE_APP_TO_TRUE).
  case apparentToTrue
  var rawValue: Int32 { self == .trueToApparent ? SE_TRUE_TO_APP : SE_APP_TO_TRUE }
}
/// Result of refracExtended: altitude returned by the function; true and
/// apparent altitude, refraction and dip of the horizon (dret[0...3]).
public struct Refraction: Sendable, Equatable {
  /// The altitude returned by swe_refrac_extended.
  public var altitude: Double
  /// True altitude, dret[0].
  public var trueAltitude: Double
  /// Apparent altitude, dret[1].
  public var apparentAltitude: Double
  /// Refraction, dret[2].
  public var refraction: Double
  /// Dip of the horizon, dret[3].
  public var dip: Double
}
