// Tests of the Foundation Date conversions (Ephemeris+Date.swift).
// Independent check of the date: Foundation's own text of a Date.
import Foundation
import Testing
@testable import Swisseph3
// 946728000 s after 1 Jan 1970 = 1 Jan 2000 12:00 UTC (Foundation prints it)
let date2000 = Date(timeIntervalSince1970: 946728000)
@Test func dateToJulianDays() throws {
  #expect(date2000.description == "2000-01-01 12:00:00 +0000")
  let eph = try Ephemeris()
  let viaDate = try eph.julianDays(from: date2000)
  let viaUtc = try eph.utcToJd(DateTime(year: 2000, month: 1, day: 1, hour: 12))
  #expect(abs(viaDate.et - viaUtc.et) * 86400 < 1e-4)
  #expect(abs(viaDate.ut - viaUtc.ut) * 86400 < 1e-4)
  // the Sun: same as swetest -b1.1.2000 -ut12 -p0 within the difference
  // UT1 - UTC (DUT1 < 0.9 s in 2000, manual 9.2): Sun moves 0.04"/s
  let sun = try eph.calcUT(viaDate.ut, body: .sun)
  #expect(abs(sun.longitude - 280.3689185) < 1e-5)
}
// Julian day -> Date -> Julian day gives the same moment
@Test func julianDayToDate() throws {
  let eph = try Ephemeris()
  let jd = try eph.julianDays(from: date2000)
  let d = eph.date(fromJulianDayUT: jd.ut)
  #expect(abs(d.timeIntervalSince(date2000)) < 1e-3)
  let e = eph.date(fromJulianDayET: jd.et)
  #expect(abs(e.timeIntervalSince(date2000)) < 1e-3)
  // an event time: sunrise in Zurich on 2 Jan 2000 (swetest -rise: 07:13:13.9 UT)
  let rise = try #require(try eph.riseTrans(Swisseph.julday(year: 2000, month: 1, day: 1, hour: 0), of: .body(.sun), event: .rise, geo: zurich, atpress: 1013.25, attemp: 15))
  #expect(eph.date(fromJulianDayUT: rise).description.hasPrefix("2000-01-01 07:13:1"))
}
// before 1972 the time is taken as UT1 (manual 9.2): ut = julday of the date
@Test func dateBefore1972() throws {
  let eph = try Ephemeris()
  let jd = Swisseph.julday(year: 1900, month: 3, day: 15, hour: 6)
  let date = Date(timeIntervalSince1970: (jd - 2440587.5) * 86400)
  #expect(date.description == "1900-03-15 06:00:00 +0000")
  let r = try eph.julianDays(from: date)
  #expect(abs(r.ut - jd) * 86400 < 1e-4)
}
