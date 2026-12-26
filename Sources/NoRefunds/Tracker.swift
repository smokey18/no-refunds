import AppKit
import IOKit.ps
import IOKit.pwr_mgt

final class Tracker {
    private(set) var day: Day
    var onPrint: (Day, String?) -> Void = { _, _ in }
    private let store: Store
    private var current: String?
    private var streak = 0.0
    private var lastTick = ProcessInfo.processInfo.systemUptime
    private var ticks = 0
    private var battery = Tracker.batteryLevel()
    private let appNapBlocker = ProcessInfo.processInfo.beginActivity(
        options: .userInitiatedAllowingIdleSystemSleep, reason: "App Nap would slow the timer and lose time"
    )

    init(store: Store) {
        self.store = store
        day = store.load(Day.key(Date()))
    }

    func start() {
        printMissedReceipt()
        noticeApp()
        Task { [weak self] in
            let switches = NSWorkspace.shared.notificationCenter
                .notifications(named: NSWorkspace.didActivateApplicationNotification)
                .map { _ in }
            for await _ in switches { self?.noticeApp() }
        }
        Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(5))
                self?.tick()
            }
        }
    }

    private var frontApp: String? {
        guard let app = NSWorkspace.shared.frontmostApplication, app.activationPolicy == .regular,
              app.bundleIdentifier != Bundle.main.bundleIdentifier, !isLocked
        else { return nil }
        return app.localizedName
    }

    private var isLocked: Bool {
        let app = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        return ["com.apple.loginwindow", "com.apple.ScreenSaver.Engine"].contains(app)
    }

    private func noticeApp() {
        guard let app = frontApp else { return }
        rollOver()
        guard app != current else { return }
        day.opened(app, isSwitch: current != nil)
        current = app
        streak = 0
    }

    private func rollOver() {
        let today = Day.key(Date())
        guard today != day.date else { return }
        let finished = day
        day = store.load(today)
        current = nil
        streak = 0
        if finished.isWorthPrinting { printReceipt(finished) } else { store.save(finished) }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        let elapsed = min(now - lastTick, 10)
        lastTick = now
        ticks += 1
        let isMinuteMark = ticks % 12 == 0

        if frontApp != nil && !isAway { noticeApp() }
        countPower(elapsed: elapsed, isMinuteMark: isMinuteMark)

        if let app = frontApp, !isAway {
            streak += elapsed
            day.used(app, seconds: elapsed, streak: streak)
        } else {
            streak = 0
        }

        guard isDue else { return }
        if !isAway && !isLocked {
            day.printed = true
            printReceipt(day)
        } else if isMinuteMark && Settings.autoSave && day.saved != true && ShareCard.save(day) {
            day.saved = true
            save()
        }
    }

    private func countPower(elapsed: Double, isMinuteMark: Bool) {
        guard day.date == Day.key(Date()) else { return }
        if CGDisplayIsAsleep(CGMainDisplayID()) == 0 { day.screenOn = (day.screenOn ?? 0) + elapsed }
        guard isMinuteMark else { return }
        let level = Self.batteryLevel()
        if let battery, let level { day.batteryChanged(from: battery, to: level) }
        battery = level
        save()
    }

    private static func batteryLevel() -> Int? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef]
        else { return nil }
        return sources
            .compactMap { IOPSGetPowerSourceDescription(info, $0)?.takeUnretainedValue() as? [String: Any] }
            .first { $0[kIOPSTypeKey] as? String == kIOPSInternalBatteryType }?[kIOPSCurrentCapacityKey] as? Int
    }

    private var isDue: Bool {
        day.isWorthPrinting && day.date == Day.key(Date()) && Day.isPrintTime(Date(), at: Settings.printMinutes)
    }

    func printTimeChanged() {
        day.printTimeChanged(to: Settings.printMinutes, now: Date())
        save()
    }

    func printMissedReceipt() {
        guard let date = store.pastDates(before: day.date).first else { return }
        let missed = store.load(date)
        if missed.isWorthPrinting { printReceipt(missed) }
    }

    private func printReceipt(_ finished: Day) {
        var receipt = finished
        receipt.printed = true
        store.save(receipt)
        let failed = Settings.autoSave && !ShareCard.save(receipt)
        onPrint(receipt, failed ? "Couldn't save this receipt. Choose another folder in Settings." : nil)
    }

    private var isAway: Bool {
        let anyInput = CGEventType(rawValue: ~0)!
        let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
        let limit = isVideoPlaying ? 3600.0 : 300.0
        return idle >= limit
    }

    private var isVideoPlaying: Bool {
        var status: Unmanaged<CFDictionary>?
        IOPMCopyAssertionsStatus(&status)
        let held = status?.takeRetainedValue() as? [String: Int]
        return (held?["PreventUserIdleDisplaySleep"] ?? 0) > 0
    }

    func save() { store.save(day) }
}
