// Houses, house positions, Gauquelin sectors.
// The house functions do not throw for ERR: if Placidus, Koch or Gauquelin
// cannot be computed (beyond the polar circle) or Sunshine houses fail, the
// C library returns ERR and gives Porphyry houses (manual chapter 15); the
// result then has error set and Porphyry cusps.
internal import _CSwisseph3
/// House cusps and angles. Cusps in C numbering (Alois 16-dec-2026, as in
/// all SE3 bindings): cusps[1] = house 1 .. cusps[12] = house 12, cusps[0]
/// = 0; 37 elements (cusps[1...36]) for Gauquelin sectors. Same for
/// cuspSpeeds (empty for the functions without speeds). Angles: ascmc[0...7]
/// of the C library (manual chapter 15, SE_ASC ... SE_POLASC).
public struct Houses: Sendable, Equatable {
  /// The house system computed.
  public var system: HouseSystem
  /// Cusps: cusps[1] = house 1 .. cusps[12] = house 12, cusps[0] = 0; 37 elements for Gauquelin sectors.
  public var cusps: [Double]
  /// Speeds of the cusps, same layout; empty for the functions without speeds.
  public var cuspSpeeds: [Double]
  /// ascmc[10] and its speeds (empty without speeds)
  public var ascmc: [Double]
  /// Speeds of ascmc; empty for the functions without speeds.
  public var ascmcSpeeds: [Double]
  /// nil, or the reason of ERR; the cusps are then Porphyry houses
  public var error: String?
  /// Ascendant, ascmc[0] (SE_ASC).
  public var ascendant: Double { ascmc[Int(SE_ASC)] }
  /// Medium coeli, ascmc[1] (SE_MC).
  public var mc: Double { ascmc[Int(SE_MC)] }
  /// ARMC (sidereal time in degrees), ascmc[2] (SE_ARMC).
  public var armc: Double { ascmc[Int(SE_ARMC)] }
  /// Vertex, ascmc[3] (SE_VERTEX).
  public var vertex: Double { ascmc[Int(SE_VERTEX)] }
  /// Equatorial ascendant, ascmc[4] (SE_EQUASC).
  public var equatorialAscendant: Double { ascmc[Int(SE_EQUASC)] }
  /// co-ascendant (W. Koch)
  public var coAscendantKoch: Double { ascmc[Int(SE_COASC1)] }
  /// co-ascendant (M. Munkasey)
  public var coAscendantMunkasey: Double { ascmc[Int(SE_COASC2)] }
  /// polar ascendant (M. Munkasey)
  public var polarAscendant: Double { ascmc[Int(SE_POLASC)] }
}
extension Ephemeris {
  /// House cusps and angles (swe_houses). latitude, longitude of the place.
  public func houses(_ tjdUT: Double, latitude: Double, longitude: Double, system: HouseSystem = .placidus) throws -> Houses {
    let hsys = try system.cValue
    var cusps = [Double](repeating: 0, count: 37)
    var ascmc = [Double](repeating: 0, count: 10)
    let ret = swe_ctx_houses(ctx, tjdUT, latitude, longitude, hsys, &cusps, &ascmc)
    return Self.makeHouses(system, cusps, ascmc, nil, nil, ret < 0 ? Self.porphyryNote("swe_houses", system) : nil)
  }
  /// House cusps and angles with flags, e.g. .sidereal (swe_houses_ex).
  public func housesEx(_ tjdUT: Double, flags: CalcFlags, latitude: Double, longitude: Double, system: HouseSystem = .placidus) throws -> Houses {
    let hsys = try system.cValue
    var cusps = [Double](repeating: 0, count: 37)
    var ascmc = [Double](repeating: 0, count: 10)
    let ret = swe_ctx_houses_ex(ctx, tjdUT, flags.rawValue, latitude, longitude, hsys, &cusps, &ascmc)
    return Self.makeHouses(system, cusps, ascmc, nil, nil, ret < 0 ? Self.porphyryNote("swe_houses_ex", system) : nil)
  }
  /// House cusps and angles with speeds and error text (swe_houses_ex2).
  public func housesEx2(_ tjdUT: Double, flags: CalcFlags = [], latitude: Double, longitude: Double, system: HouseSystem = .placidus) throws -> Houses {
    let hsys = try system.cValue
    var cusps = [Double](repeating: 0, count: 37)
    var ascmc = [Double](repeating: 0, count: 10)
    var cuspSpeed = [Double](repeating: 0, count: 37)
    var ascmcSpeed = [Double](repeating: 0, count: 10)
    var serr = errBuf()
    let ret = swe_ctx_houses_ex2(ctx, tjdUT, flags.rawValue, latitude, longitude, hsys, &cusps, &ascmc, &cuspSpeed, &ascmcSpeed, &serr)
    return Self.makeHouses(system, cusps, ascmc, cuspSpeed, ascmcSpeed, ret < 0 ? Self.errorText(serr, "swe_houses_ex2", system) : nil)
  }
  /// Houses from ARMC and obliquity eps (swe_houses_armc).
  public func housesArmc(armc: Double, latitude: Double, eps: Double, system: HouseSystem = .placidus) throws -> Houses {
    let hsys = try system.cValue
    var cusps = [Double](repeating: 0, count: 37)
    var ascmc = [Double](repeating: 0, count: 10)
    let ret = swe_ctx_houses_armc(ctx, armc, latitude, eps, hsys, &cusps, &ascmc)
    return Self.makeHouses(system, cusps, ascmc, nil, nil, ret < 0 ? Self.porphyryNote("swe_houses_armc", system) : nil)
  }
  /// Houses from ARMC and obliquity eps, with speeds (swe_houses_armc_ex2).
  public func housesArmcEx2(armc: Double, latitude: Double, eps: Double, system: HouseSystem = .placidus) throws -> Houses {
    let hsys = try system.cValue
    var cusps = [Double](repeating: 0, count: 37)
    var ascmc = [Double](repeating: 0, count: 10)
    var cuspSpeed = [Double](repeating: 0, count: 37)
    var ascmcSpeed = [Double](repeating: 0, count: 10)
    var serr = errBuf()
    let ret = swe_ctx_houses_armc_ex2(ctx, armc, latitude, eps, hsys, &cusps, &ascmc, &cuspSpeed, &ascmcSpeed, &serr)
    return Self.makeHouses(system, cusps, ascmc, cuspSpeed, ascmcSpeed, ret < 0 ? Self.errorText(serr, "swe_houses_armc_ex2", system) : nil)
  }
  /// House position (1.0 ..< 13.0; Gauquelin: 1.0 ..< 37.0) of a point at
  /// ecliptic longitude/latitude (swe_house_pos). The C function signals an
  /// error only through serr.
  public func housePos(armc: Double, latitude: Double, eps: Double, system: HouseSystem = .placidus, eclipticLongitude: Double, eclipticLatitude: Double) throws -> Double {
    let hsys = try system.cValue
    var xpin = [eclipticLongitude, eclipticLatitude]
    var serr = errBuf()
    let pos = swe_ctx_house_pos(ctx, armc, latitude, eps, hsys, &xpin, &serr)
    if let msg = warning(serr) {
      throw SwissephError(message: msg)
    }
    return pos
  }
  /// Gauquelin sector position 1.0 ..< 37.0 of a body or fixed star
  /// (swe_gauquelin_sector, manual 16.1).
  public func gauquelinSector(_ tjdUT: Double, of target: Target, flags: CalcFlags = [], method: GauquelinMethod, geo: GeoPos, atpress: Double = 0, attemp: Double = 0) throws -> Double {
    var name = nameBuf(target.starName)
    var geopos = geo.cArray
    var dgsect = 0.0
    var serr = errBuf()
    let ret = swe_ctx_gauquelin_sector(ctx, tjdUT, target.bodyNumber, &name, flags.cValue, method.rawValue, &geopos, atpress, attemp, &dgsect, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return dgsect
  }
  // the functions without serr give no reason for ERR
  static func porphyryNote(_ fn: String, _ system: HouseSystem) -> String {
    "\(fn): ERR for house system \(system.rawValue), Porphyry houses returned"
  }
  static func errorText(_ serr: [CChar], _ fn: String, _ system: HouseSystem) -> String {
    warning(serr) ?? porphyryNote(fn, system)
  }
  static func makeHouses(_ system: HouseSystem, _ cusps: [Double], _ ascmc: [Double], _ cuspSpeed: [Double]?, _ ascmcSpeed: [Double]?, _ error: String?) -> Houses {
    // cusps[0] = 0 (C numbering, cusps[1] = house 1)
    let n = system.cuspCount + 1
    var c = Array(cusps[0..<n])
    c[0] = 0
    var cs = cuspSpeed.map { Array($0[0..<n]) } ?? []
    if !cs.isEmpty { cs[0] = 0 }
    return Houses(system: system, cusps: c, cuspSpeeds: cs, ascmc: ascmc, ascmcSpeeds: ascmcSpeed ?? [], error: error)
  }
}
/// A body or a fixed star, for the functions that take either (ipl or
/// starname: rise/set, occultations, Gauquelin sectors).
public enum Target: Sendable, Equatable {
  /// A body (planet, asteroid, ...).
  case body(Body)
  /// A fixed star by name, e.g. "Aldebaran" or ",alTau".
  case star(String)
  var bodyNumber: Int32 {
    if case .body(let b) = self { return b.rawValue }
    return 0
  }
  var starName: String? {
    if case .star(let s) = self { return s }
    return nil
  }
}
/// Method of gauquelinSector (imeth, manual 16.1).
public enum GauquelinMethod: Int32, Sendable {
  /// 0: from ecliptic longitude and latitude
  case withLatitude = 0
  /// 1: from ecliptic longitude without latitude
  case withoutLatitude = 1
  /// 2: from rising and setting of the disc center
  case riseSetDiscCenter = 2
  /// 3: as 2, with atmospheric refraction
  case riseSetDiscCenterRefraction = 3
  /// 4: from rising and setting of the disc edge
  case riseSetDiscEdge = 4
  /// 5: as 4, with atmospheric refraction
  case riseSetDiscEdgeRefraction = 5
}
