import Foundation
import Testing
@testable import NoRefunds

struct StoreTests {
    private let store = Store(folder: FileManager.default.temporaryDirectory.appending(path: UUID().uuidString))
    private let busyDay = Day(date: "2026-12-24", apps: ["Slack": Usage(seconds: 900, opens: 3)])

    @Test func `a saved day comes back the same`() {
        store.save(busyDay)
        #expect(store.load(busyDay.date) == busyDay)
    }

    @Test func `reads files saved before auto-save existed`() throws {
        store.save(busyDay)
        let old = #"{"date":"2026-12-24","apps":{},"switches":7,"longestFocus":0,"printed":true}"#
        try Data(old.utf8).write(to: store.file(busyDay.date))
        #expect(store.load(busyDay.date).switches == 7)
    }

    @Test func `a damaged file is set aside, not lost`() throws {
        store.save(busyDay)
        try Data("oops".utf8).write(to: store.file(busyDay.date))
        #expect(store.load(busyDay.date) == Day(date: busyDay.date))
        let kept = try FileManager.default.contentsOfDirectory(atPath: store.folder.path)
        #expect(kept.contains { $0.hasPrefix("2026-12-24-damaged-") })
    }

    @Test func `lists past days newest first, without today`() {
        for date in ["2026-12-23", "2026-12-25", "2026-12-24"] { store.save(Day(date: date)) }
        #expect(store.pastDates(before: "2026-12-25") == ["2026-12-24", "2026-12-23"])
    }

    @Test func `a missed receipt prints once`() {
        store.save(busyDay)
        let tracker = Tracker(store: store)
        var printed: [String] = []
        tracker.onPrint = { day, _ in printed.append(day.date) }
        tracker.printMissedReceipt()
        tracker.printMissedReceipt()
        #expect(printed == ["2026-12-24"])
    }
}
