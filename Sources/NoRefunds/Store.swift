import Foundation
import os

let log = Logger(subsystem: "io.kmbo.norefunds", category: "receipts")

struct Store {
    var folder = URL.applicationSupportDirectory.appending(path: "NoRefunds")

    func file(_ date: String) -> URL { folder.appending(path: "\(date).json") }

    func load(_ date: String) -> Day {
        guard let data = try? Data(contentsOf: file(date)) else { return Day(date: date) }
        if let day = try? JSONDecoder().decode(Day.self, from: data) { return day }
        try? FileManager.default.moveItem(at: file(date), to: file("\(date)-damaged-\(UUID().uuidString)"))
        return Day(date: date)
    }

    func save(_ day: Day) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try JSONEncoder().encode(day).write(to: file(day.date), options: .atomic)
        } catch {
            log.error("Could not save the day: \(error)")
        }
    }

    func recentApps(today: Day) -> Set<String> {
        let days = [today] + pastDates(before: today.date).prefix(14).map(load)
        return Set(days.flatMap { $0.apps.keys })
    }

    func pastDates(before today: String) -> [String] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        return files.filter { $0.count == 15 && $0.hasSuffix(".json") }
            .map { String($0.dropLast(5)) }
            .filter { $0 < today }
            .sorted(by: >)
    }
}
