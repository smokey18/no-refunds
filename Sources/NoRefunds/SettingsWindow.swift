import AppKit

final class SettingsWindow: NSWindow {
    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, let focused = firstResponder as? NSView,
           contentView?.hitTest(event.locationInWindow)?.isDescendant(of: focused) != true {
            makeFirstResponder(nil)
        }
        super.sendEvent(event)
    }
}
