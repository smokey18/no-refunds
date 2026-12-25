import Foundation

enum Settings {
    static let usualPrintMinutes = 18 * 60
    static let usualAppLimit = 5

    static var printMinutes: Int { UserDefaults.standard.integer(forKey: "printMinutes") }
    static var appLimit: Int { UserDefaults.standard.integer(forKey: "appLimit") }
    static var autoSave: Bool { UserDefaults.standard.bool(forKey: "autoSave") }
    static var saveFolder: String { UserDefaults.standard.string(forKey: "saveFolder") ?? "" }
    static var saveAsPDF: Bool { UserDefaults.standard.bool(forKey: "saveAsPDF") }

    static var hiddenApps: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "hiddenApps") ?? []) }
        set { UserDefaults.standard.set(newValue.sorted(), forKey: "hiddenApps") }
    }

    static var shortcut: Shortcut {
        get {
            UserDefaults.standard.data(forKey: "shortcut").flatMap { try? JSONDecoder().decode(Shortcut.self, from: $0) } ?? Shortcut()
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "shortcut") }
    }

    static var showInMenuBar: Bool { UserDefaults.standard.bool(forKey: "showInMenuBar") }

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            "printMinutes": usualPrintMinutes, "appLimit": usualAppLimit, "showInMenuBar": true,
        ])
    }
}
