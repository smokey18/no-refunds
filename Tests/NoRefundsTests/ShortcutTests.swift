import AppKit
import Testing
@testable import NoRefunds

struct ShortcutTests {
    private func press(_ flags: NSEvent.ModifierFlags) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
            characters: "r", charactersIgnoringModifiers: "r", isARepeat: false, keyCode: 15
        ))
    }

    @Test func `the usual shortcut reads as control shift R`() {
        #expect(Shortcut().label == "⌃⇧R")
    }

    @Test func `keys that would block normal typing are refused`() throws {
        #expect(try Shortcut(press([])) == nil)
        #expect(try Shortcut(press(.shift)) == nil)
        #expect(try Shortcut(press([.control, .shift])) == Shortcut())
    }
}
