// Positions of planets and fixed stars, planet names, ayanamsa.
// Errors (C return value < 0) throw SwissephError with the text of serr;
// on success a text in serr is returned as warning (decision D7).
internal import _CSwisseph3
/// Position of a fixed star with the star name as found in the star file
/// (traditional name, nomenclature name, e.g. "Aldebaran,alTau").
public struct StarPosition: Sendable, Equatable {
  /// Star name as found in the star file, e.g. "Aldebaran,alTau".
  public var name: String
  /// Position of the star.
  public var position: Position
}
extension Ephemeris {
  /// Position at a Julian day in TT (swe_calc).
  public func calc(_ tjdET: Double, body: Body, flags: CalcFlags = .speed) throws -> Position {
    try position { xx, serr in swe_ctx_calc(ctx, tjdET, body.rawValue, flags.cValue, xx, serr) }
  }
  /// Position at a Julian day in UT (swe_calc_ut).
  public func calcUT(_ tjdUT: Double, body: Body, flags: CalcFlags = .speed) throws -> Position {
    try position { xx, serr in swe_ctx_calc_ut(ctx, tjdUT, body.rawValue, flags.cValue, xx, serr) }
  }
  /// Position of a body seen from another body, TT (swe_calc_pctr).
  public func calcPctr(_ tjdET: Double, body: Body, center: Body, flags: CalcFlags = .speed) throws -> Position {
    try position { xx, serr in swe_ctx_calc_pctr(ctx, tjdET, body.rawValue, center.rawValue, flags.cValue, xx, serr) }
  }
  /// Name of a body (swe_get_planet_name).
  public func name(of body: Body) -> String {
    var buf = [CChar](repeating: 0, count: Int(AS_MAXCH))
    swe_ctx_get_planet_name(ctx, body.rawValue, &buf)
    return cString(buf)
  }
  /// Fixed star, TT (swe_fixstar2: keeps the whole star file in memory;
  /// manual chapter 6). star: name or nomenclature name, e.g. "Aldebaran",
  /// ",alTau".
  public func fixstar2(_ star: String, _ tjdET: Double, flags: CalcFlags = .speed) throws -> StarPosition {
    try starPosition(star) { name, xx, serr in swe_ctx_fixstar2(ctx, name, tjdET, flags.cValue, xx, serr) }
  }
  /// Fixed star, UT (swe_fixstar2_ut).
  public func fixstar2UT(_ star: String, _ tjdUT: Double, flags: CalcFlags = .speed) throws -> StarPosition {
    try starPosition(star) { name, xx, serr in swe_ctx_fixstar2_ut(ctx, name, tjdUT, flags.cValue, xx, serr) }
  }
  /// Fixed star, TT (swe_fixstar: keeps only the star of the last call).
  public func fixstar(_ star: String, _ tjdET: Double, flags: CalcFlags = .speed) throws -> StarPosition {
    try starPosition(star) { name, xx, serr in swe_ctx_fixstar(ctx, name, tjdET, flags.cValue, xx, serr) }
  }
  /// Fixed star, UT (swe_fixstar_ut).
  public func fixstarUT(_ star: String, _ tjdUT: Double, flags: CalcFlags = .speed) throws -> StarPosition {
    try starPosition(star) { name, xx, serr in swe_ctx_fixstar_ut(ctx, name, tjdUT, flags.cValue, xx, serr) }
  }
  /// Visual magnitude of a fixed star (swe_fixstar2_mag).
  public func fixstar2Mag(_ star: String) throws -> (name: String, magnitude: Double) {
    try starMagnitude(star) { name, mag, serr in swe_ctx_fixstar2_mag(ctx, name, mag, serr) }
  }
  /// Visual magnitude of a fixed star (swe_fixstar_mag).
  public func fixstarMag(_ star: String) throws -> (name: String, magnitude: Double) {
    try starMagnitude(star) { name, mag, serr in swe_ctx_fixstar_mag(ctx, name, mag, serr) }
  }
  /// Ayanamsa of the sidereal mode set with setSidMode, TT
  /// (swe_get_ayanamsa_ex); with .noNutation without nutation (manual 12.2).
  public func ayanamsaEx(_ tjdET: Double, flags: CalcFlags = []) throws -> (ayanamsa: Double, flags: CalcFlags, warning: String?) {
    var daya = 0.0
    var serr = errBuf()
    let ret = swe_ctx_get_ayanamsa_ex(ctx, tjdET, flags.cValue, &daya, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return (daya, CalcFlags(rawValue: ret), warning(serr))
  }
  /// Ayanamsa, UT (swe_get_ayanamsa_ex_ut).
  public func ayanamsaExUT(_ tjdUT: Double, flags: CalcFlags = []) throws -> (ayanamsa: Double, flags: CalcFlags, warning: String?) {
    var daya = 0.0
    var serr = errBuf()
    let ret = swe_ctx_get_ayanamsa_ex_ut(ctx, tjdUT, flags.cValue, &daya, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return (daya, CalcFlags(rawValue: ret), warning(serr))
  }
  /// Ayanamsa without nutation (swe_get_ayanamsa), TT; old function,
  /// better ayanamsaEx (manual 12.2).
  public func ayanamsa(_ tjdET: Double) -> Double {
    swe_ctx_get_ayanamsa(ctx, tjdET)
  }
  /// Ayanamsa without nutation (swe_get_ayanamsa_ut), UT (manual 12.2).
  public func ayanamsaUT(_ tjdUT: Double) -> Double {
    swe_ctx_get_ayanamsa_ut(ctx, tjdUT)
  }
  // calls a C position function with xx[6] and serr
  func position(_ fn: (UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> Position {
    var xx = [Double](repeating: 0, count: 6)
    var serr = errBuf()
    let ret = xx.withUnsafeMutableBufferPointer { x in
      serr.withUnsafeMutableBufferPointer { e in fn(x.baseAddress!, e.baseAddress!) }
    }
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return Position(values: xx, flags: CalcFlags(rawValue: ret), warning: warning(serr))
  }
  func starPosition(_ star: String, _ fn: (UnsafeMutablePointer<CChar>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> StarPosition {
    var name = nameBuf(star)
    var found = ""
    let pos = try position { xx, serr in
      name.withUnsafeMutableBufferPointer { n in fn(n.baseAddress!, xx, serr) }
    }
    found = cString(name)
    return StarPosition(name: found, position: pos)
  }
  func starMagnitude(_ star: String, _ fn: (UnsafeMutablePointer<CChar>, UnsafeMutablePointer<Double>, UnsafeMutablePointer<CChar>) -> Int32) throws -> (name: String, magnitude: Double) {
    var name = nameBuf(star)
    var mag = [0.0]
    var serr = errBuf()
    let ret = name.withUnsafeMutableBufferPointer { n in
      mag.withUnsafeMutableBufferPointer { m in
        serr.withUnsafeMutableBufferPointer { e in fn(n.baseAddress!, m.baseAddress!, e.baseAddress!) }
      }
    }
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return (cString(name), mag[0])
  }
}
