// Settings of a context: files, observer, sidereal mode, Delta T.
internal import _CSwisseph3
extension Ephemeris {
  /// Directory, or list of directories separated by ":" (";" on Windows),
  /// with ephemeris files (swe_set_ephe_path, manual 2.2); nil: the default
  /// of the C library (SE_EPHE_PATH). The built-in data (planets 1200 -
  /// 2400 CE, sefstars.txt, seorbel.txt) is used when the path has no such
  /// file. A path longer than 242 characters is replaced by the default
  /// (swi_choose_ephe_path in sweph.c). The environment variable
  /// SE_EPHE_PATH, if set, overrides the path (manual 2.2).
  public func setEphePath(_ path: String?) {
    swe_ctx_set_ephe_path(ctx, path)
  }
  /// JPL ephemeris file to use with SEFLG_JPLEPH (swe_set_jpl_file).
  public func setJplFile(_ fname: String) {
    swe_ctx_set_jpl_file(ctx, fname)
  }
  /// Closes the files of the context and frees its memory (swe_close);
  /// the context remains usable.
  public func close() {
    swe_ctx_close(ctx)
  }
  /// Observer for topocentric positions (SEFLG_TOPOCTR) (swe_set_topo).
  public func setTopo(_ geo: GeoPos) {
    swe_ctx_set_topo(ctx, geo.longitude, geo.latitude, geo.altitude)
  }
  /// Sidereal mode for .sidereal (swe_set_sid_mode, manual chapter 12);
  /// options: SE_SIDBIT_* bits; t0 and ayanT0 only for .user.
  public func setSidMode(_ mode: SiderealMode, options: SiderealOptions = [], t0: Double = 0, ayanT0: Double = 0) {
    swe_ctx_set_sid_mode(ctx, mode.rawValue | options.rawValue, t0, ayanT0)
  }
  /// Temperature lapse rate for the refraction in azalt (swe_set_lapse_rate).
  public func setLapseRate(_ lapseRate: Double) {
    swe_ctx_set_lapse_rate(ctx, lapseRate)
  }
  /// Tidal acceleration used by Delta T (swe_get_tid_acc, swe_set_tid_acc).
  public var tidalAcceleration: Double {
    get { swe_ctx_get_tid_acc(ctx) }
    set { swe_ctx_set_tid_acc(ctx, newValue) }
  }
  /// Interpolation of nutation on or off (swe_set_interpolate_nut);
  /// resets the cached nutation and positions of the context (sweph.c).
  public func setInterpolateNut(_ on: Bool) {
    swe_ctx_set_interpolate_nut(ctx, on ? 1 : 0)
  }
  /// Astronomical models (swe_set_astro_models; swephlib.c, not described
  /// in the manual): a list of model numbers "D,P,P,N,B,J,J,S" in the order
  /// SE_MODEL_DELTAT ... SE_MODEL_SIDT, values SEMOD_*, 0 = default; or ""
  /// for the models of the library version.
  public func setAstroModels(_ samod: String, flags: CalcFlags = []) {
    var s = nameBuf(samod)
    swe_ctx_set_astro_models(ctx, &s, flags.cValue)
  }
  /// Description of the astronomical models in use (swe_get_astro_models;
  /// "function for inhouse testing only", swephlib.c). With samod it first
  /// calls setAstroModels(samod); a '+' in samod adds the list of all
  /// models. Text buffer 8192 bytes (swetest uses 2000; the full list was
  /// about 1990 bytes in 3.02.00).
  public func getAstroModels(_ samod: String? = nil, flags: CalcFlags = []) -> String {
    var sdet = [CChar](repeating: 0, count: 8192)
    if let samod {
      var s = nameBuf(samod)
      swe_ctx_get_astro_models(ctx, &s, &sdet, flags.cValue)
    } else {
      swe_ctx_get_astro_models(ctx, nil, &sdet, flags.cValue)
    }
    return cString(sdet)
  }
  /// Fixed Delta T in days instead of the built-in model (swe_set_delta_t_userdef);
  /// SE_DELTAT_AUTOMATIC switches back.
  public func setDeltaTUserdef(_ dt: Double) {
    swe_ctx_set_delta_t_userdef(ctx, dt)
  }
  /// JPL ephemeris number of the ephemeris used (swe_get_denum).
  public var denum: Int32 {
    swe_ctx_get_denum(ctx)
  }
  /// Data of the file used in the last calculation (swe_get_current_file_data,
  /// manual 2.7); nil if no data. The built-in ephemeris is returned as
  /// bare file name, e.g. "sepl_18.se3".
  public func currentFileData(_ file: EphemerisFile) -> (path: String, start: Double, end: Double, denum: Int32)? {
    let ifno = file.rawValue
    var tfstart = 0.0
    var tfend = 0.0
    var denum: Int32 = 0
    guard let p = swe_ctx_get_current_file_data(ctx, ifno, &tfstart, &tfend, &denum) else {
      return nil
    }
    return (String(cString: p), tfstart, tfend, denum)
  }
}
/// File kind of currentFileData (ifno, manual 2.7).
public enum EphemerisFile: Int32, Sendable {
  /// planet file sepl_xxx, or the JPL file
  case planet = 0
  /// asteroid or planetary moon file
  case asteroid = 3
  /// star file
  case star = 4
}
/// Options of the sidereal mode (SE_SIDBIT_*, manual chapter 12).
public struct SiderealOptions: OptionSet, Hashable, Sendable {
  /// The value of the C library.
  public let rawValue: Int32
  /// A value of the C library, e.g. for a constant without a name here.
  public init(rawValue: Int32) { self.rawValue = rawValue }
  /// C: `SE_SIDBIT_ECL_T0` (swephexp.h).
  public static let eclipticT0 = SiderealOptions(rawValue: SE_SIDBIT_ECL_T0)
  /// C: `SE_SIDBIT_SSY_PLANE` (swephexp.h).
  public static let solarSystemPlane = SiderealOptions(rawValue: SE_SIDBIT_SSY_PLANE)
  /// C: `SE_SIDBIT_USER_UT` (swephexp.h).
  public static let userUT = SiderealOptions(rawValue: SE_SIDBIT_USER_UT)
  /// C: `SE_SIDBIT_ECL_DATE` (swephexp.h).
  public static let eclipticOfDate = SiderealOptions(rawValue: SE_SIDBIT_ECL_DATE)
  /// C: `SE_SIDBIT_NO_PREC_OFFSET` (swephexp.h).
  public static let noPrecessionOffset = SiderealOptions(rawValue: SE_SIDBIT_NO_PREC_OFFSET)
  /// C: `SE_SIDBIT_PREC_ORIG` (swephexp.h).
  public static let originalPrecession = SiderealOptions(rawValue: SE_SIDBIT_PREC_ORIG)
}
