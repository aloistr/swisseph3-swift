// Conversion between Foundation Date (a moment in time, seconds since
// 1 Jan 2001 0h UTC, without leap seconds) and Julian days.
// The UTC date of a Date is computed from its seconds since 1970 (1 Jan
// 1970 0h UTC = JD 2440587.5), in the proleptic Gregorian calendar; then
// swe_utc_to_jd gives TT and UT1 (manual 9.2). Foundation's Calendar is
// not used.
import Foundation
internal import _CSwisseph3
extension Ephemeris {
  /// Julian days in TT (et) and UT1 (ut) of a Date (swe_utc_to_jd, manual
  /// 9.2). Use ut for the functions ending in UT and for houses, et for
  /// the others. Before 1972 the time is taken as UT1 (manual 9.2).
  public func julianDays(from date: Date) throws -> (et: Double, ut: Double) {
    try utcToJd(Self.utcDateTime(date))
  }
  /// Date of a Julian day in UT1, e.g. a rising or eclipse time
  /// (swe_jdut1_to_utc, manual 9.2: not with revjul).
  public func date(fromJulianDayUT tjdUT: Double) -> Date {
    Self.date(utc: jdut1ToUtc(tjdUT))
  }
  /// Date of a Julian day in TT (swe_jdet_to_utc).
  public func date(fromJulianDayET tjdET: Double) -> Date {
    Self.date(utc: jdetToUtc(tjdET))
  }
  // JD of 1 Jan 1970 0h UTC (swe_julday)
  static let jd1970 = 2440587.5
  // UTC calendar date of a Date
  static func utcDateTime(_ date: Date) -> DateTime {
    let jd = jd1970 + date.timeIntervalSince1970 / 86400
    let r = Swisseph.revjul(jd)
    // hour with fraction -> hour, minute, seconds
    let secs = r.hour * 3600
    let h = Int(secs / 3600)
    let m = Int((secs - Double(h) * 3600) / 60)
    let s = secs - Double(h) * 3600 - Double(m) * 60
    return DateTime(year: r.year, month: r.month, day: r.day, hour: h, minute: m, second: s)
  }
  // Date of a UTC calendar date; a leap second (second >= 60, manual 9.2)
  // becomes the first second of the next minute
  static func date(utc d: DateTime) -> Date {
    let hour = Double(d.hour) + Double(d.minute) / 60 + d.second / 3600
    let jd = Swisseph.julday(year: d.year, month: d.month, day: d.day, hour: hour)
    return Date(timeIntervalSince1970: (jd - jd1970) * 86400)
  }
}
