// Time: UTC, Delta T, equation of time, sidereal time, splitting degrees.
internal import _CSwisseph3
/// A calendar date with time.
public struct DateTime: Sendable, Equatable {
  /// Year in astronomical numbering: year 0 = 1 BCE, -1 = 2 BCE (manual 9.5).
  public var year: Int
  /// Month 1 ... 12.
  public var month: Int
  /// Day of the month.
  public var day: Int
  /// Hour 0 ... 23.
  public var hour: Int
  /// Minute 0 ... 59.
  public var minute: Int
  /// Second with fraction; at a past leap second up to 60.999 (manual 9.2).
  public var second: Double
  /// A date with time; hour, minute and second default to 0.
  public init(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0, second: Double = 0) {
    self.year = year
    self.month = month
    self.day = day
    self.hour = hour
    self.minute = minute
    self.second = second
  }
  // the C functions fill int32 fields
  static func fromC(_ fn: (UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Double>) -> Void) -> DateTime {
    var y: Int32 = 0
    var mo: Int32 = 0
    var d: Int32 = 0
    var h: Int32 = 0
    var mi: Int32 = 0
    var s = 0.0
    fn(&y, &mo, &d, &h, &mi, &s)
    return DateTime(year: Int(y), month: Int(mo), day: Int(d), hour: Int(h), minute: Int(mi), second: s)
  }
}
/// Result of splitDeg (swe_split_deg, manual 18.6.8).
public struct SplitDeg: Sendable, Equatable {
  /// Degrees.
  public var degrees: Int
  /// Minutes of arc.
  public var minutes: Int
  /// Seconds of arc.
  public var seconds: Int
  /// Fraction of a second.
  public var secondFraction: Double
  /// zodiac sign or nakshatra with .zodiacal / .nakshatra, else +1 / -1
  public var sign: Int
}
/// Options of splitDeg (SE_SPLIT_DEG_*, manual 18.6.8).
public struct SplitDegOptions: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// C: `SE_SPLIT_DEG_ROUND_SEC` (swephexp.h).
  public static let roundSeconds = SplitDegOptions(rawValue: SE_SPLIT_DEG_ROUND_SEC)
  /// C: `SE_SPLIT_DEG_ROUND_MIN` (swephexp.h).
  public static let roundMinutes = SplitDegOptions(rawValue: SE_SPLIT_DEG_ROUND_MIN)
  /// C: `SE_SPLIT_DEG_ROUND_DEG` (swephexp.h).
  public static let roundDegrees = SplitDegOptions(rawValue: SE_SPLIT_DEG_ROUND_DEG)
  /// C: `SE_SPLIT_DEG_ZODIACAL` (swephexp.h).
  public static let zodiacal = SplitDegOptions(rawValue: SE_SPLIT_DEG_ZODIACAL)
  /// C: `SE_SPLIT_DEG_NAKSHATRA` (swephexp.h).
  public static let nakshatra = SplitDegOptions(rawValue: SE_SPLIT_DEG_NAKSHATRA)
  /// Don't round to the next sign, e.g. 29.9999999 is rounded to 29d59'59" (or 29d59' or 29d).
  /// C: `SE_SPLIT_DEG_KEEP_SIGN` (swephexp.h).
  public static let keepSign = SplitDegOptions(rawValue: SE_SPLIT_DEG_KEEP_SIGN)
  /// Don't round to next degree.
  /// C: `SE_SPLIT_DEG_KEEP_DEG` (swephexp.h).
  public static let keepDegree = SplitDegOptions(rawValue: SE_SPLIT_DEG_KEEP_DEG)
}
extension Ephemeris {
  /// UTC date to Julian days in TT and UT1 (swe_utc_to_jd).
  public func utcToJd(_ d: DateTime, gregorian: Bool = true) throws -> (et: Double, ut: Double) {
    var dret = [0.0, 0.0]
    var serr = errBuf()
    let ret = swe_ctx_utc_to_jd(ctx, Int32(d.year), Int32(d.month), Int32(d.day), Int32(d.hour), Int32(d.minute), d.second, gregorian ? SE_GREG_CAL : SE_JUL_CAL, &dret, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return (dret[0], dret[1])
  }
  /// Julian day in TT to UTC (swe_jdet_to_utc).
  public func jdetToUtc(_ tjdET: Double, gregorian: Bool = true) -> DateTime {
    DateTime.fromC { y, mo, d, h, mi, s in swe_ctx_jdet_to_utc(ctx, tjdET, gregorian ? SE_GREG_CAL : SE_JUL_CAL, y, mo, d, h, mi, s) }
  }
  /// Julian day in UT1 to UTC (swe_jdut1_to_utc).
  public func jdut1ToUtc(_ tjdUT: Double, gregorian: Bool = true) -> DateTime {
    DateTime.fromC { y, mo, d, h, mi, s in swe_ctx_jdut1_to_utc(ctx, tjdUT, gregorian ? SE_GREG_CAL : SE_JUL_CAL, y, mo, d, h, mi, s) }
  }
  /// Delta T in days (swe_deltat), SE's older function; safe only if the
  /// same ephemeris flag and files are used throughout; better deltatEx
  /// (manual 10.2).
  public func deltat(_ tjdUT: Double) -> Double {
    swe_ctx_deltat(ctx, tjdUT)
  }
  /// Delta T in days (swe_deltat_ex, manual 10.1); serr of the C function
  /// contains warnings only, returned as warning.
  public func deltatEx(_ tjdUT: Double, flags: CalcFlags = []) -> (deltaT: Double, warning: String?) {
    var serr = errBuf()
    let dt = swe_ctx_deltat_ex(ctx, tjdUT, flags.cValue, &serr)
    return (dt, warning(serr))
  }
  /// Equation of time LAT - LMT in days, input UT (swe_time_equ).
  public func timeEqu(_ tjdUT: Double) throws -> Double {
    var te = 0.0
    var serr = errBuf()
    let ret = swe_ctx_time_equ(ctx, tjdUT, &te, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return te
  }
  /// Local Mean Time to Local Apparent Time (swe_lmt_to_lat); geolon east
  /// positive.
  public func lmtToLat(_ tjdLMT: Double, geolon: Double) throws -> Double {
    var t = 0.0
    var serr = errBuf()
    let ret = swe_ctx_lmt_to_lat(ctx, tjdLMT, geolon, &t, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return t
  }
  /// Local Apparent Time to Local Mean Time (swe_lat_to_lmt).
  public func latToLmt(_ tjdLAT: Double, geolon: Double) throws -> Double {
    var t = 0.0
    var serr = errBuf()
    let ret = swe_ctx_lat_to_lmt(ctx, tjdLAT, geolon, &t, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return t
  }
  /// Sidereal time at Greenwich in hours (swe_sidtime).
  public func sidtime(_ tjdUT: Double) -> Double {
    swe_ctx_sidtime(ctx, tjdUT)
  }
  /// Sidereal time at Greenwich in hours with given obliquity eps and
  /// nutation in longitude nut, both in degrees (swe_sidtime0, manual 17).
  public func sidtime0(_ tjdUT: Double, eps: Double, nut: Double) -> Double {
    swe_ctx_sidtime0(ctx, tjdUT, eps, nut)
  }
  /// Splits decimal degrees into degrees, minutes, seconds (swe_split_deg).
  public func splitDeg(_ ddeg: Double, options: SplitDegOptions = []) -> SplitDeg {
    var d: Int32 = 0
    var m: Int32 = 0
    var s: Int32 = 0
    var f = 0.0
    var sg: Int32 = 0
    swe_ctx_split_deg(ctx, ddeg, options.rawValue, &d, &m, &s, &f, &sg)
    return SplitDeg(degrees: Int(d), minutes: Int(m), seconds: Int(s), secondFraction: f, sign: Int(sg))
  }
}
