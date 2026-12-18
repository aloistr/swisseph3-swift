// Tests of the context functions that have a fuller variant, and of the
// rarely used ones (astro models, nutation interpolation, heliacal angles).
// Reference values: /home/se3work/swetest (16 Dec 2026), command at each
// test, or checks against the fuller variant / the C source (named).
import Testing
@testable import Swisseph3
// swetest -b1.1.2000 -ut12 -p -house8.54,47.38,P -fPl -head: house 1 36.7910038
// with -sid1: house 1 12.9377813, house 10 263.6763240
@Test func houseVariants() throws {
  let eph = try Ephemeris()
  let h = try eph.houses(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude)
  #expect(h.error == nil)
  #expect(abs(h.cusps[1] - 36.7910038) < 1e-6)
  #expect(h.cuspSpeeds.isEmpty)
  eph.setSidMode(.lahiri)
  let s = try eph.housesEx(tjd2000, flags: [.sidereal], latitude: zurich.latitude, longitude: zurich.longitude)
  #expect(abs(s.cusps[1] - 12.9377813) < 1e-6)
  #expect(abs(s.cusps[10] - 263.6763240) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -p -house0,80,P -fPl -head:
// "error: House method Placidus failed, Porphyry calculated instead",
// house 1 352.3624602, house 2 28.1120028 (same with -house0,80,O)
// manual chapter 15: swe_houses switches to Porphyry and returns ERR
@Test func polarHouses() throws {
  let eph = try Ephemeris()
  for h in [try eph.houses(tjd2000, latitude: 80, longitude: 0),
            try eph.housesEx(tjd2000, flags: [], latitude: 80, longitude: 0),
            try eph.housesEx2(tjd2000, latitude: 80, longitude: 0)] {
    #expect(h.error != nil)
    #expect(abs(h.cusps[1] - 352.3624602) < 1e-6)
    #expect(abs(h.cusps[2] - 28.1120028) < 1e-6)
  }
  let o = try eph.houses(tjd2000, latitude: 80, longitude: 0, system: .porphyry)
  #expect(o.error == nil)
}
// swetest -b1.1.2000 -ut12 -pf -xfAldebaran -fPl / -fP= -head: 69.7903173, 0.860m
@Test func fixstarVariants() throws {
  let eph = try Ephemeris()
  let a = try eph.fixstarUT("Aldebaran", tjd2000)
  #expect(a.name == "Aldebaran,alTau")
  #expect(abs(a.position.longitude - 69.7903173) < 1e-6)
  let et = tjd2000 + eph.deltatEx(tjd2000).deltaT
  #expect(abs(try eph.fixstar("Aldebaran", et).position.longitude - a.position.longitude) < 1e-9)
  let m = try eph.fixstarMag("Aldebaran")
  #expect(abs(m.magnitude - 0.860) < 0.0005)
  #expect(throws: SwissephError.self) { try eph.fixstarUT("NoSuchStarXyz", tjd2000) }
}
// manual 12.2: get_ayanamsa(_ut) is without nutation; the _ex functions
// with SEFLG_NONUT likewise; the difference to _ex without it is the
// nutation in longitude (SE_ECL_NUT x[2], manual 3.x)
@Test func ayanamsaVariants() throws {
  let eph = try Ephemeris()
  eph.setSidMode(.lahiri)
  let plain = eph.ayanamsaUT(tjd2000)
  let nonut = try eph.ayanamsaExUT(tjd2000, flags: [.noNutation]).ayanamsa
  let full = try eph.ayanamsaExUT(tjd2000).ayanamsa
  #expect(abs(plain - nonut) < 1e-9)
  let nut = try eph.calcUT(tjd2000, body: .eclipticNutation).values[2]
  #expect(abs((full - plain) - nut) < 1e-9)
  let et = tjd2000 + eph.deltatEx(tjd2000).deltaT
  #expect(abs(eph.ayanamsa(et) - plain) < 1e-9)
}
// deltat equals deltatEx when the same ephemeris is used (manual 10.2);
// sidtime0 with the obliquity and nutation of SE_ECL_NUT equals sidtime
@Test func timeVariants() throws {
  let eph = try Ephemeris()
  _ = try eph.calcUT(tjd2000, body: .sun)
  #expect(eph.deltat(tjd2000) == eph.deltatEx(tjd2000).deltaT)
  let en = try eph.calcUT(tjd2000, body: .eclipticNutation).values
  #expect(abs(eph.sidtime0(tjd2000, eps: en[0], nut: en[2]) - eph.sidtime(tjd2000)) < 1e-9)
}
// interpolation of nutation: switching it on and off again gives the
// original position (the cache is reset, sweph.c swe_ctx_set_interpolate_nut)
@Test func interpolateNut() throws {
  let eph = try Ephemeris()
  let p0 = try eph.calcUT(tjd2000, body: .moon).longitude
  eph.setInterpolateNut(true)
  let p1 = try eph.calcUT(tjd2000, body: .moon).longitude
  #expect(abs(p1 - p0) < 1e-6)
  eph.setInterpolateNut(false)
  #expect(try eph.calcUT(tjd2000, body: .moon).longitude == p0)
}
// astro models (swephlib.c, in-house function): the description names
// the models in use (lines "Delta T (long-term):", "Precession:" ...).
// Model list "D,P,P,N,B,J,J,S" (index SE_MODEL_*): precession long and
// short term = SEMOD_PREC_IAU_1976, described as "IAU 1976 (Lieske)"
// (swephlib.c get_precession_model); "" restores the models of the library
@Test func astroModels() throws {
  let eph = try Ephemeris()
  let d = eph.getAstroModels()
  #expect(d.contains("Precession:") && d.contains("Nutation:") && d.contains("Delta T"))
  let all = eph.getAstroModels("SE3.02+")
  #expect(all.contains("DELTA T MODELS (D)"))
  #expect(!d.contains("IAU 1976 (Lieske)"))
  eph.setAstroModels("0,\(SEMOD_PREC_IAU_1976),\(SEMOD_PREC_IAU_1976),0,0,0,0,0")
  let m = eph.getAstroModels()
  #expect(m.contains("Precession: IAU 1976 (Lieske)"))
  eph.setAstroModels("")
  #expect(eph.getAstroModels() == d)
}
// heliacal angles (swehel.c HeliacalAngle: dret[0] = Xm, [1] = Ym,
// [2] = Xm - Ym); topo_arcus_visionis gives one positive angle
@Test func heliacalAngles() throws {
  let eph = try Ephemeris()
  let tjd = 2452002.68719  // Venus heliacal rising in Zurich, see heliacal()
  let a = try eph.heliacalAngle(tjd, geo: zurich, atmosphere: swetestAtm, magnitude: -4, aziObject: 90, aziSun: 80, aziMoon: 270, altMoon: -30)
  #expect(abs(a.sunAltitude - (a.objectAltitude - a.arcusVisionis)) < 1e-9)
  let v = try eph.topoArcusVisionis(tjd, geo: zurich, atmosphere: swetestAtm, magnitude: -4, aziObject: 90, altObject: 5, aziSun: 80, aziMoon: 270, altMoon: -30)
  #expect(v > 0)
}
