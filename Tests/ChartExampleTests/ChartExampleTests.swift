// Runs the chart of Examples/ChartExample (the Swiss Ephemeris birth chart,
// 1997-09-30 14:00 UT, Zollikon) and compares it exactly with
// chart_example.txt, copied from nse3dev/test (Node.js binding); according
// to its test, that file is the output of chart_example.py of pyswisseph3.
// The ephemeris path is a directory without files: the planets come from
// the ephemeris compiled into the library, the output shows no local path.
// SE_EPHE_PATH is removed from the environment, because the library would
// take it instead (manual 2.2).
import Foundation
import Testing
@testable import ChartExample
let expected: String = {
  let dir = "\(#filePath)".split(separator: "/", omittingEmptySubsequences: false).dropLast().joined(separator: "/")
  return (try? String(contentsOfFile: dir + "/chart_example.txt", encoding: .utf8)) ?? ""
}()
@Test func referenceChart() throws {
  unsetenv("SE_EPHE_PATH")
  #expect(!expected.isEmpty)
  let a = try parseArguments([])
  let out = try chartReport(a, ephePath: "/nonexistent-dir")
  #expect(out == expected)
}
// the same chart with all arguments given, without the default name line
@Test func explicitArguments() throws {
  unsetenv("SE_EPHE_PATH")
  let a = try parseArguments(["1997-09-30", "14:00:00", "47.3333333333", "8.5833333333", "Zollikon, Switzerland"])
  let out = try chartReport(a, ephePath: "/nonexistent-dir")
  #expect(out == expected.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false)[1])
}
@Test func badArguments() {
  #expect(throws: UsageError.self) { try parseArguments(["1997/09/30"]) }
  #expect(throws: UsageError.self) { try parseArguments(["1997-09-30", "14:00", "47x20"]) }
  #expect(throws: UsageError.self) { try parseArguments(["a", "b", "c", "d", "e", "f"]) }
}
