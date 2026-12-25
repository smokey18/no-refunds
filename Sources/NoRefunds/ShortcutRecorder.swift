import SwiftUI

struct ShortcutRecorder: View {
    @State private var shortcut = Settings.shortcut
    @State private var monitor: Any?
    @State private var taken = false

    var body: some View {
        LabeledContent("Shortcut") {
            if taken { Text("Already in use").foregroundStyle(.red) }
            Button(monitor == nil ? shortcut.label : "Press keys") { monitor == nil ? record() : stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in
            if monitor != nil { stop() }
        }
    }

    private func record() {
        taken = false
        Hotkey.unregister()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 {
                stop()
            } else if let pressed = Shortcut(event) {
                taken = !Hotkey.register(pressed)
                if !taken {
                    shortcut = pressed
                    Settings.shortcut = pressed
                }
                stop()
            }
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        Hotkey.register(shortcut)
    }
}
