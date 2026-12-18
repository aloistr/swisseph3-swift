// Heliacal events and visibility (manual 8.17 - 8.19). The object is a
// body (its name is passed, as swetest does) or a fixed star.
internal import _CSwisseph3
/// Heliacal event (event_type, manual 8.17).
public enum HeliacalEventType: Int32, Sendable {
  /// morning first (all visible planets and stars)
  case heliacalRising = 1
  /// evening last (all visible planets and stars)
  case heliacalSetting = 2
  /// evening first (Mercury, Venus, Moon)
  case eveningFirst = 3
  /// morning last (Mercury, Venus, Moon)
  case morningLast = 4
}
/// Options of the heliacal functions that the manual documents (8.17); the
/// other SE_HELFLAG_* bits are for tests ("do not use them").
public struct HeliacalOptions: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// use the optical values of Observer (binocular, telescope)
  public static let opticalParams = HeliacalOptions(rawValue: SE_HELFLAG_OPTICAL_PARAMS)
  /// only the date, no start/optimum/end of visibility (faster)
  public static let noDetails = HeliacalOptions(rawValue: SE_HELFLAG_NO_DETAILS)
  /// as if the Sun were at the nadir
  public static let visibilityLimitDark = HeliacalOptions(rawValue: SE_HELFLAG_VISLIM_DARK)
  /// as if the Moon were at the nadir
  public static let visibilityLimitNoMoon = HeliacalOptions(rawValue: SE_HELFLAG_VISLIM_NOMOON)
}
/// Result of heliacalUT (dret[0...2], manual 8.17): Julian days UT.
public struct HeliacalEvent: Sendable, Equatable {
  /// Start of visibility (JD UT), dret[0].
  public var visibilityStart: Double
  /// Optimum visibility (JD UT), dret[1].
  public var visibilityOptimum: Double
  /// End of visibility (JD UT), dret[2].
  public var visibilityEnd: Double
}
/// Result of visLimitMag (manual 8.18).
public struct VisibilityLimit: Sendable, Equatable {
  /// return value: -2 object below horizon, 0 photopic vision, bit 1
  /// scotopic vision, bit 2 near the limit photopic/scotopic
  public var code: Int32
  /// The values dret[0...7] of the C library.
  public var dret: [Double]
  /// The object is below the horizon (return value -2).
  public var belowHorizon: Bool { code == -2 }
  /// Scotopic vision (bit 1 of the return value).
  public var scotopic: Bool { code >= 0 && code & 1 != 0 }
  /// Near the limit of photopic and scotopic vision (bit 2).
  public var nearPhotopicScotopicLimit: Bool { code >= 0 && code & 2 != 0 }
  /// limiting visual magnitude: the object is visible if its magnitude is smaller
  public var limitingMagnitude: Double { dret[0] }
  /// Altitude of the object, dret[1].
  public var objectAltitude: Double { dret[1] }
  /// Azimuth of the object, dret[2].
  public var objectAzimuth: Double { dret[2] }
  /// Altitude of the Sun, dret[3].
  public var sunAltitude: Double { dret[3] }
  /// Azimuth of the Sun, dret[4].
  public var sunAzimuth: Double { dret[4] }
  /// Altitude of the Moon, dret[5].
  public var moonAltitude: Double { dret[5] }
  /// Azimuth of the Moon, dret[6].
  public var moonAzimuth: Double { dret[6] }
  /// Magnitude of the object, dret[7].
  public var objectMagnitude: Double { dret[7] }
}
/// Details of a heliacal event (darr[50], manual 8.19; names as there).
public struct HeliacalDetails: Sendable, Equatable {
  /// The array darr[50] of the C library (manual 8.19).
  public var darr: [Double]
  /// topocentric altitude of the object (unrefracted), apparent altitude,
  /// geocentric altitude, azimuth
  public var objectAltitude: Double { darr[0] }
  /// Apparent (refracted) altitude of the object, darr[1].
  public var objectApparentAltitude: Double { darr[1] }
  /// Geocentric altitude of the object, darr[2].
  public var objectGeocentricAltitude: Double { darr[2] }
  /// Azimuth of the object, darr[3].
  public var objectAzimuth: Double { darr[3] }
  /// Topocentric altitude of the Sun, darr[4].
  public var sunAltitude: Double { darr[4] }
  /// Azimuth of the Sun, darr[5].
  public var sunAzimuth: Double { darr[5] }
  /// actual topocentric and geocentric arcus visionis
  public var topocentricArcusVisionis: Double { darr[6] }
  /// Actual (geocentric) arcus visionis, darr[7].
  public var arcusVisionis: Double { darr[7] }
  /// difference of object's and sun's azimuth, longitude difference
  public var azimuthDifference: Double { darr[8] }
  /// Actual longitude difference of object and Sun, darr[9].
  public var longitudeDifference: Double { darr[9] }
  /// extinction coefficient
  public var extinction: Double { darr[10] }
  /// Smallest topocentric arcus visionis, darr[11].
  public var minimumTopocentricArcusVisionis: Double { darr[11] }
  /// first, optimum and last time of visibility according to VR (JD)
  public var firstVisible: Double { darr[12] }
  /// Optimum time of visibility according to VR (JD), darr[13].
  public var optimumVisible: Double { darr[13] }
  /// Last time of visibility according to VR (JD), darr[14].
  public var lastVisible: Double { darr[14] }
  /// best time according to Yallop (JD)
  public var bestYallop: Double { darr[15] }
  /// crescent width of the Moon
  public var moonCrescentWidth: Double { darr[16] }
  /// q-test value and criterion of Yallop
  public var yallopQ: Double { darr[17] }
  /// q-test criterion of Yallop, darr[18].
  public var yallopCriterion: Double { darr[18] }
  /// Parallax of the object, darr[19].
  public var objectParallax: Double { darr[19] }
  /// Magnitude of the object, darr[20].
  public var objectMagnitude: Double { darr[20] }
  /// rise/set time of object and Sun, and their difference (JD)
  public var objectRiseSet: Double { darr[21] }
  /// Rise/set time of the Sun (JD), darr[22].
  public var sunRiseSet: Double { darr[22] }
  /// Rise/set time of the object minus that of the Sun, darr[23].
  public var lag: Double { darr[23] }
  /// duration of visibility
  public var visibilityDuration: Double { darr[24] }
  /// crescent length of the Moon
  public var moonCrescentLength: Double { darr[25] }
  /// illumination in %
  public var illumination: Double { darr[27] }
}
/// Result of heliacalAngle (dret[0...2]; swehel.c comment of HeliacalAngle,
/// not described in the manual).
public struct HeliacalAngle: Sendable, Equatable {
  /// Object's altitude in degrees, dret[0].
  public var objectAltitude: Double
  /// Arcus visionis (object's - sun's altitude), dret[1].
  public var arcusVisionis: Double
  /// Sun's altitude, dret[2].
  public var sunAltitude: Double
}
extension Ephemeris {
  /// Next heliacal event of a body or star after tjdStart (swe_heliacal_ut).
  public func heliacalUT(_ tjdStart: Double, of target: Target, event: HeliacalEventType, geo: GeoPos, atmosphere: Atmosphere = Atmosphere(), observer: Observer = Observer(), flags: CalcFlags = [], options: HeliacalOptions = []) throws -> HeliacalEvent {
    let d = try heliacalCall(target, geo, atmosphere, observer) { name, dgeo, datm, dobs, dret, serr in
      swe_ctx_heliacal_ut(ctx, tjdStart, dgeo, datm, dobs, name, event.rawValue, flags.cValue | options.rawValue, dret, serr)
    }
    return HeliacalEvent(visibilityStart: d.dret[0], visibilityOptimum: d.dret[1], visibilityEnd: d.dret[2])
  }
  /// Details of a heliacal event at tjdUT (swe_heliacal_pheno_ut).
  public func heliacalPhenoUT(_ tjdUT: Double, of target: Target, event: HeliacalEventType, geo: GeoPos, atmosphere: Atmosphere = Atmosphere(), observer: Observer = Observer(), flags: CalcFlags = [], options: HeliacalOptions = []) throws -> HeliacalDetails {
    let d = try heliacalCall(target, geo, atmosphere, observer) { name, dgeo, datm, dobs, dret, serr in
      swe_ctx_heliacal_pheno_ut(ctx, tjdUT, dgeo, datm, dobs, name, event.rawValue, flags.cValue | options.rawValue, dret, serr)
    }
    return HeliacalDetails(darr: d.dret)
  }
  /// Limiting visual magnitude in dark skies (swe_vis_limit_mag); "object
  /// below horizon" (-2) is a result, not an error.
  public func visLimitMag(_ tjdUT: Double, of target: Target, geo: GeoPos, atmosphere: Atmosphere = Atmosphere(), observer: Observer = Observer(), flags: CalcFlags = [], options: HeliacalOptions = []) throws -> VisibilityLimit {
    let d = try heliacalCall(target, geo, atmosphere, observer, okBelow: -2) { name, dgeo, datm, dobs, dret, serr in
      swe_ctx_vis_limit_mag(ctx, tjdUT, dgeo, datm, dobs, name, flags.cValue | options.rawValue, dret, serr)
    }
    return VisibilityLimit(code: d.ret, dret: Array(d.dret[0..<8]))
  }
  /// Critical angles for the visibility of an object of a magnitude
  /// (swe_heliacal_angle; not described in the manual).
  public func heliacalAngle(_ tjdUT: Double, geo: GeoPos, atmosphere: Atmosphere = Atmosphere(), observer: Observer = Observer(), flags: CalcFlags = [], options: HeliacalOptions = [], magnitude: Double, aziObject: Double, aziSun: Double, aziMoon: Double, altMoon: Double) throws -> HeliacalAngle {
    let d = try heliacalCall(nil, geo, atmosphere, observer) { _, dgeo, datm, dobs, dret, serr in
      swe_ctx_heliacal_angle(ctx, tjdUT, dgeo, datm, dobs, flags.cValue | options.rawValue, magnitude, aziObject, aziSun, aziMoon, altMoon, dret, serr)
    }
    return HeliacalAngle(objectAltitude: d.dret[0], arcusVisionis: d.dret[1], sunAltitude: d.dret[2])
  }
  /// Topocentric arcus visionis in degrees for an object of a magnitude at
  /// altitude altObject (swe_topo_arcus_visionis; not described in the manual).
  public func topoArcusVisionis(_ tjdUT: Double, geo: GeoPos, atmosphere: Atmosphere = Atmosphere(), observer: Observer = Observer(), flags: CalcFlags = [], options: HeliacalOptions = [], magnitude: Double, aziObject: Double, altObject: Double, aziSun: Double, aziMoon: Double, altMoon: Double) throws -> Double {
    let d = try heliacalCall(nil, geo, atmosphere, observer) { _, dgeo, datm, dobs, dret, serr in
      swe_ctx_topo_arcus_visionis(ctx, tjdUT, dgeo, datm, dobs, flags.cValue | options.rawValue, magnitude, aziObject, altObject, aziSun, aziMoon, altMoon, dret, serr)
    }
    return d.dret[0]
  }
  // common call: object name buffer, geo/atm/obs arrays, dret[50], serr;
  // C return value < 0 throws, except okBelow (vis_limit_mag: -2)
  func heliacalCall(_ target: Target?, _ geo: GeoPos, _ atm: Atmosphere, _ obs: Observer, okBelow: Int32? = nil, _ fn: (UnsafeMutablePointer<CChar>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> (ret: Int32, dret: [Double]) {
    var objName: String? = nil
    if let target {
      switch target {
      case .body(let b): objName = name(of: b)
      case .star(let s): objName = s
      }
    }
    var name = nameBuf(objName)
    var dgeo = geo.cArray
    var datm = atm.cArray
    var dobs = obs.cArray
    var dret = [Double](repeating: 0, count: 50)
    var serr = errBuf()
    let ret = name.withUnsafeMutableBufferPointer { n in
      dgeo.withUnsafeMutableBufferPointer { g in
        datm.withUnsafeMutableBufferPointer { a in
          dobs.withUnsafeMutableBufferPointer { o in
            dret.withUnsafeMutableBufferPointer { r in
              serr.withUnsafeMutableBufferPointer { e in
                fn(n.baseAddress!, g.baseAddress!, a.baseAddress!, o.baseAddress!, r.baseAddress!, e.baseAddress!)
              }
            }
          }
        }
      }
    }
    if ret < 0 && ret != okBelow {
      throw SwissephError(message: cString(serr))
    }
    return (ret, dret)
  }
}
