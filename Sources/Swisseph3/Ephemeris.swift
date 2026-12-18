// Ephemeris: one SE3 state context (swe_ctx, manual swephprg3 chapter 20).
// A context must not be used by two threads at the same time (swephexp.h),
// so Ephemeris is not Sendable: each task or thread creates its own.
// The methods are grouped by topic in the files Ephemeris+*.swift.
internal import _CSwisseph3
/// One context of Swiss Ephemeris 3: its own settings (ephemeris path,
/// sidereal mode, observer), open files and cached positions. Create one
/// per task or thread; it is not `Sendable` (see <doc:ThreadSafety>).
public final class Ephemeris {
  let ctx: OpaquePointer
  /// A new context with the default ephemeris path of the C library
  /// (swe_set_ephe_path(NULL); the manual, 2.2, recommends to call it
  /// first). Built in, used when the path has no such file: the planetary
  /// ephemeris 1200 - 2400 CE, the fixed stars (sefstars.txt) and the
  /// fictitious bodies (seorbel.txt) (since 3.02.00).
  public init() throws {
    guard let c = swe_ctx_new() else {
      throw SwissephError(message: "swe_ctx_new: out of memory")
    }
    ctx = c
    swe_ctx_set_ephe_path(ctx, nil)
  }
  deinit {
    swe_ctx_free(ctx)
  }
}
