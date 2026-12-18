// Minimal natal chart calculation with Swisseph3 (Swift binding of Swiss
// Ephemeris 3). Swift version of chart_example.py of pyswisseph3 and
// chart_example.js of swisseph3 (Node.js), with the same output.
// The house cusps are indexed as in the C library: cusps[1] is house 1,
// cusps[0] is unused (0).
//
//   swift run ChartExample [date [time [lat [lon [place]]]]]
//
//   date  YYYY-MM-DD (Gregorian calendar)
//   time  HH:MM or HH:MM:SS in UTC (no time zones)
//   lat   geographic latitude, degrees and minutes: 47n20 (s for south)
//   lon   geographic longitude, degrees and minutes: 8e35 (w for west)
//         (decimal degrees also work, north and east positive: 47.3333)
//   place name of the place, only for the output; in quotes if it has spaces
//         (default: Zollikon, Switzerland with the default coordinates,
//         else none)
//
// Missing arguments are taken from the built-in example, the Swiss Ephemeris
// birth chart: 30 Sept 1997, 16:00 local time = 14:00 UTC, Zollikon,
// Switzerland (47n20, 8e35), https://www.astro.com/swisseph/swephchart_e.htm
//   swift run ChartExample 1997-09-30 14:00 47n20 8e35 "Zollikon, Switzerland"
//
// When an astronomical telescope is built, the moment of 'first light' is
// celebrated. For the Swiss Ephemeris, we use the 'first laser light', the
// burning of the first CDROM for a licensed customer, as the appropriate
// moment of birth.
//
// Swiss Ephemeris 3 has the planets of 1200-2400 compiled into the library;
// for this period no ephemeris files are needed. The program reports whether
// the compiled-in data or a file in EPHE_PATH was used.
import Foundation
import Swisseph3
// directory with sepl_*.se3 etc.: environment variable EPHE_PATH, else this
let defaultEphePath = "/usr/share/sweph/ephe"
let signs = ["Ari", "Tau", "Gem", "Cnc", "Leo", "Vir", "Lib", "Sco", "Sgr", "Cap", "Aqr", "Psc"]
let planets: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto, .meanNode, .chiron]
// aspect name, angle, orb
let aspects: [(name: String, angle: Double, orb: Double)] = [("Conjunction", 0, 8), ("Opposition", 180, 8), ("Trine", 120, 7), ("Square", 90, 7), ("Sextile", 60, 5)]
let defaults = ["1997-09-30", "14:00", "47n20", "8e35"]
/// The command line arguments of a chart.
struct ChartArguments {
  var year: Int
  var month: Int
  var day: Int
  var hour: Int
  var minute: Int
  var second: Int
  var latitude: Double
  var longitude: Double
  var place: String
  /// "Swiss Ephemeris birth chart" for the defaults, else ""
  var name: String
}
struct UsageError: Error {
  var message: String
}
// right-aligned text with leading spaces or zeros
func pad(_ n: Int, _ width: Int, _ ch: Character = " ") -> String {
  let s = String(n)
  return String(repeating: ch, count: max(0, width - s.count)) + s
}
// left-aligned text, filled with spaces
func padEnd(_ s: String, _ width: Int) -> String {
  s + String(repeating: " ", count: max(0, width - s.count))
}
// ecliptic longitude -> '15°23'07" Ari'
func fmtLon(_ lon: Double) -> String {
  let sign = Int(lon / 30)
  let d = lon.truncatingRemainder(dividingBy: 30)
  var deg = Int(d)
  let m = (d - Double(deg)) * 60
  var mi = Int(m)
  var sec = Int(((m - Double(mi)) * 60).rounded())
  if sec == 60 {
    sec = 0
    mi += 1
  }
  if mi == 60 {
    mi = 0
    deg += 1
  }
  return "\(pad(deg, 2))°\(pad(mi, 2, "0"))'\(pad(sec, 2, "0"))\" \(signs[sign])"
}
// '47n20' or '8e35' (degrees, letter, minutes) or decimal -> degrees;
// pos/neg are the letters of the positive and negative direction
func parseCoord(_ str: String, _ pos: Character, _ neg: Character) throws -> Double {
  let s = str.lowercased()
  for (letter, sign) in [(pos, 1.0), (neg, -1.0)] where s.contains(letter) {
    let parts = s.split(separator: letter, maxSplits: 1, omittingEmptySubsequences: false)
    let deg = String(parts[0])
    let minute = parts.count > 1 ? String(parts[1]) : ""
    guard !deg.isEmpty, deg.allSatisfy(\.isASCIIDigit), minute.allSatisfy(\.isASCIIDigit), let d = Double(deg) else {
      throw UsageError(message: "bad coordinate")
    }
    return sign * (d + (Double(minute) ?? 0) / 60)
  }
  guard let x = Double(s) else {
    throw UsageError(message: "bad coordinate")
  }
  return x
}
// degrees -> '47n20' / '8e35' (rounded to the minute)
func fmtCoord(_ x: Double, _ pos: Character, _ neg: Character) -> String {
  let m = Int((abs(x) * 60).rounded())
  return "\(m / 60)\(x >= 0 ? pos : neg)\(pad(m % 60, 2, "0"))"
}
extension Character {
  var isASCIIDigit: Bool { isASCII && isNumber }
}
// command line: date, time (UTC), latitude, longitude, place; missing ones
// default to the Swiss Ephemeris birth chart (Zollikon, 47n20 8e35)
func parseArguments(_ argv: [String]) throws -> ChartArguments {
  if argv.count > 5 {
    throw UsageError(message: "too many arguments")
  }
  let v = (0..<4).map { $0 < argv.count ? argv[$0] : defaults[$0] }
  let dateParts = v[0].split(separator: "-", omittingEmptySubsequences: false).map { Int($0) }
  let timeParts = v[1].split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
  guard dateParts.count == 3, dateParts.allSatisfy({ $0 != nil }), (2...3).contains(timeParts.count), timeParts.allSatisfy({ $0 != nil }) else {
    throw UsageError(message: "date must be YYYY-MM-DD and time HH:MM or HH:MM:SS")
  }
  let lat: Double
  let lon: Double
  do {
    lat = try parseCoord(v[2], "n", "s")
    lon = try parseCoord(v[3], "e", "w")
  } catch {
    throw UsageError(message: "latitude like 47n20, longitude like 8e35")
  }
  var place = argv.count > 4 ? argv[4] : ""
  if argv.count <= 4 && v[2] == "47n20" && v[3] == "8e35" {
    place = "Zollikon, Switzerland"
  }
  return ChartArguments(year: dateParts[0]!, month: dateParts[1]!, day: dateParts[2]!, hour: timeParts[0]!, minute: timeParts[1]!, second: timeParts.count == 3 ? timeParts[2]! : 0, latitude: lat, longitude: lon, place: place, name: v == defaults ? "Swiss Ephemeris birth chart" : "")
}
/// The chart as text, as printed by the program; ephePath: directory with
/// ephemeris files.
func chartReport(_ a: ChartArguments, ephePath: String) throws -> String {
  var out: [String] = []
  if !a.name.isEmpty {
    out.append(a.name)
  }
  let eph = try Ephemeris()
  eph.setEphePath(ephePath)
  // date and time in UTC -> Julian Day (UT)
  let hour = Double(a.hour) + Double(a.minute) / 60 + Double(a.second) / 3600
  let jd = Swisseph.julday(year: a.year, month: a.month, day: a.day, hour: hour)
  out.append("Birth: \(pad(a.year, 4, "0"))-\(pad(a.month, 2, "0"))-\(pad(a.day, 2, "0")) \(pad(a.hour, 2, "0")):\(pad(a.minute, 2, "0")):\(pad(a.second, 2, "0")) UTC  JD(UT) = \(String(format: "%.6f", jd))")
  let coord = "\(fmtCoord(a.latitude, "n", "s")) \(fmtCoord(a.longitude, "e", "w"))"
  out.append(a.place.isEmpty ? "Place: \(coord)\n" : "Place: \(a.place), \(coord)\n")
  // planet positions; skipped, e.g. outside 1200-2400 without sepl_*.se3
  var pos: [(name: String, position: Position)] = []
  for p in planets {
    do {
      pos.append((eph.name(of: p), try eph.calcUT(jd, body: p, flags: .speed)))
    } catch {
      out.append("  skipped \(eph.name(of: p)): \(error)")
    }
  }
  out.append("Planets:")
  for (name, p) in pos {
    out.append("  \(padEnd(name, 12)) \(fmtLon(p.longitude))\(p.longitudeSpeed < 0 ? " R" : "")")
  }
  // SE3 has the planets of 1200-2400 compiled into the library. The file
  // name of the last calculation has no directory if the compiled-in data
  // were used, and the full path if a file was read.
  var ephemeris: String
  do {
    _ = try eph.calcUT(jd, body: .sun, flags: [])
    let file = eph.currentFileData(.planet)?.path ?? ""
    ephemeris = file.contains("/") ? "file \(file)" : "compiled into the library (\(file))"
  } catch {
    ephemeris = "none (\(error))"
  }
  out.append("\n  ephemeris used: \(ephemeris)")
  // house cusps (cusps[1] to cusps[12]; cusps[0] is 0), Ascendant and MC
  let h = try eph.houses(jd, latitude: a.latitude, longitude: a.longitude, system: .placidus)
  out.append("\nHouses (Placidus):")
  out.append("  ASC  \(fmtLon(h.ascendant))")
  out.append("  MC   \(fmtLon(h.mc))")
  for i in 1...12 {
    out.append("  \(pad(i, 2))   \(fmtLon(h.cusps[i]))")
  }
  out.append("\nAspects:")
  for i in 0..<pos.count {
    for j in (i + 1)..<pos.count {
      var diff = abs(pos[i].position.longitude - pos[j].position.longitude).truncatingRemainder(dividingBy: 360)
      if diff > 180 {
        diff = 360 - diff
      }
      for asp in aspects where abs(diff - asp.angle) <= asp.orb {
        let o = String(format: "%+.2f", diff - asp.angle)
        out.append("  \(padEnd(pos[i].name, 12)) \(padEnd(asp.name, 12)) \(padEnd(pos[j].name, 12)) orb \(o)°")
      }
    }
  }
  return out.joined(separator: "\n") + "\n"
}
@main
struct ChartExample {
  static func main() {
    let argv = Array(CommandLine.arguments.dropFirst())
    if argv.contains("-h") || argv.contains("--help") {
      print("usage: swift run ChartExample [date [time [lat [lon [place]]]]]")
      print("  date YYYY-MM-DD, time HH:MM[:SS] UTC, lat 47n20, lon 8e35, place name")
      return
    }
    do {
      let a = try parseArguments(argv)
      let ephePath = ProcessInfo.processInfo.environment["EPHE_PATH"] ?? defaultEphePath
      print(try chartReport(a, ephePath: ephePath), terminator: "")
    } catch let e as UsageError {
      FileHandle.standardError.write(Data("error: \(e.message)\nusage: swift run ChartExample [date [time [lat [lon [place]]]]]\n  date YYYY-MM-DD, time HH:MM[:SS] UTC, lat 47n20, lon 8e35, place name\n".utf8))
      exit(2)
    } catch {
      FileHandle.standardError.write(Data("error: \(error)\n".utf8))
      exit(1)
    }
  }
}
