// Nodes and apsides, Kepler elements, orbital distances (manual chapter 7).
internal import _CSwisseph3
/// Method of nodAps (SE_NODBIT_*, manual 7.1); [] = .mean.
public struct NodesMethod: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// mean nodes and apsides for the Moon and Mercury - Neptune, osculating
  /// ones for Pluto and the asteroids (default)
  public static let mean = NodesMethod(rawValue: SE_NODBIT_MEAN)
  /// osculating for all bodies
  public static let osculating = NodesMethod(rawValue: SE_NODBIT_OSCU)
  /// osculating, from barycentric positions beyond Jupiter
  public static let osculatingBarycentric = NodesMethod(rawValue: SE_NODBIT_OSCU_BAR)
  /// second focal point of the ellipse instead of the aphelion
  public static let focalPoint = NodesMethod(rawValue: SE_NODBIT_FOPOINT)
}
/// Nodes and apsides: positions as calc (manual 7.1).
public struct NodesApsides: Sendable, Equatable {
  /// Ascending node.
  public var ascending: Position
  /// Descending node.
  public var descending: Position
  /// Perihelion.
  public var perihelion: Position
  /// aphelion, or the second focal point with .focalPoint
  public var aphelion: Position
}
/// Osculating Kepler elements and periods (dret[0...16], manual 7.2).
public struct OrbitalElements: Sendable, Equatable {
  /// The values dret[0...16] of the C library.
  public var dret: [Double]
  /// Semimajor axis (a), dret[0].
  public var semimajorAxis: Double { dret[0] }
  /// Eccentricity (e), dret[1].
  public var eccentricity: Double { dret[1] }
  /// Inclination, dret[2].
  public var inclination: Double { dret[2] }
  /// Longitude of the ascending node, dret[3].
  public var ascendingNode: Double { dret[3] }
  /// Argument of periapsis, dret[4].
  public var argumentOfPeriapsis: Double { dret[4] }
  /// Longitude of periapsis, dret[5].
  public var longitudeOfPeriapsis: Double { dret[5] }
  /// Mean anomaly at epoch, dret[6].
  public var meanAnomaly: Double { dret[6] }
  /// True anomaly at epoch, dret[7].
  public var trueAnomaly: Double { dret[7] }
  /// Eccentric anomaly at epoch, dret[8].
  public var eccentricAnomaly: Double { dret[8] }
  /// Mean longitude at epoch, dret[9].
  public var meanLongitude: Double { dret[9] }
  /// sidereal orbital period in tropical years
  public var siderealPeriod: Double { dret[10] }
  /// Mean daily motion, dret[11].
  public var meanDailyMotion: Double { dret[11] }
  /// tropical period in years
  public var tropicalPeriod: Double { dret[12] }
  /// synodic period in days, negative for inner planets and the Moon
  public var synodicPeriod: Double { dret[13] }
  /// time of perihelion passage (JD)
  public var perihelionPassage: Double { dret[14] }
  /// Perihelion distance, dret[15].
  public var perihelionDistance: Double { dret[15] }
  /// Aphelion distance, dret[16].
  public var aphelionDistance: Double { dret[16] }
}
extension Ephemeris {
  /// Nodes and apsides of a body, TT (swe_nod_aps).
  public func nodAps(_ tjdET: Double, body: Body, flags: CalcFlags = .speed, method: NodesMethod = .mean) throws -> NodesApsides {
    try nodes { a, d, p, q, serr in swe_ctx_nod_aps(ctx, tjdET, body.rawValue, flags.cValue, method.rawValue, a, d, p, q, serr) }
  }
  /// Nodes and apsides, UT (swe_nod_aps_ut).
  public func nodApsUT(_ tjdUT: Double, body: Body, flags: CalcFlags = .speed, method: NodesMethod = .mean) throws -> NodesApsides {
    try nodes { a, d, p, q, serr in swe_ctx_nod_aps_ut(ctx, tjdUT, body.rawValue, flags.cValue, method.rawValue, a, d, p, q, serr) }
  }
  /// Osculating Kepler elements and periods, TT (swe_get_orbital_elements;
  /// dret[50] as the manual requires).
  public func orbitalElements(_ tjdET: Double, body: Body, flags: CalcFlags = []) throws -> OrbitalElements {
    var dret = [Double](repeating: 0, count: 50)
    var serr = errBuf()
    let ret = swe_ctx_get_orbital_elements(ctx, tjdET, body.rawValue, flags.cValue, &dret, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return OrbitalElements(dret: Array(dret[0..<17]))
  }
  /// Maximum, minimum and current true distance of a body, TT
  /// (swe_orbit_max_min_true_distance); .heliocentric for heliocentric
  /// (manual 7.3).
  public func orbitMaxMinTrueDistance(_ tjdET: Double, body: Body, flags: CalcFlags = []) throws -> (max: Double, min: Double, true: Double) {
    var dmax = 0.0
    var dmin = 0.0
    var dtrue = 0.0
    var serr = errBuf()
    let ret = swe_ctx_orbit_max_min_true_distance(ctx, tjdET, body.rawValue, flags.cValue, &dmax, &dmin, &dtrue, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return (dmax, dmin, dtrue)
  }
  func nodes(_ fn: (UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> NodesApsides {
    var a = [Double](repeating: 0, count: 6)
    var d = [Double](repeating: 0, count: 6)
    var p = [Double](repeating: 0, count: 6)
    var q = [Double](repeating: 0, count: 6)
    var serr = errBuf()
    let ret = a.withUnsafeMutableBufferPointer { ap in
      d.withUnsafeMutableBufferPointer { dp in
        p.withUnsafeMutableBufferPointer { pp in
          q.withUnsafeMutableBufferPointer { qp in
            serr.withUnsafeMutableBufferPointer { e in fn(ap.baseAddress!, dp.baseAddress!, pp.baseAddress!, qp.baseAddress!, e.baseAddress!) }
          }
        }
      }
    }
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    let f = CalcFlags(rawValue: ret)
    let w = warning(serr)
    return NodesApsides(ascending: Position(values: a, flags: f, warning: w), descending: Position(values: d, flags: f, warning: w), perihelion: Position(values: p, flags: f, warning: w), aphelion: Position(values: q, flags: f, warning: w))
  }
}
