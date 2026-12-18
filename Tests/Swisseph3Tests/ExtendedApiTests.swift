// Tests of the functions not covered in Swisseph3Tests.swift.
// Reference values: /home/se3work/swetest (SE 3.02.00 development state,
// binary of 16 Dec 2026), command at each test; where swetest has no
// option for a function, the test checks it against other functions.
// Array indices as in the manual /home/se3work/doc/swephprg3.md.
import Foundation
import Testing
@testable import Swisseph3
// 1 Jan 2000 0h UT, start of the searches
let start2000 = Swisseph.julday(year: 2000, month: 1, day: 1, hour: 0)
// atmosphere as swetest uses it (swetest.c:886): 1013.25 mbar, 15 deg C, 40 %
let swetestAtm = Atmosphere(pressure: 1013.25, temperature: 15, humidity: 40)
func dms(_ d: Double, _ m: Double, _ s: Double) -> Double {
  let v = abs(d) + m / 60 + s / 3600
  return d < 0 ? -v : v
}
func tdt(_ eph: Ephemeris, _ tjdUT: Double) -> Double {
  tjdUT + eph.deltatEx(tjdUT).deltaT
}
// TT versions give the same result as the UT versions at UT + Delta T
@Test func ttVersions() throws {
  let eph = try Ephemeris()
  let et = tdt(eph, tjd2000)
  let a = try eph.fixstar2UT("Aldebaran", tjd2000).position.longitude
  #expect(abs(try eph.fixstar2("Aldebaran", et).position.longitude - a) < 1e-9)
  eph.setSidMode(.lahiri)
  let ay = try eph.ayanamsaExUT(tjd2000).ayanamsa
  #expect(abs(try eph.ayanamsaEx(et).ayanamsa - ay) < 1e-9)
  let p = try eph.phenoUT(tjd2000, body: .mars)
  #expect(abs(try eph.pheno(et, body: .mars).phaseAngle - p.phaseAngle) < 1e-9)
  let n = try eph.nodApsUT(tjd2000, body: .mars, method: .mean)
  #expect(abs(try eph.nodAps(et, body: .mars, method: .mean).ascending.longitude - n.ascending.longitude) < 1e-9)
  // crossings in TT: result minus Delta T equals the UT result
  let su = try eph.solcrossUT(90, after: tjd2000)
  #expect(abs(try eph.solcross(90, after: et) - tdt(eph, su)) < 1e-7)
  let mu = try eph.mooncrossUT(90, after: tjd2000)
  #expect(abs(try eph.mooncross(90, after: et) - tdt(eph, mu)) < 1e-7)
  let nu = try eph.mooncrossNodeUT(after: tjd2000)
  #expect(abs(try eph.mooncrossNode(after: et).jd - tdt(eph, nu.jd)) < 1e-7)
  // jdetToUtc of TT of 1 Jan 2000 12h UTC gives that date back
  let d = DateTime(year: 2000, month: 1, day: 1, hour: 12, minute: 0, second: 0)
  let u = eph.jdetToUtc(try eph.utcToJd(d).et)
  #expect(u.year == 2000 && u.month == 1 && u.day == 1 && u.hour == 12 && u.minute == 0)
  #expect(abs(u.second) < 1e-3)
}
// swetest -b1.1.2000 -ut12 -pc4 -p0 -fPl -head: Mars-centric Sun 179.4388465
@Test func planetocentric() throws {
  let eph = try Ephemeris()
  let r = try eph.calcPctr(tdt(eph, tjd2000), body: .sun, center: .mars)
  #expect(abs(r.longitude - 179.4388465) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -p1 -fPl -topo8.54,47.38,0 -head: 222.9882585
@Test func topocentric() throws {
  let eph = try Ephemeris()
  eph.setTopo(zurich)
  let m = try eph.calcUT(tjd2000, body: .moon, flags: [.topocentric])
  #expect(abs(m.longitude - 222.9882585) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -pf -xfAldebaran -fP= -head: 0.860m
@Test func starMagnitude() throws {
  let eph = try Ephemeris()
  let m = try eph.fixstar2Mag("Aldebaran")
  #expect(m.name == "Aldebaran,alTau")
  #expect(abs(m.magnitude - 0.860) < 0.0005)
}
// swetest -b1.1.2000 -ut12 -p4 -f'P+-*/=' -head:
// 31 27'47.4149"  0.926487923  47 36'12.5137"  0 0'5.0532"  1.036m
@Test func phenomena() throws {
  let eph = try Ephemeris()
  let a = try eph.phenoUT(tjd2000, body: .mars)
  #expect(a.attr.count == 20)
  #expect(abs(a.phaseAngle - dms(31, 27, 47.4149)) < 1e-7)
  #expect(abs(a.phase - 0.926487923) < 1e-9)
  #expect(abs(a.elongation - dms(47, 36, 12.5137)) < 1e-7)
  #expect(abs(a.apparentDiameter - dms(0, 0, 5.0532)) < 1e-7)
  #expect(abs(a.magnitude - 1.036) < 0.0005)
}
// swetest -b1.1.2000 -ut12 -p0 -fPihk -geopos8.54,47.38,0 -head:
// azimuth 7.5226041, true altitude 19.2422274, apparent altitude 19.2878232
// swetest takes the topocentric equatorial position and SE_EQU2HOR
// (swetest.c:1840-1850)
@Test func horizontal() throws {
  let eph = try Ephemeris()
  eph.setTopo(zurich)
  let sun = try eph.calcUT(tjd2000, body: .sun, flags: [.equatorial, .topocentric])
  let h = eph.azalt(tjd2000, from: .equatorial, geo: zurich, atpress: 1013.25, attemp: 15, position: sun.spherical)
  #expect(abs(h.azimuth - 7.5226041) < 1e-6)
  #expect(abs(h.trueAltitude - 19.2422274) < 1e-6)
  #expect(abs(h.apparentAltitude - 19.2878232) < 1e-6)
  // back to equatorial coordinates
  let e = eph.azaltRev(tjd2000, to: .equatorial, geo: zurich, azimuth: h.azimuth, trueAltitude: h.trueAltitude)
  #expect(abs(e.longitude - sun.longitude) < 1e-6)
  #expect(abs(e.latitude - sun.latitude) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -p4 -fPgj -house8.54,47.38,P -head: Mars house 11.6551909
// same with G: Gauquelin sector 5.0344272
@Test func housePositions() throws {
  let eph = try Ephemeris()
  let h = try eph.houses(tjd2000, latitude: zurich.latitude, longitude: zurich.longitude)
  let eps = try eph.calcUT(tjd2000, body: .eclipticNutation).longitude
  let mars = try eph.calcUT(tjd2000, body: .mars)
  let hp = try eph.housePos(armc: h.armc, latitude: zurich.latitude, eps: eps, system: .placidus, eclipticLongitude: mars.longitude, eclipticLatitude: mars.latitude)
  #expect(abs(hp - 11.6551909) < 1e-6)
  let gp = try eph.housePos(armc: h.armc, latitude: zurich.latitude, eps: eps, system: .gauquelinSectors, eclipticLongitude: mars.longitude, eclipticLatitude: mars.latitude)
  #expect(abs(gp - 5.0344272) < 1e-6)
  // gauquelin_sector method 0 (with latitude) = house_pos with 'G' (manual 16.1)
  let gs = try eph.gauquelinSector(tjd2000, of: .body(.mars), method: .withLatitude, geo: zurich)
  #expect(abs(gs - gp) < 1e-6)
  // houses from ARMC and eps give the same cusps
  let ha = try eph.housesArmc(armc: h.ascmc[2], latitude: zurich.latitude, eps: eps)
  let ha2 = try eph.housesArmcEx2(armc: h.ascmc[2], latitude: zurich.latitude, eps: eps)
  for i in 1...12 {
    #expect(abs(ha.cusps[i] - h.cusps[i]) < 1e-9)
    #expect(abs(ha2.cusps[i] - h.cusps[i]) < 1e-9)
  }
  #expect(ha.cuspSpeeds.isEmpty && ha2.cuspSpeeds.count == 13)
  // ARMC = sidereal time * 15 + longitude
  let armc = (eph.sidtime(tjd2000) * 15 + zurich.longitude).truncatingRemainder(dividingBy: 360)
  #expect(abs(armc - 288.9970724) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -p4 -fPn -head: mean nodes Mars 7.6738665 248.8810670
@Test func nodes() throws {
  let eph = try Ephemeris()
  let n = try eph.nodApsUT(tjd2000, body: .mars, method: .mean)
  #expect(abs(n.ascending.longitude - 7.6738665) < 1e-6)
  #expect(abs(n.descending.longitude - 248.8810670) < 1e-6)
}
// swetest -b1.1.2000 -ut12 -p4 -orbel -head: dist. pericenter 1.381497,
// dist. apocenter 1.665861 (heliocentric Kepler ellipse, manual 7.3)
@Test func orbitDistances() throws {
  let eph = try Ephemeris()
  let et = tdt(eph, tjd2000)
  let d = try eph.orbitMaxMinTrueDistance(et, body: .mars, flags: [.heliocentric])
  #expect(abs(d.max - 1.665861) < 1e-6)
  #expect(abs(d.min - 1.381497) < 1e-6)
  // true distance on the osculating ellipse: a (1 - e cos E) with the
  // eccentric anomaly E = dret[8] (swecl orbit_max_min_true_distance_helio)
  let el = try eph.orbitalElements(et, body: .mars, flags: [.heliocentric])
  let r = el.semimajorAxis * (1 - el.eccentricity * cos(el.eccentricAnomaly * Double.pi / 180))
  #expect(abs(d.true - r) < 1e-9)
}
// heliocentric crossing: Mars at the crossing time is at the longitude
@Test func helioCrossing() throws {
  let eph = try Ephemeris()
  let jx = try eph.helioCrossUT(body: .mars, 100, from: tjd2000)
  #expect(jx > tjd2000)
  let lon = try eph.calcUT(jx, body: .mars, flags: [.heliocentric]).longitude
  #expect(abs(lon - 100) < 1e-6)
  let jb = try eph.helioCrossUT(body: .mars, 100, from: tjd2000, backward: true)
  #expect(jb < tjd2000)
  let et = tdt(eph, tjd2000)
  #expect(abs(try eph.helioCross(body: .mars, 100, from: et) - tdt(eph, jx)) < 1e-6)
}
// swetest -b1.1.2000 -rise -p0 -geopos8.54,47.38,0 -n1 -head -lmt: rise 07:47:23.5 LMT
// same with -lat: rise 07:44:12.1 LAT; swetest prints 0.1 s
@Test func localTime() throws {
  let eph = try Ephemeris()
  let lmt = start2000 + (7 + 47.0 / 60 + 23.5 / 3600) / 24
  let lat = start2000 + (7 + 44.0 / 60 + 12.1 / 3600) / 24
  #expect(abs(try eph.lmtToLat(lmt, geolon: zurich.longitude) - lat) * 86400 < 0.15)
  #expect(abs(try eph.latToLmt(lat, geolon: zurich.longitude) - lmt) * 86400 < 0.15)
  // equation of time = LAT - LMT, input UT (swedate.c swe_ctx_lmt_to_lat)
  let e = try eph.timeEqu(lmt - zurich.longitude / 360)
  #expect(abs(e - (lat - lmt)) * 86400 < 0.15)
}
// swetest -b1.1.2000 -solecl -n1 -head: maximum 2451580.034294 at 134 20'2" -70 15'30"
// swetest -b1.1.2000 -solecl -local -geopos8.54,47.38,0 -n1 -head:
// partial 31.05.2003, maximum 2452790.651125, 0.7062/0.7064/0.6177
// = attr[8] (NASA magnitude) / attr[0] / attr[2] (swetest.c:3394)
@Test func solarEclipseDetails() throws {
  let eph = try Ephemeris()
  let glob = try eph.solEclipseWhenGlob(start2000)
  let w = try eph.solEclipseWhere(glob.maximum)
  #expect(abs(w.longitude - dms(134, 20, 2)) < 1e-3)
  #expect(abs(w.latitude - dms(-70, 15, 30)) < 1e-3)
  let loc = try eph.solEclipseWhenLoc(start2000, geo: zurich)
  #expect(loc.type.contains(.partial))
  #expect(abs(loc.maximum - 2452790.651125) < 1e-6)
  // attr[0] fraction of diameter, attr[2] obscuration (manual 8.2)
  #expect(abs(loc.attributes.nasaMagnitude - 0.7062) < 5e-5)
  #expect(abs(loc.attributes.fractionOfDiameter - 0.7064) < 5e-5)
  #expect(abs(loc.attributes.obscuration - 0.6177) < 5e-5)
  let how = try eph.solEclipseHow(loc.maximum, geo: zurich)
  #expect(abs(how.attributes.fractionOfDiameter - loc.attributes.fractionOfDiameter) < 1e-6)
}
// swetest -b1.1.2000 -lunecl -n1 -head: total, maximum 2451564.696883,
// umbral/penumbral magnitude 1.3249/2.3058
@Test func lunarEclipseDetails() throws {
  let eph = try Ephemeris()
  let glob = try eph.lunEclipseWhen(start2000)
  let how = try eph.lunEclipseHow(glob.maximum, geo: zurich)
  #expect(abs(how.attributes.umbralMagnitude - 1.3249) < 5e-5)
  #expect(abs(how.attributes.penumbralMagnitude - 2.3058) < 5e-5)
  // the eclipse of 21 Jan 2000 is visible in Zurich (maximum at 04:43 UT)
  let loc = try eph.lunEclipseWhenLoc(start2000, geo: zurich)
  #expect(abs(loc.maximum - glob.maximum) < 1e-6)
}
// swetest -b1.1.2000 -occult -p6 -n1 -head: Saturn, maximum 2452052.768103 at 123 59' -65 45'
// swetest -b1.1.2000 -occult -pf -xfAldebaran -n1 -head: maximum 2451561.306131 at -122 47' 70 7'
// same with -local -geopos8.54,47.38,0: total (daytime), maximum 2457270.738072
@Test func occultations() throws {
  let eph = try Ephemeris()
  let sat = try #require(try eph.lunOccultWhenGlob(start2000, of: .body(.saturn)))
  #expect(sat.type.contains(.total))
  #expect(abs(sat.maximum - 2452052.768103) < 1e-6)
  let sw = try eph.lunOccultWhere(sat.maximum, of: .body(.saturn))
  #expect(abs(sw.longitude - dms(123, 59, 0)) < 0.01)
  #expect(abs(sw.latitude - dms(-65, 45, 0)) < 0.01)
  let ald = try #require(try eph.lunOccultWhenGlob(start2000, of: .star("Aldebaran")))
  #expect(abs(ald.maximum - 2451561.306131) < 1e-6)
  let aw = try eph.lunOccultWhere(ald.maximum, of: .star("Aldebaran"))
  #expect(abs(aw.longitude - dms(-122, 47, 0)) < 0.01)
  #expect(abs(aw.latitude - dms(70, 7, 0)) < 0.01)
  let al = try #require(try eph.lunOccultWhenLoc(start2000, of: .star("Aldebaran"), geo: zurich))
  #expect(abs(al.maximum - 2457270.738072) < 1e-6)
}
// swetest -b1.1.2000 -hev1 -p3 -geopos8.54,47.38,0 -n1 -head:
// Venus heliacal rising 2001/04/03 04:29:33.2 UT (2452002.68719)
// swetest: atmosphere 1013.25, 15, 40, 0; observer all 0; helflag = SEFLG_SWIEPH
@Test func heliacal() throws {
  let eph = try Ephemeris()
  let r = try eph.heliacalUT(start2000, of: .body(.venus), event: .heliacalRising, geo: zurich, atmosphere: swetestAtm)
  #expect(abs(r.visibilityStart - 2452002.68719) < 1e-5)
  let ph = try eph.heliacalPhenoUT(r.visibilityStart, of: .body(.venus), event: .heliacalRising, geo: zurich, atmosphere: swetestAtm)
  #expect(ph.darr.count == 50)
  // darr[0] topocentric altitude of the object: Venus has risen
  #expect(ph.objectAltitude > 0)
  let v = try eph.visLimitMag(r.visibilityStart, of: .body(.venus), geo: zurich, atmosphere: swetestAtm)
  #expect(!v.belowHorizon)
  #expect(v.dret.count == 8)
}
// settings that change the state of the context
@Test func settings() throws {
  let eph = try Ephemeris()
  // file data of the last calculation: planet file sepl_18 (on disk or built in)
  _ = try eph.calcUT(tjd2000, body: .mars)
  let f = try #require(eph.currentFileData(.planet))
  #expect(f.path.hasSuffix("sepl_18.se3"))
  #expect(f.start <= tjd2000 && tjd2000 <= f.end)
  #expect(eph.denum == f.denum)
  // user-defined Delta T, then back to automatic
  let dt0 = eph.deltatEx(tjd2000).deltaT
  eph.setDeltaTUserdef(0.001)
  #expect(eph.deltatEx(tjd2000).deltaT == 0.001)
  eph.setDeltaTUserdef(SE_DELTAT_AUTOMATIC)
  #expect(eph.deltatEx(tjd2000).deltaT == dt0)
  // tidal acceleration round trip
  let acc = eph.tidalAcceleration
  eph.tidalAcceleration = -25.8
  #expect(eph.tidalAcceleration == -25.8)
  eph.tidalAcceleration = acc
  // the lapse rate of the context reaches azalt. It only changes the dip
  // of the horizon (swecl.c calc_dip): the apparent altitude is returned
  // only if it is above the dip, else the true altitude. A higher lapse rate
  // gives a higher dip. Body with apparent altitude between the two dips:
  let high = GeoPos(longitude: 8.54, latitude: 47.38, altitude: 3000)
  let dipDefault = Swisseph.refracExtended(-2, geoalt: 3000, atpress: 700, attemp: 0, lapseRate: 0.0065, direction: .trueToApparent).dip
  let dipHigh = Swisseph.refracExtended(-2, geoalt: 3000, atpress: 700, attemp: 0, lapseRate: 0.01, direction: .trueToApparent).dip
  #expect(dipDefault < dipHigh)
  let trueAlt = Swisseph.refracExtended((dipDefault + dipHigh) / 2, geoalt: 3000, atpress: 700, attemp: 0, lapseRate: 0.0065, direction: .apparentToTrue).altitude
  let x = eph.azaltRev(tjd2000, to: .equatorial, geo: high, azimuth: 90, trueAltitude: trueAlt)
  let xin = Spherical(longitude: x.longitude, latitude: x.latitude)
  let a1 = eph.azalt(tjd2000, from: .equatorial, geo: high, atpress: 700, attemp: 0, position: xin)
  #expect(a1.apparentAltitude > a1.trueAltitude)
  eph.setLapseRate(0.01)
  let a2 = eph.azalt(tjd2000, from: .equatorial, geo: high, atpress: 700, attemp: 0, position: xin)
  #expect(a2.apparentAltitude == a2.trueAltitude)
  // after close the context still works
  let before = try eph.calcUT(tjd2000, body: .mars).longitude
  eph.close()
  #expect(try eph.calcUT(tjd2000, body: .mars).longitude == before)
}
// contexts are independent: a sidereal mode set in one does not affect another
@Test func contextIndependence() throws {
  let a = try Ephemeris()
  let b = try Ephemeris()
  a.setSidMode(.lahiri)
  b.setSidMode(.faganBradley)
  let la = try a.ayanamsaExUT(tjd2000).ayanamsa
  let lb = try b.ayanamsaExUT(tjd2000).ayanamsa
  #expect(la != lb)
  #expect(abs(la - dms(23, 51, 11.6009)) < 1e-6)
}
