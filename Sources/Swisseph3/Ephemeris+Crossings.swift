// Crossings of Sun, Moon and planets over a position (manual chapter 4).
// solcross/mooncross signal an error by a result earlier than the start time.
internal import _CSwisseph3
extension Ephemeris {
  /// Next crossing of the Sun over longitude x2cross, TT (swe_solcross).
  public func solcross(_ x2cross: Double, after tjdET: Double, flags: CalcFlags = []) throws -> Double {
    var serr = errBuf()
    let jx = swe_ctx_solcross(ctx, x2cross, tjdET, flags.cValue, &serr)
    if jx < tjdET {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
  /// Next crossing of the Sun, UT (swe_solcross_ut).
  public func solcrossUT(_ x2cross: Double, after tjdUT: Double, flags: CalcFlags = []) throws -> Double {
    var serr = errBuf()
    let jx = swe_ctx_solcross_ut(ctx, x2cross, tjdUT, flags.cValue, &serr)
    if jx < tjdUT {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
  /// Next crossing of the Moon over longitude x2cross, TT (swe_mooncross).
  public func mooncross(_ x2cross: Double, after tjdET: Double, flags: CalcFlags = []) throws -> Double {
    var serr = errBuf()
    let jx = swe_ctx_mooncross(ctx, x2cross, tjdET, flags.cValue, &serr)
    if jx < tjdET {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
  /// Next crossing of the Moon, UT (swe_mooncross_ut).
  public func mooncrossUT(_ x2cross: Double, after tjdUT: Double, flags: CalcFlags = []) throws -> Double {
    var serr = errBuf()
    let jx = swe_ctx_mooncross_ut(ctx, x2cross, tjdUT, flags.cValue, &serr)
    if jx < tjdUT {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
  /// Next crossing of the Moon over its node, TT (swe_mooncross_node);
  /// with the Moon's longitude and latitude at that time.
  public func mooncrossNode(after tjdET: Double, flags: CalcFlags = []) throws -> (jd: Double, longitude: Double, latitude: Double) {
    var xlon = 0.0
    var xlat = 0.0
    var serr = errBuf()
    let jx = swe_ctx_mooncross_node(ctx, tjdET, flags.cValue, &xlon, &xlat, &serr)
    if jx < tjdET {
      throw SwissephError(message: cString(serr))
    }
    return (jx, xlon, xlat)
  }
  /// Next crossing of the Moon over its node, UT (swe_mooncross_node_ut).
  public func mooncrossNodeUT(after tjdUT: Double, flags: CalcFlags = []) throws -> (jd: Double, longitude: Double, latitude: Double) {
    var xlon = 0.0
    var xlat = 0.0
    var serr = errBuf()
    let jx = swe_ctx_mooncross_node_ut(ctx, tjdUT, flags.cValue, &xlon, &xlat, &serr)
    if jx < tjdUT {
      throw SwissephError(message: cString(serr))
    }
    return (jx, xlon, xlat)
  }
  /// Heliocentric crossing of a planet over longitude x2cross, TT
  /// (swe_helio_cross); backward = true searches back in time.
  public func helioCross(body: Body, _ x2cross: Double, from tjdET: Double, flags: CalcFlags = [], backward: Bool = false) throws -> Double {
    var jx = 0.0
    var serr = errBuf()
    let ret = swe_ctx_helio_cross(ctx, body.rawValue, x2cross, tjdET, flags.cValue, backward ? -1 : 1, &jx, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
  /// Heliocentric crossing, UT (swe_helio_cross_ut).
  public func helioCrossUT(body: Body, _ x2cross: Double, from tjdUT: Double, flags: CalcFlags = [], backward: Bool = false) throws -> Double {
    var jx = 0.0
    var serr = errBuf()
    let ret = swe_ctx_helio_cross_ut(ctx, body.rawValue, x2cross, tjdUT, flags.cValue, backward ? -1 : 1, &jx, &serr)
    if ret < 0 {
      throw SwissephError(message: cString(serr))
    }
    return jx
  }
}
