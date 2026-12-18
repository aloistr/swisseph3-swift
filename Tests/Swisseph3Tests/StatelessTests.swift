// Tests of Swisseph: the 28 functions without state of manual 20.2, and the
// generated constants. Expected values from the C code (file named) or as
// stated at each test.
import Foundation
import Testing
@testable import Swisseph3
// generated constants: values as in swephexp.h, also the expressions
// that the generator writes as Swift code
@Test func constants() {
  #expect(SE_SUN == 0 && SE_MOON == 1 && SEFLG_SWIEPH == 2 && SEFLG_SPEED == 256)
  #expect(SE_ECL_ALLTYPES_LUNAR == SE_ECL_TOTAL | SE_ECL_PARTIAL | SE_ECL_PENUMBRAL)
  #expect(SE_BIT_HINDU_RISING == SE_BIT_DISC_CENTER | SE_BIT_NO_REFRACTION | SE_BIT_GEOCTR_NO_ECL_LAT)
  #expect(SE_AUNIT_TO_PARSEC == 1.0 / 206264.8062471)
  #expect(SE_STARFILE == "sefstars.txt")
}
@Test func dates() throws {
  let r = Swisseph.revjul(2451545.0)
  #expect(r.year == 2000 && r.month == 1 && r.day == 1 && r.hour == 12)
  #expect(try Swisseph.dateConversion(year: 2000, month: 1, day: 1, hour: 12) == 2451545.0)
  // 30 Feb does not exist (manual 6120: return value OK or ERR)
  #expect(throws: SwissephError.self) { try Swisseph.dateConversion(year: 2000, month: 2, day: 30, hour: 0) }
  // `date -d 2000-01-01 +%A`: Saturday; Monday = 0 (manual 18.7.8)
  #expect(Swisseph.dayOfWeek(2451545.0) == 5)
  // local time 12:00 with time zone +1 h -> 11:00 UTC (manual 9.2)
  let d = DateTime(year: 2000, month: 1, day: 1, hour: 12, minute: 0, second: 0)
  let u = Swisseph.utcTimeZone(d, timezone: 1)
  #expect(u.year == 2000 && u.month == 1 && u.day == 1 && u.hour == 11 && u.minute == 0)
  #expect(abs(u.second) < 1e-6)
  let back = Swisseph.utcTimeZone(u, timezone: -1)
  #expect(back.hour == 12 && back.minute == 0)
}
@Test func angles() {
  #expect(Swisseph.degnorm(-10) == 350)
  #expect(Swisseph.difdeg2n(10, 350) == 20)
  #expect(Swisseph.difdegn(350, 10) == 340)
  // swephlib.c swe_deg_midp: x0 + difdeg2n(x1, x0) / 2
  #expect(abs(Swisseph.degMidp(10, 350) - 0) < 1e-12 || abs(Swisseph.degMidp(10, 350) - 360) < 1e-12)
  #expect(abs(Swisseph.radnorm(-Double.pi / 2) - 3 * Double.pi / 2) < 1e-12)
  #expect(abs(Swisseph.radMidp(0.2, 0.0) - 0.1) < 1e-12)
  #expect(abs(Swisseph.difrad2n(0.1, 2 * Double.pi - 0.1) - 0.2) < 1e-12)
}
@Test func centiseconds() {
  // 1 degree = 360000 centiseconds
  #expect(Swisseph.csnorm(-100) == 360 * 360000 - 100)
  #expect(Swisseph.difcsn(100, 200) == 360 * 360000 - 100)
  #expect(Swisseph.difcs2n(100, 200) == -100)
  // swephlib.c swe_csroundsec: (x + 50) / 100 * 100
  #expect(Swisseph.csroundsec(150) == 200)
  // swephlib.c swe_d2l: x + 0.5 truncated, symmetric for x < 0
  #expect(Swisseph.d2l(2.5) == 3 && Swisseph.d2l(-2.5) == -3)
  let t: Int32 = (12 * 3600 + 34 * 60 + 56) * 100
  #expect(Swisseph.cs2timestr(t) == "12:34:56")
  // swephlib.c swe_cs2timestr: seconds left out if 0 and suppressZero
  #expect(Swisseph.cs2timestr(12 * 360000, suppressZero: true) == "12:00")
  // swephlib.c swe_cs2lonlatstr: mask dddXmm'ss, leading blanks removed
  let a: Int32 = (8 * 3600 + 32 * 60 + 24) * 100
  #expect(Swisseph.cs2lonlatstr(a, plus: "E", minus: "W") == "8E32'24")
  #expect(Swisseph.cs2lonlatstr(-a, plus: "E", minus: "W") == "8W32'24")
  // swephlib.c swe_cs2degstr: "%2d" degree sign "%02d'%02d" within the sign
  #expect(Swisseph.cs2degstr((36 * 3600 + 47 * 60 + 28) * 100) == " 6\u{00B0}47'28")
}
@Test func names() {
  // swehouse.c swe_house_name; swesid.c ayanamsa_name[]
  #expect(Swisseph.houseName(.placidus) == "Placidus")
  #expect(HouseSystem.koch.name == "Koch")
  #expect(Swisseph.ayanamsaName(.lahiri) == "Lahiri")
  #expect(SiderealMode.lahiri.name == "Lahiri")
  #expect(Swisseph.ayanamsaName(SiderealMode(rawValue: -1)) == nil)
  #expect(Swisseph.libraryPath.hasPrefix("/"))
}
// cotrans of the ecliptic position with -eps (true obliquity) gives the
// equatorial position of calc (manual 18.6.1: ecliptic -> equator: eps negative)
@Test func coordinates() throws {
  let eph = try Ephemeris()
  let eps = try eph.calcUT(tjd2000, body: .eclipticNutation).longitude
  let ecl = try eph.calcUT(tjd2000, body: .mars, flags: [.speed]).spherical
  let equ = try eph.calcUT(tjd2000, body: .mars, flags: [.speed, .equatorial])
  let c = Swisseph.cotrans(ecl, eps: -eps)
  #expect(abs(c.longitude - equ.longitude) < 1e-7 && abs(c.latitude - equ.latitude) < 1e-7)
  let cs = Swisseph.cotransSp(ecl, eps: -eps)
  #expect(abs(cs.longitude - equ.longitude) < 1e-7 && abs(cs.latitude - equ.latitude) < 1e-7)
  // speed: cotrans_sp takes eps as constant, calc includes the change of
  // the obliquity (about 1e-6 deg/day here)
  #expect(abs(cs.longitudeSpeed - equ.longitudeSpeed) < 1e-5)
}
// refraction: at the true horizon the apparent altitude is higher; the
// two functions use different formulas (they differ by 0.004 deg here).
// details of refrac_extended: true alt., apparent alt., refraction, dip
@Test func refraction() {
  let a = Swisseph.refrac(0, atpress: 1013.25, attemp: 15, direction: .trueToApparent)
  #expect(a > 0)
  let e = Swisseph.refracExtended(0, geoalt: 0, atpress: 1013.25, attemp: 15, lapseRate: 0.0065, direction: .trueToApparent)
  #expect(e.altitude > 0)
  #expect(e.apparentAltitude == e.altitude)
  #expect(abs(e.trueAltitude + e.refraction - e.apparentAltitude) < 1e-12)
}
