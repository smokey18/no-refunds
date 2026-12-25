import Foundation

struct Usage: Codable, Equatable {
    var seconds = 0.0
    var opens = 0
}

struct Day: Codable, Equatable {
    var date: String
    var apps: [String: Usage] = [:]
    var switches = 0
    var longestFocus = 0.0
    var printed = false
    var saved: Bool?
    var screenOn: Double?
    var batteryUsed: Int?

    static let lateNightEndsAtHour = 4

    static func shifted(_ now: Date) -> Date {
        Calendar.current.date(byAdding: .hour, value: -lateNightEndsAtHour, to: now)!
    }

    static let keyFormat: DateFormatter = {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        return format
    }()

    static func key(_ now: Date) -> String { keyFormat.string(from: shifted(now)) }

    static func minutes(_ time: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        return parts.hour! * 60 + parts.minute!
    }

    static func isPrintTime(_ now: Date, at printMinutes: Int) -> Bool {
        let sinceDayStarted = { (minutes: Int) in (minutes - lateNightEndsAtHour * 60 + 1440) % 1440 }
        return sinceDayStarted(minutes(now)) >= sinceDayStarted(printMinutes)
    }

    var isWorthPrinting: Bool { !printed && total >= 600 }

    var total: Double { apps.values.reduce(0) { $0 + $1.seconds } }

    var topApps: [(name: String, usage: Usage)] {
        apps.map { (name: $0.key, usage: $0.value) }
            .sorted { ($0.usage.seconds, $1.name) > ($1.usage.seconds, $0.name) }
    }

    func shownApps(hiding hidden: Set<String>, limit: Int) -> [(name: String, usage: Usage)] {
        Array(topApps.filter { !hidden.contains($0.name) }.prefix(limit))
    }

    var title: String {
        guard let day = Day.keyFormat.date(from: date) else { return date }
        let ordinal = NumberFormatter()
        ordinal.locale = Locale(identifier: "en_GB")
        ordinal.numberStyle = .ordinal
        let number = Calendar.current.component(.day, from: day)
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_GB")
        format.dateFormat = "EEEE"
        let weekday = format.string(from: day)
        format.dateFormat = "MMM yyyy"
        return "\(weekday), \(ordinal.string(from: number as NSNumber)!) \(format.string(from: day))"
    }

    mutating func opened(_ app: String, isSwitch: Bool) {
        apps[app, default: Usage()].opens += 1
        if isSwitch { switches += 1 }
    }

    mutating func used(_ app: String, seconds: Double, streak: Double) {
        apps[app, default: Usage()].seconds += seconds
        longestFocus = max(longestFocus, streak)
    }

    mutating func printTimeChanged(to printMinutes: Int, now: Date) {
        guard !Day.isPrintTime(now.addingTimeInterval(-60), at: printMinutes) else { return }
        printed = false
        saved = nil
    }

    mutating func batteryChanged(from before: Int, to now: Int) {
        batteryUsed = (batteryUsed ?? 0) + max(before - now, 0)
    }

    func verdict(hiding hidden: Set<String>) -> String {
        let hours = total / 3600
        if hours >= 10 { return "Please go outside." }
        if hours < 1 { return "Just browsing today?" }
        if Double(switches) / hours >= 60 { return "Goldfish discount applied." }
        if longestFocus >= 5400 { return "Did you remember to blink?" }
        if longestFocus < 900 { return "Focus was out of stock." }
        if topApps.first?.name == "Slack" && !hidden.contains("Slack") { return "Thanks for talking about work." }
        return "Thank you for your time. All of it."
    }

    static func duration(_ seconds: Double) -> String {
        let minutes = Int(seconds / 60)
        if minutes < 1 { return "<1m" }
        if minutes < 60 { return "\(minutes)m" }
        return "\(minutes / 60)h " + String(format: "%02dm", minutes % 60)
    }
}
