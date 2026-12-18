// Tests of the Swift API. Reference values: /home/se3work/swetest, SE 3.02.00
// development state (binary of 16 Dec 2026), commands given at each test.
import Foundation
import Testing
@testable import Swisseph3
// 1 Jan 2000 12h UT
let tjd2000 = Swisseph.julday(year: 2000, month: 1, day: 1, hour: 12)
// Zurich, as in swetest -geopos8.54,47.38,0 / -house8.54,47.38,P
let zurich = GeoPos(longitude: 8.54, latitude: 47.38, altitude: 0)
@Test func version() {
  #expect(Swisseph.version == "3.02.00")
}
@Test func julday() {
  // J2000.0 = 1 Jan 2000 12h TT, JD 2451545.0
  #expect(tjd2000 == 2451545.0)
}
// swetest -b1.1.2000 -ut12 -p0 / -p1 -fPl -head
@Test func sunMoon() throws {
  let eph = try Ephemeris()
  let sun = try eph.calcUT(tjd2000, body: .sun)
  #expect(abs(sun.longitude - 280.3689185) < 1e-6)
  let moon = try eph.calcUT(tjd2000, body: .moon)
  #expect(abs(moon.longitude - 223.3237512) < 1e-6)
  #expect(eph.name(of: .sun) == "Sun")
}
// calc in TT at UT + Delta T gives the same position as calcUT
@Test func calcET() throws {
  let eph = try Ephemeris()
  let dt = eph.deltatEx(tjd2000).deltaT
  let a = try eph.calcUT(tjd2000, body: .mars)
  let b = try eph.calc(tjd2000 + dt, body: .mars)
  #expect(abs(a.longitude - b.longitude) < 1e-9)
}
// swetest -b1.1.2000 -ut12 -p0 -fPl -head -sid1 ; -ay1
@Test func sidereal() throws {
  let eph = try Ephemeris()
  eph.setSidMode(.lahiri)
  let sun = try eph.calcUT(tjd2000, body: .sun, flags: [.sidereal])
  #expect(abs(sun.longitude - 256.5156960) < 1e-6)
  // 23 deg 51' 11.6009"
  let aya = try eph.ayanamsaExUT(tjd2000)
  #expect(abs(aya.ayanamsa - (23 + 51.0 / 60 + 11.6009 / 3600)) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -pf -xfAldebaran -fPl -head
@Test func fixstar() throws {
  let eph = try Ephemeris()
  let star = try eph.fixstar2UT("Aldebaran", tjd2000)
  #expect(star.name == "Aldebaran,alTau")
  #expect(abs(star.position.longitude - 69.7903173) < 1e-6)
  #expect(throws: SwissephError.self) { try eph.fixstar2UT("NoSuchStarXyz", tjd2000) }
}
// swetest -b1.1.2000 -ut12 -p -house8.54,47.38,P -fPl -head
@Test func houses() throws {
  let eph = try Ephemeris()
  let h = try eph.housesEx2(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude, system: .placidus)
  #expect(h.error == nil)
  #expect(h.cuspSpeeds.count == 13 && h.ascmcSpeeds.count == 10)
  #expect(h.cusps.count == 13)
  #expect(abs(h.cusps[1] - 36.7910038) < 1e-6)
  #expect(abs(h.cusps[10] - 287.5295465) < 1e-6)
  #expect(abs(h.ascmc[2] - 288.9970724) < 1e-6)
  #expect(abs(h.ascmc[3] - 194.7829471) < 1e-6)
  // house position of the ascendant degree is 1.0
  let eps = try eph.calcUT(tjd2000, body: .eclipticNutation).longitude
  let hp = try eph.housePos(armc: h.ascmc[2], latitude: zurich.latitude, eps: eps, system: .placidus, eclipticLongitude: h.ascmc[0], eclipticLatitude: 0)
  #expect(abs(hp - 1.0) < 1e-6)
  let g = try eph.housesEx2(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude, system: .gauquelinSectors)
  #expect(g.cusps.count == 37)
}
// swetest -b1.1.2000 -solecl -n1 -head: partial, maximum 2451580.034294
// swetest -b1.1.2000 -lunecl -n1 -head: total, maximum 2451564.696883
@Test func eclipses() throws {
  let eph = try Ephemeris()
  let start = Swisseph.julday(year: 2000, month: 1, day: 1, hour: 0)
  let sol = try eph.solEclipseWhenGlob(start)
  #expect(sol.type.contains(.partial))
  #expect(abs(sol.tret[0] - 2451580.034294) < 1e-6)
  let lun = try eph.lunEclipseWhen(start)
  #expect(lun.type.contains(.total))
  #expect(abs(lun.tret[0] - 2451564.696883) < 1e-6)
}
// swetest -b1.1.2000 -rise -p0 -geopos8.54,47.38,0 -n1 -head:
// rise 07:13:13.9 UT, set 15:45:09.5 UT; swetest uses 1013.25 mbar, 15 deg C
@Test func riseSet() throws {
  let eph = try Ephemeris()
  let start = Swisseph.julday(year: 2000, month: 1, day: 1, hour: 0)
  let rise = try eph.riseTrans(start, of: .body(.sun), event: .rise, geo: zurich, atpress: 1013.25, attemp: 15)
  let set = try eph.riseTrans(start, of: .body(.sun), event: .set, geo: zurich, atpress: 1013.25, attemp: 15)
  let riseExp = start + (7 + 13.0 / 60 + 13.9 / 3600) / 24
  let setExp = start + (15 + 45.0 / 60 + 9.5 / 3600) / 24
  // swetest prints 0.1 s
  #expect(abs(rise! - riseExp) * 86400 < 0.1)
  #expect(abs(set! - setExp) * 86400 < 0.1)
  // midsummer at 80 N: the Sun does not set
  let polar = GeoPos(longitude: 0, latitude: 80)
  let june = Swisseph.julday(year: 2000, month: 6, day: 21, hour: 0)
  #expect(try eph.riseTrans(june, of: .body(.sun), event: .set, geo: polar) == nil)
}
// the Sun at the crossing time is at the target longitude
@Test func crossings() throws {
  let eph = try Ephemeris()
  let jx = try eph.solcrossUT(0, after: tjd2000)
  let lon = try eph.calcUT(jx, body: .sun).longitude
  // 0 deg may come back as 359.99999...
  #expect(min(lon, 360 - lon) < 1e-6)
  let jm = try eph.mooncrossUT(100, after: tjd2000)
  #expect(abs(try eph.calcUT(jm, body: .moon).longitude - 100) < 1e-6)
  let node = try eph.mooncrossNodeUT(after: tjd2000)
  #expect(abs(node.latitude) < 1e-6)
}
@Test func time() throws {
  let eph = try Ephemeris()
  let d = DateTime(year: 2000, month: 1, day: 1, hour: 12, minute: 0, second: 0)
  let jd = try eph.utcToJd(d)
  let back = eph.jdut1ToUtc(jd.ut)
  #expect(back.year == 2000 && back.month == 1 && back.day == 1 && back.hour == 12 && back.minute == 0)
  #expect(abs(back.second) < 1e-3)
  // TT - UT is Delta T
  #expect(abs((jd.et - jd.ut) - eph.deltatEx(jd.ut).deltaT) < 1e-8)
  // 36.7910038 = 6 Taurus 47' 27.61" -> rounded to seconds 6 47 28, sign 1
  let s = eph.splitDeg(36.7910038, options: [.zodiacal, .roundSeconds])
  #expect(s.sign == 1 && s.degrees == 6 && s.minutes == 47 && s.seconds == 28)
}
// swetest -b1.1.2000 -ut12 -p4 -orbel -head (swetest passes tjd_et):
// semiaxis 1.523679, eccentricity 0.093315, inclination 1.849887,
// synodic cycle 779.949403 d
@Test func orbits() throws {
  let eph = try Ephemeris()
  let tjdET = tjd2000 + eph.deltatEx(tjd2000).deltaT
  let el = try eph.orbitalElements(tjdET, body: .mars, flags: [])
  #expect(el.dret.count == 17)
  #expect(abs(el.semimajorAxis - 1.523679) < 1e-6)
  #expect(abs(el.eccentricity - 0.093315) < 1e-6)
  #expect(abs(el.inclination - 1.849887) < 1e-6)
  #expect(abs(el.synodicPeriod - 779.949403) < 1e-6)
  let na = try eph.nodApsUT(tjd2000, body: .mars, method: .mean)
  #expect(na.ascending.values.count == 6)
}
// separate contexts in parallel tasks: the point of the SE3 context API
@Test func contextsInParallel() async throws {
  let results = try await withThrowingTaskGroup(of: Double.self) { group in
    for _ in 0..<8 {
      group.addTask {
        let eph = try Ephemeris()
        return try eph.calcUT(tjd2000, body: .sun).longitude
      }
    }
    var r: [Double] = []
    for try await v in group { r.append(v) }
    return r
  }
  #expect(results.count == 8)
  for v in results { #expect(abs(v - 280.3689185) < 1e-6) }
}
// built-in data of SE 3.02.00, used when the ephemeris path has no such
// file (swi_fopen_builtin_text in swefile.c): with a directory without
// files the star file is the built-in one, reported with its bare name.
// swetest -b1.1.2000 -ut12 -pf -xfAldebaran / -pJ -fPl -head -edir/nonexistent-dir:
// Aldebaran 69.7903173, Cupido 243.8964584
@Test func builtinData() throws {
  let eph = try Ephemeris()
  eph.setEphePath("/nonexistent-dir")
  let star = try eph.fixstar2UT("Aldebaran", tjd2000)
  #expect(abs(star.position.longitude - 69.7903173) < 1e-6)
  #expect(eph.currentFileData(.star)?.path == "sefstars.txt")
  let cupido = try eph.calcUT(tjd2000, body: .cupido)
  #expect(abs(cupido.longitude - 243.8964584) < 1e-6)
}
