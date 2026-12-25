import Carbon

enum Shortcut {
    private static var action: () -> Void = {}

    static func register(_ action: @escaping () -> Void) {
        self.action = action
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            MainActor.assumeIsolated { Shortcut.action() }
            return noErr
        }, 1, &pressed, nil, nil)
        var key: EventHotKeyRef?
        let status = RegisterEventHotKey(
            UInt32(kVK_ANSI_R), UInt32(controlKey | optionKey | cmdKey), EventHotKeyID(signature: 0x4E52_4644, id: 1),
            GetApplicationEventTarget(), 0, &key
        )
        if status != noErr { log.error("Could not register the keyboard shortcut: \(status)") }
    }
}
