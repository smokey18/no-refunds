import AppKit
import SwiftUI

@main final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let store = Store()
    private lazy var tracker = Tracker(store: store)
    private let menu = NSMenu()
    private var statusItem: NSStatusItem!
    private var panel: ReceiptPanel?
    private var settingsWindow: NSWindow?

    static func main() {
        let delegate = App()
        NSApplication.shared.delegate = delegate
        Settings.registerDefaults()
        withExtendedLifetime(delegate) { NSApplication.shared.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = mainMenu()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = .tiredReceipt
        statusItem.isVisible = Settings.showInMenuBar
        menu.delegate = self
        statusItem.menu = menu
        tracker.onPrint = { [weak self] in self?.show($0, problem: $1) }
        tracker.start()
        Hotkey.start { [weak self] in self?.toggleReceipt() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openSettings()
        return false
    }

    private func mainMenu() -> NSMenu {
        let appMenu = NSMenu()
        add("Settings…", #selector(openSettings), to: appMenu).keyEquivalent = ","
        appMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose), keyEquivalent: "w")
        appMenu.addItem(.separator())
        add("Quit \(appName)", #selector(quit), to: appMenu).keyEquivalent = "q"
        let appItem = NSMenuItem()
        appItem.submenu = appMenu
        let main = NSMenu()
        main.addItem(appItem)
        return main
    }

    func applicationWillTerminate(_ notification: Notification) { tracker.save() }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let today = add("Today's receipt", #selector(printToday), to: menu)
        today.keyEquivalent = Settings.shortcut.key
        today.keyEquivalentModifierMask = Settings.shortcut.flags

        let past = NSMenu()
        for date in store.pastDates(before: tracker.day.date).prefix(14) {
            add(Day(date: date).title, #selector(printPast), to: past).representedObject = date
        }
        if past.items.isEmpty { past.addItem(withTitle: "No past receipts yet", action: nil, keyEquivalent: "") }
        addSubmenu("Past receipts", past)

        menu.addItem(.separator())
        add("Settings…", #selector(openSettings), to: menu)
        add("Quit \(appName)", #selector(quit), to: menu)
    }

    @discardableResult
    private func add(_ title: String, _ action: Selector, to menu: NSMenu) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func addSubmenu(_ title: String, _ submenu: NSMenu) {
        menu.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = submenu
    }

    private func toggleReceipt() {
        if let panel, panel.isVisible { panel.close() } else { printToday() }
    }

    @objc private func printToday() {
        show(tracker.day)
        panel?.makeKey()
    }

    @objc private func printPast(_ item: NSMenuItem) {
        guard let date = item.representedObject as? String else { return }
        show(store.load(date))
        panel?.makeKey()
    }

    private var knownApps: Set<String> {
        let open = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0.bundleIdentifier != Bundle.main.bundleIdentifier }
        return store.recentApps(today: tracker.day).union(open.compactMap(\.localizedName))
    }

    @objc private func openSettings() {
        if let settingsWindow, settingsWindow.isVisible {
            NSApp.activate(ignoringOtherApps: true)
            settingsWindow.makeKeyAndOrderFront(nil)
            return
        }
        let window = SettingsWindow(contentViewController: NSHostingController(rootView: SettingsView(
            knownApps: knownApps,
            onMenuBarChange: { [weak self] in self?.statusItem.isVisible = Settings.showInMenuBar },
            onPrintTimeChange: { [weak self] in self?.tracker.printTimeChanged() }
        )))
        window.title = "\(appName) Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        window.makeFirstResponder(nil)
        settingsWindow = window
    }

    @objc private func quit() { NSApp.terminate(nil) }

    private func show(_ day: Day, problem: String? = nil) {
        panel?.close()
        guard let screen = NSScreen.main else { return }
        let panel = ReceiptPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false
        )
        let height = NSHostingView(rootView: ReceiptView(day: day)).fittingSize.height
        let view = NSHostingView(rootView: PrintedReceipt(day: day, height: height, problem: problem) { [weak panel] in
            panel?.close()
        })
        let size = view.fittingSize
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.visibleFrame.maxY - size.height)
        panel.isReleasedWhenClosed = false
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = view
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
        panel.orderFrontRegardless()
        self.panel = panel
    }
}
