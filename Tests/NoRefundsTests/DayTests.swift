import Foundation
import Testing
@testable import NoRefunds

private func date(_ text: String) throws -> Date {
    let format = DateFormatter()
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyy-MM-dd HH:mm"
    return try #require(format.date(from: text))
}

struct DayTests {
    @Test(arguments: [("2026-12-26 03:59", "2026-12-25"), ("2026-12-26 04:00", "2026-12-26")])
    func `a new day starts at 4am`(now: String, expected: String) throws {
        #expect(try Day.key(date(now)) == expected)
    }

    @Test(arguments: [
        ("2026-12-25 17:59", 1080, false),
        ("2026-12-25 18:00", 1080, true),
        ("2026-12-26 01:00", 1080, true),
        ("2026-12-26 04:00", 1080, false),
        ("2026-12-26 01:30", 90, true),
        ("2026-12-25 23:00", 90, false),
    ])
    func `prints from the chosen time until 4am`(now: String, printMinutes: Int, expected: Bool) throws {
        #expect(try Day.isPrintTime(date(now), at: printMinutes) == expected)
    }

    @Test(arguments: [(59.0, "<1m"), (3599.0, "59m"), (3900.0, "1h 05m")])
    func `durations are easy to read`(seconds: Double, expected: String) {
        #expect(Day.duration(seconds) == expected)
    }

    @Test func `title spells out the date`() {
        #expect(Day(date: "2026-12-25").title == "Friday, 25th Dec 2026")
    }

    @Test func `counts time, switches and focus`() {
        var day = Day(date: "2026-12-25")
        day.opened("Slack", isSwitch: false)
        day.used("Slack", seconds: 60, streak: 60)
        day.opened("Xcode", isSwitch: true)
        day.used("Xcode", seconds: 30, streak: 30)
        #expect(day.switches == 1)
        #expect(day.total == 90)
        #expect(day.longestFocus == 60)
        #expect(day.topApps.map(\.name) == ["Slack", "Xcode"])
    }

    @Test func `hidden apps are never named but their time still counts`() {
        let day = Day(date: "2026-12-25", apps: [
            "Slack": Usage(seconds: 5000, opens: 2), "Xcode": Usage(seconds: 1000, opens: 1),
        ], longestFocus: 1000)
        #expect(day.shownApps(hiding: ["Slack"], limit: 5).map(\.name) == ["Xcode"])
        #expect(day.shownApps(hiding: [], limit: 1).map(\.name) == ["Slack"])
        #expect(day.total == 6000)
        #expect(day.verdict(hiding: []).contains("work"))
        #expect(!day.verdict(hiding: ["Slack"]).contains("work"))
    }

    @Test func `battery only counts what was used, not charging`() {
        var day = Day(date: "2026-12-25")
        for (before, now) in [(80, 75), (75, 90), (90, 88)] { day.batteryChanged(from: before, to: now) }
        #expect(day.batteryUsed == 7)
    }

    @Test(arguments: [(599.0, false, false), (600.0, false, true), (600.0, true, false)])
    func `only prints once and after ten minutes`(seconds: Double, printed: Bool, expected: Bool) {
        let day = Day(date: "2026-12-25", apps: ["Slack": Usage(seconds: seconds, opens: 1)], printed: printed)
        #expect(day.isWorthPrinting == expected)
    }

    @Test(arguments: [(114, true), (113, true), (112, false), (1080, false)])
    func `a later time prints today's receipt again`(printMinutes: Int, expected: Bool) throws {
        var day = Day(date: "2026-12-25", apps: ["Slack": Usage(seconds: 600, opens: 1)], printed: true)
        day.printTimeChanged(to: printMinutes, now: try date("2026-12-26 01:53"))
        #expect(day.isWorthPrinting == expected)
    }
}
