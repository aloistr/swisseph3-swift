// Tests of the typed API (decision D6, Alois 16-dec-2026): body numbers,
// flags, house numbering, named fields. Sources at each test.
import Testing
@testable import Swisseph3
// manual 3.2: Io = SE_PLMOON_OFFSET + SE_JUPITER * 100 + 1 = 9501, center
// of body 9599; asteroids SE_AST_OFFSET + number (swephexp.h)
@Test func bodyNumbers() {
  #expect(Body.planetaryMoon(of: .jupiter, 1).rawValue == 9501)
  #expect(Body.planetaryMoon(of: .jupiter, 99).rawValue == 9599)
  #expect(Body.asteroid(433).rawValue == 10433)
  #expect(Body.sun.rawValue == 0 && Body.trueNode.rawValue == 11 && Body.eclipticNutation.rawValue == -1)
}
// the ephemeris bit: Swiss Ephemeris unless JPL is given
@Test func calcFlagsCValue() {
  #expect(CalcFlags.speed.cValue == SEFLG_SPEED | SEFLG_SWIEPH)
  #expect(CalcFlags([.jplEphemeris, .speed]).cValue == SEFLG_JPLEPH | SEFLG_SPEED)
}
// house cusps in C numbering (Alois 16-dec-2026): cusps[0] = 0,
// cusps[1] = house 1 = ascendant for Placidus; 13 / 37 elements
// swetest -b1.1.2000 -ut12 -p -house8.54,47.38,P -fPl -head: MC 287.5295465, Vertex 194.7829471
@Test func houseNumbering() throws {
  let eph = try Ephemeris()
  let h = try eph.housesEx2(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude)
  #expect(h.cusps.count == 13 && h.cusps[0] == 0)
  #expect(h.cuspSpeeds.count == 13 && h.cuspSpeeds[0] == 0)
  #expect(h.cusps[1] == h.ascendant)
  #expect(h.cusps[10] == h.mc)
  #expect(abs(h.mc - 287.5295465) < 1e-6)
  #expect(abs(h.vertex - 194.7829471) < 1e-6)
  #expect(h.system == .placidus && h.system.name == "Placidus")
  let g = try eph.houses(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude, system: .gauquelinSectors)
  #expect(g.cusps.count == 37 && g.cusps[0] == 0)
}
// D7: normal calls give no warning; the flags actually used are returned
@Test func noWarning() throws {
  let eph = try Ephemeris()
  let p = try eph.calcUT(tjd2000, body: .mars)
  #expect(p.warning == nil)
  #expect(p.flags.contains(.speed))
  #expect(p.values.count == 6)
}
// SE3 has no fallback from a missing JPL file: error (program output
// 16-dec-2026: "SwissEph file 'de441.eph' not found in PATH ..."). A path
// without files: on as80 the default path finds /home/ephe/de441.eph.
@Test func missingJplFileThrows() throws {
  let eph = try Ephemeris()
  eph.setEphePath("/nonexistent-dir")
  #expect(throws: SwissephError.self) { try eph.calcUT(tjd2000, body: .mars, flags: [.jplEphemeris]) }
}
// named sidereal modes, generated from SE_SIDM_* (swephexp.h)
@Test func siderealModes() {
  #expect(SiderealMode.faganBradley.rawValue == 0)
  #expect(SiderealMode.lahiri.rawValue == 1)
  #expect(SiderealMode.user.rawValue == 255)
}
