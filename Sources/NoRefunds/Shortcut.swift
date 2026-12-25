import AppKit
import Carbon

struct Shortcut: Codable, Equatable {
    var key = "r"
    var code = kVK_ANSI_R
    var modifiers = NSEvent.ModifierFlags([.control, .shift]).rawValue

    var flags: NSEvent.ModifierFlags { NSEvent.ModifierFlags(rawValue: modifiers) }

    var label: String {
        let symbols: [(NSEvent.ModifierFlags, String)] = [(.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
        return symbols.filter { flags.contains($0.0) }.map(\.1).joined() + key.uppercased()
    }
}

extension Shortcut {
    init?(_ event: NSEvent) {
        let flags = event.modifierFlags.intersection([.control, .option, .shift, .command])
        guard !flags.isDisjoint(with: [.control, .option, .command]),
              let key = event.characters(byApplyingModifiers: []), key.count == 1,
              key.rangeOfCharacter(from: .alphanumerics.union(.punctuationCharacters).union(.symbols)) != nil
        else { return nil }
        self.init(key: key, code: Int(event.keyCode), modifiers: flags.rawValue)
    }
}

enum Hotkey {
    private static var action: () -> Void = {}
    private static var registered: EventHotKeyRef?

    static func start(_ action: @escaping () -> Void) {
        self.action = action
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            MainActor.assumeIsolated { Hotkey.action() }
            return noErr
        }, 1, &pressed, nil, nil)
        register(Settings.shortcut)
    }

    @discardableResult
    static func register(_ shortcut: Shortcut) -> Bool {
        unregister()
        let keys: [(NSEvent.ModifierFlags, Int)] = [(.control, controlKey), (.option, optionKey), (.shift, shiftKey), (.command, cmdKey)]
        let modifiers = keys.filter { shortcut.flags.contains($0.0) }.reduce(0) { $0 | $1.1 }
        let status = RegisterEventHotKey(
            UInt32(shortcut.code), UInt32(modifiers), EventHotKeyID(signature: 0x4E52_4644, id: 1),
            GetApplicationEventTarget(), 0, &registered
        )
        if status != noErr { log.error("Could not register the keyboard shortcut: \(status)") }
        return status == noErr
    }

    static func unregister() {
        if let registered { UnregisterEventHotKey(registered) }
        registered = nil
    }
}
