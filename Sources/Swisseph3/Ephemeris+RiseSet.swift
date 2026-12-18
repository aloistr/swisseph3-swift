// Rising, setting, meridian transits, horizontal coordinates, phenomena
// (manual 8.12 - 8.15).
internal import _CSwisseph3
/// Event of riseTrans (rsmi, manual 8.12): one of .rise, .set,
/// .upperTransit, .lowerTransit, plus option bits.
public struct RiseTransEvent: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// Rising (manual 8.12).
  /// C: `SE_CALC_RISE` (swephexp.h).
  public static let rise = RiseTransEvent(rawValue: SE_CALC_RISE)
  /// Setting.
  /// C: `SE_CALC_SET` (swephexp.h).
  public static let set = RiseTransEvent(rawValue: SE_CALC_SET)
  /// upper meridian transit (southern for northern latitudes)
  public static let upperTransit = RiseTransEvent(rawValue: SE_CALC_MTRANSIT)
  /// lower meridian transit (northern, below the horizon)
  public static let lowerTransit = RiseTransEvent(rawValue: SE_CALC_ITRANSIT)
  /// Rising or setting of the disc center.
  /// C: `SE_BIT_DISC_CENTER` (swephexp.h).
  public static let discCenter = RiseTransEvent(rawValue: SE_BIT_DISC_CENTER)
  /// Rising or setting of the lower limb of the disc.
  /// C: `SE_BIT_DISC_BOTTOM` (swephexp.h).
  public static let discBottom = RiseTransEvent(rawValue: SE_BIT_DISC_BOTTOM)
  /// geocentric position, ecliptic latitude ignored
  public static let geocentricNoEclipticLatitude = RiseTransEvent(rawValue: SE_BIT_GEOCTR_NO_ECL_LAT)
  /// Refraction is not considered.
  /// C: `SE_BIT_NO_REFRACTION` (swephexp.h).
  public static let noRefraction = RiseTransEvent(rawValue: SE_BIT_NO_REFRACTION)
  /// Begin or end of civil twilight.
  /// C: `SE_BIT_CIVIL_TWILIGHT` (swephexp.h).
  public static let civilTwilight = RiseTransEvent(rawValue: SE_BIT_CIVIL_TWILIGHT)
  /// Begin or end of nautical twilight.
  /// C: `SE_BIT_NAUTIC_TWILIGHT` (swephexp.h).
  public static let nauticalTwilight = RiseTransEvent(rawValue: SE_BIT_NAUTIC_TWILIGHT)
  /// Begin or end of astronomical twilight.
  /// C: `SE_BIT_ASTRO_TWILIGHT` (swephexp.h).
  public static let astronomicalTwilight = RiseTransEvent(rawValue: SE_BIT_ASTRO_TWILIGHT)
  /// neglect the effect of distance on disc size
  public static let fixedDiscSize = RiseTransEvent(rawValue: SE_BIT_FIXED_DISC_SIZE)
  /// disc center, no refraction
  public static let astrologicalRising = RiseTransEvent(rawValue: SE_BIT_ASTROLOGICAL_RISING)
  /// risings according to Hindu astrology
  public static let hinduRising = RiseTransEvent(rawValue: SE_BIT_HINDU_RISING)
}
/// Coordinate system of azalt / azaltRev (SE_ECL2HOR / SE_EQU2HOR,
/// SE_HOR2ECL / SE_HOR2EQU).
public enum CoordinateSystem: Sendable {
  /// Ecliptic coordinates (SE_ECL2HOR, SE_HOR2ECL).
  case ecliptic
  /// Equatorial coordinates (SE_EQU2HOR, SE_HOR2EQU).
  case equatorial
  var toHorizon: Int32 { self == .ecliptic ? SE_ECL2HOR : SE_EQU2HOR }
  var fromHorizon: Int32 { self == .ecliptic ? SE_HOR2ECL : SE_HOR2EQU }
}
/// Horizontal coordinates (xaz[3], manual 8.14): azimuth measured from
/// the south point, true and apparent (refracted) altitude, degrees.
public struct Horizontal: Sendable, Equatable {
  /// Azimuth in degrees, measured from the south point (manual 8.14).
  public var azimuth: Double
  /// True altitude above the horizon in degrees.
  public var trueAltitude: Double
  /// Apparent (refracted) altitude in degrees.
  public var apparentAltitude: Double
}
/// Phenomena of a body (attr[20], manual 8.13).
public struct Phenomena: Sendable, Equatable {
  /// The array attr[20] of the C library.
  public var attr: [Double]
  /// Text of serr on success, nil if none.
  public var warning: String?
  /// phase angle (Earth - body - Sun) in degrees
  public var phaseAngle: Double { attr[0] }
  /// phase: illuminated fraction of the disc
  public var phase: Double { attr[1] }
  /// elongation in degrees
  public var elongation: Double { attr[2] }
  /// apparent diameter of the disc in degrees
  public var apparentDiameter: Double { attr[3] }
  /// apparent magnitude
  public var magnitude: Double { attr[4] }
}
extension Ephemeris {
  /// Next rising, setting or meridian transit of a body or star after
  /// tjdUT (swe_rise_trans; with horizonHeight swe_rise_trans_true_hor,
  /// height of the local horizon in degrees). nil if the body is
  /// circumpolar (C return value -2). atpress 0: estimated from the
  /// altitude of geo (manual 8.12).
  public func riseTrans(_ tjdUT: Double, of target: Target, event: RiseTransEvent, flags: CalcFlags = [], geo: GeoPos, atpress: Double = 0, attemp: Double = 0, horizonHeight: Double? = nil) throws -> Double? {
    var name = nameBuf(target.starName)
    var geopos = geo.cArray
    var tret = 0.0
    var serr = errBuf()
    let ret: Int32
    if let horhgt = horizonHeight {
      ret = swe_ctx_rise_trans_true_hor(ctx, tjdUT, target.bodyNumber, &name, flags.cValue, event.rawValue, &geopos, atpress, attemp, horhgt, &tret, &serr)
    } else {
      ret = swe_ctx_rise_trans(ctx, tjdUT, target.bodyNumber, &name, flags.cValue, event.rawValue, &geopos, atpress, attemp, &tret, &serr)
    }
    if ret == -2 {
      return nil
    }
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return tret
  }
  /// Ecliptic or equatorial position to horizontal coordinates (swe_azalt).
  public func azalt(_ tjdUT: Double, from system: CoordinateSystem, geo: GeoPos, atpress: Double = 0, attemp: Double = 0, position: Spherical) -> Horizontal {
    var geopos = geo.cArray
    var x = Array(position.cArray.prefix(3))
    var xaz = [Double](repeating: 0, count: 3)
    swe_ctx_azalt(ctx, tjdUT, system.toHorizon, &geopos, atpress, attemp, &x, &xaz)
    return Horizontal(azimuth: xaz[0], trueAltitude: xaz[1], apparentAltitude: xaz[2])
  }
  /// Azimuth and true altitude to ecliptic or equatorial coordinates
  /// (swe_azalt_rev, manual 8.15): longitude / right ascension and
  /// latitude / declination.
  public func azaltRev(_ tjdUT: Double, to system: CoordinateSystem, geo: GeoPos, azimuth: Double, trueAltitude: Double) -> (longitude: Double, latitude: Double) {
    var geopos = geo.cArray
    var x = [azimuth, trueAltitude]
    var xout = [Double](repeating: 0, count: 3)
    swe_ctx_azalt_rev(ctx, tjdUT, system.fromHorizon, &geopos, &x, &xout)
    return (xout[0], xout[1])
  }
  /// Phase angle, phase, elongation, diameter, magnitude (swe_pheno), TT.
  public func pheno(_ tjdET: Double, body: Body, flags: CalcFlags = []) throws -> Phenomena {
    try phenomena { attr, serr in swe_ctx_pheno(ctx, tjdET, body.rawValue, flags.cValue, attr, serr) }
  }
  /// Phenomena, UT (swe_pheno_ut).
  public func phenoUT(_ tjdUT: Double, body: Body, flags: CalcFlags = []) throws -> Phenomena {
    try phenomena { attr, serr in swe_ctx_pheno_ut(ctx, tjdUT, body.rawValue, flags.cValue, attr, serr) }
  }
  func phenomena(_ fn: (UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> Phenomena {
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = attr.withUnsafeMutableBufferPointer { a in
      serr.withUnsafeMutableBufferPointer { e in fn(a.baseAddress!, e.baseAddress!) }
    }
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return Phenomena(attr: attr, warning: warning(serr))
  }
}
