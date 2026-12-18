// Solar and lunar eclipses, occultations by the Moon (manual 8.2 - 8.11).
// C arrays: tret[10], attr[20], geopos[10] as the manual requires; the
// named fields follow the tables of the manual, the arrays stay available.
// Occultations have the same layout as solar eclipses (manual 8.6 - 8.8).
internal import _CSwisseph3
/// Attributes of a solar eclipse or an occultation at a place and time
/// (attr[], manual 8.2, 8.4, 8.8). For occultations "sun" is the occulted
/// object; nasaMagnitude and saros only for solar eclipses.
public struct EclipseAttributes: Sendable, Equatable {
  /// The array attr[20] of the C library.
  public var attr: [Double]
  /// fraction of the diameter covered by the Moon (magnitude), attr[0]
  public var fractionOfDiameter: Double { attr[0] }
  /// ratio of lunar diameter to solar (object's) diameter, attr[1]
  public var diameterRatio: Double { attr[1] }
  /// fraction of the disc covered (obscuration), attr[2]
  public var obscuration: Double { attr[2] }
  /// diameter of the core shadow in km, attr[3]
  public var coreShadowDiameter: Double { attr[3] }
  /// azimuth, true and apparent altitude of the Sun (object), attr[4...6]
  public var azimuth: Double { attr[4] }
  /// True altitude of the Sun (object) above the horizon, attr[5].
  public var trueAltitude: Double { attr[5] }
  /// Apparent altitude of the Sun (object), attr[6].
  public var apparentAltitude: Double { attr[6] }
  /// angular distance of the Moon from the Sun (object) in degrees, attr[7]
  public var elongation: Double { attr[7] }
  /// magnitude as in NASA's catalogs, attr[8]
  public var nasaMagnitude: Double { attr[8] }
  /// saros series and member number, attr[9], attr[10] (-99999999 if not available)
  public var sarosSeries: Double { attr[9] }
  /// Saros member number, attr[10].
  public var sarosMember: Double { attr[10] }
}
/// Global solar eclipse or occultation (tret[], manual 8.3, 8.7).
public struct GlobalEclipse: Sendable, Equatable {
  /// Type of the eclipse (return value of the C function).
  public var type: EclipseType
  /// The array tret[10] of the C library.
  public var tret: [Double]
  /// Time of the maximum eclipse (JD UT), tret[0].
  public var maximum: Double { tret[0] }
  /// time when the eclipse takes place at local apparent noon
  public var localNoon: Double { tret[1] }
  /// Begin of the eclipse (JD UT), tret[2].
  public var begin: Double { tret[2] }
  /// End of the eclipse, tret[3].
  public var end: Double { tret[3] }
  /// Begin of totality, tret[4].
  public var totalityBegin: Double { tret[4] }
  /// End of totality, tret[5].
  public var totalityEnd: Double { tret[5] }
  /// Begin of the center line, tret[6].
  public var centerLineBegin: Double { tret[6] }
  /// End of the center line, tret[7].
  public var centerLineEnd: Double { tret[7] }
}
/// Solar eclipse or occultation at a place (tret[], attr[], manual 8.2, 8.6).
public struct LocalEclipse: Sendable, Equatable {
  /// Type of the eclipse (return value of the C function).
  public var type: EclipseType
  /// The array tret[10] of the C library.
  public var tret: [Double]
  /// Attributes at the maximum.
  public var attributes: EclipseAttributes
  /// Time of the maximum (JD UT), tret[0].
  public var maximum: Double { tret[0] }
  /// First contact, tret[1].
  public var firstContact: Double { tret[1] }
  /// Second contact, tret[2].
  public var secondContact: Double { tret[2] }
  /// Third contact, tret[3].
  public var thirdContact: Double { tret[3] }
  /// Fourth contact, tret[4].
  public var fourthContact: Double { tret[4] }
  /// sunrise / sunset between first and fourth contact (for occultations
  /// not implemented, manual 8.6)
  public var sunrise: Double { tret[5] }
  /// Sunset between first and fourth contact, tret[6].
  public var sunset: Double { tret[6] }
}
/// Where an eclipse or occultation is central or maximal (manual 8.5, 8.8).
public struct EclipseWhere: Sendable, Equatable {
  /// Type of the eclipse (return value of the C function).
  public var type: EclipseType
  /// geographic longitude and latitude of the central line / maximum
  public var longitude: Double
  /// Geographic latitude of the central line / maximum.
  public var latitude: Double
  /// Attributes at that place.
  public var attributes: EclipseAttributes
}
/// Circumstances at a place and time (sol_eclipse_how, lun_eclipse_how).
public struct EclipseHow<Attributes: Sendable & Equatable>: Sendable, Equatable {
  /// Type of the eclipse (return value of the C function).
  public var type: EclipseType
  /// Attributes at the place and time.
  public var attributes: Attributes
}
/// Attributes of a lunar eclipse (attr[], manual 8.9, 8.11).
public struct LunarEclipseAttributes: Sendable, Equatable {
  /// The array attr[20] of the C library.
  public var attr: [Double]
  /// Umbral magnitude, attr[0].
  public var umbralMagnitude: Double { attr[0] }
  /// Penumbral magnitude, attr[1].
  public var penumbralMagnitude: Double { attr[1] }
  /// azimuth, true and apparent altitude of the Moon, attr[4...6] (not
  /// implemented in lun_eclipse_how, manual 8.11)
  public var azimuth: Double { attr[4] }
  /// True altitude of the Moon, attr[5].
  public var trueAltitude: Double { attr[5] }
  /// Apparent altitude of the Moon, attr[6].
  public var apparentAltitude: Double { attr[6] }
  /// distance of the Moon from opposition in degrees, attr[7]
  public var distanceFromOpposition: Double { attr[7] }
  /// saros series and member number, attr[9], attr[10]
  public var sarosSeries: Double { attr[9] }
  /// Saros member number, attr[10].
  public var sarosMember: Double { attr[10] }
}
/// Lunar eclipse (tret[], manual 8.9, 8.10); moonrise and moonset only for
/// lunEclipseWhenLoc.
public struct LunarEclipse: Sendable, Equatable {
  /// Type of the eclipse (return value of the C function).
  public var type: EclipseType
  /// The array tret[10] of the C library.
  public var tret: [Double]
  /// nil for lunEclipseWhen
  public var attributes: LunarEclipseAttributes?
  /// Time of the maximum (JD UT), tret[0].
  public var maximum: Double { tret[0] }
  /// Begin of the partial phase, tret[2].
  public var partialBegin: Double { tret[2] }
  /// End of the partial phase, tret[3].
  public var partialEnd: Double { tret[3] }
  /// Begin of totality, tret[4].
  public var totalityBegin: Double { tret[4] }
  /// End of totality, tret[5].
  public var totalityEnd: Double { tret[5] }
  /// Begin of the penumbral phase, tret[6].
  public var penumbralBegin: Double { tret[6] }
  /// End of the penumbral phase, tret[7].
  public var penumbralEnd: Double { tret[7] }
  /// moonrise / moonset during the eclipse (lunEclipseWhenLoc)
  public var moonrise: Double { tret[8] }
  /// Moonset during the eclipse (lunEclipseWhenLoc), tret[9].
  public var moonset: Double { tret[9] }
}
extension Ephemeris {
  /// Next solar eclipse anywhere on Earth (swe_sol_eclipse_when_glob);
  /// type: the types searched for, [] = any.
  public func solEclipseWhenGlob(_ tjdStart: Double, flags: CalcFlags = [], type: EclipseType = [], backward: Bool = false) throws -> GlobalEclipse {
    var tret = [Double](repeating: 0, count: 10)
    var serr = errBuf()
    let ret = swe_ctx_sol_eclipse_when_glob(ctx, tjdStart, flags.cValue, type.rawValue, &tret, backward ? 1 : 0, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return GlobalEclipse(type: EclipseType(rawValue: ret), tret: tret)
  }
  /// Next solar eclipse visible at a place (swe_sol_eclipse_when_loc).
  public func solEclipseWhenLoc(_ tjdStart: Double, flags: CalcFlags = [], geo: GeoPos, backward: Bool = false) throws -> LocalEclipse {
    var geopos = geo.cArray
    var tret = [Double](repeating: 0, count: 10)
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_sol_eclipse_when_loc(ctx, tjdStart, flags.cValue, &geopos, &tret, &attr, backward ? 1 : 0, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return LocalEclipse(type: EclipseType(rawValue: ret), tret: tret, attributes: EclipseAttributes(attr: attr))
  }
  /// Where a solar eclipse is central or maximal at a time (swe_sol_eclipse_where).
  public func solEclipseWhere(_ tjdUT: Double, flags: CalcFlags = []) throws -> EclipseWhere {
    var geopos = [Double](repeating: 0, count: 10)
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_sol_eclipse_where(ctx, tjdUT, flags.cValue, &geopos, &attr, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return EclipseWhere(type: EclipseType(rawValue: ret), longitude: geopos[0], latitude: geopos[1], attributes: EclipseAttributes(attr: attr))
  }
  /// Circumstances of a solar eclipse at a place and time (swe_sol_eclipse_how).
  public func solEclipseHow(_ tjdUT: Double, flags: CalcFlags = [], geo: GeoPos) throws -> EclipseHow<EclipseAttributes> {
    var geopos = geo.cArray
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_sol_eclipse_how(ctx, tjdUT, flags.cValue, &geopos, &attr, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return EclipseHow(type: EclipseType(rawValue: ret), attributes: EclipseAttributes(attr: attr))
  }
  /// Next lunar eclipse (swe_lun_eclipse_when); type [] = any.
  public func lunEclipseWhen(_ tjdStart: Double, flags: CalcFlags = [], type: EclipseType = [], backward: Bool = false) throws -> LunarEclipse {
    var tret = [Double](repeating: 0, count: 10)
    var serr = errBuf()
    let ret = swe_ctx_lun_eclipse_when(ctx, tjdStart, flags.cValue, type.rawValue, &tret, backward ? 1 : 0, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return LunarEclipse(type: EclipseType(rawValue: ret), tret: tret, attributes: nil)
  }
  /// Next lunar eclipse visible at a place (swe_lun_eclipse_when_loc).
  public func lunEclipseWhenLoc(_ tjdStart: Double, flags: CalcFlags = [], geo: GeoPos, backward: Bool = false) throws -> LunarEclipse {
    var geopos = geo.cArray
    var tret = [Double](repeating: 0, count: 10)
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_lun_eclipse_when_loc(ctx, tjdStart, flags.cValue, &geopos, &tret, &attr, backward ? 1 : 0, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return LunarEclipse(type: EclipseType(rawValue: ret), tret: tret, attributes: LunarEclipseAttributes(attr: attr))
  }
  /// Circumstances of a lunar eclipse at a time (swe_lun_eclipse_how).
  public func lunEclipseHow(_ tjdUT: Double, flags: CalcFlags = [], geo: GeoPos) throws -> EclipseHow<LunarEclipseAttributes> {
    var geopos = geo.cArray
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_lun_eclipse_how(ctx, tjdUT, flags.cValue, &geopos, &attr, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return EclipseHow(type: EclipseType(rawValue: ret), attributes: LunarEclipseAttributes(attr: attr))
  }
  /// Next occultation of a body or star by the Moon anywhere
  /// (swe_lun_occult_when_glob). oneTry: test only the next conjunction
  /// (SE_ECL_ONE_TRY, manual 8.6); then nil if there is no occultation.
  public func lunOccultWhenGlob(_ tjdStart: Double, of target: Target, flags: CalcFlags = [], type: EclipseType = [], backward: Bool = false, oneTry: Bool = false) throws -> GlobalEclipse? {
    var name = nameBuf(target.starName)
    var tret = [Double](repeating: 0, count: 10)
    var serr = errBuf()
    let ret = swe_ctx_lun_occult_when_glob(ctx, tjdStart, target.bodyNumber, &name, flags.cValue, type.rawValue, &tret, Self.backwardFlag(backward, oneTry), &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return ret == 0 ? nil : GlobalEclipse(type: EclipseType(rawValue: ret), tret: tret)
  }
  /// Next occultation visible at a place (swe_lun_occult_when_loc).
  public func lunOccultWhenLoc(_ tjdStart: Double, of target: Target, flags: CalcFlags = [], geo: GeoPos, backward: Bool = false, oneTry: Bool = false) throws -> LocalEclipse? {
    var name = nameBuf(target.starName)
    var geopos = geo.cArray
    var tret = [Double](repeating: 0, count: 10)
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_lun_occult_when_loc(ctx, tjdStart, target.bodyNumber, &name, flags.cValue, &geopos, &tret, &attr, Self.backwardFlag(backward, oneTry), &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return ret == 0 ? nil : LocalEclipse(type: EclipseType(rawValue: ret), tret: tret, attributes: EclipseAttributes(attr: attr))
  }
  /// Where an occultation is central or maximal at a time (swe_lun_occult_where).
  public func lunOccultWhere(_ tjdUT: Double, of target: Target, flags: CalcFlags = []) throws -> EclipseWhere {
    var name = nameBuf(target.starName)
    var geopos = [Double](repeating: 0, count: 10)
    var attr = [Double](repeating: 0, count: 20)
    var serr = errBuf()
    let ret = swe_ctx_lun_occult_where(ctx, tjdUT, target.bodyNumber, &name, flags.cValue, &geopos, &attr, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return EclipseWhere(type: EclipseType(rawValue: ret), longitude: geopos[0], latitude: geopos[1], attributes: EclipseAttributes(attr: attr))
  }
  // backward with SE_ECL_ONE_TRY added (manual 8.6)
  static func backwardFlag(_ backward: Bool, _ oneTry: Bool) -> Int32 {
    (backward ? 1 : 0) | (oneTry ? SE_ECL_ONE_TRY : 0)
  }
}
