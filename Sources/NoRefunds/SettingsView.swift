import ServiceManagement
import SwiftUI

struct SettingsView: View {
    let knownApps: Set<String>
    let onMenuBarChange: () -> Void
    let onPrintTimeChange: () -> Void
    @AppStorage("showInMenuBar") private var showInMenuBar = true
    @State private var hidden = Settings.hiddenApps
    @AppStorage("printMinutes") private var printMinutes = Settings.usualPrintMinutes
    @AppStorage("appLimit") private var appLimit = Settings.usualAppLimit
    @AppStorage("autoSave") private var autoSave = false
    @AppStorage("saveFolder") private var saveFolder = ""
    @AppStorage("saveAsPDF") private var saveAsPDF = false
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginProblem = ""

    var body: some View {
        Form {
            Section {
                Toggle("Open at login", isOn: Binding(get: { opensAtLogin }, set: setLogin))
                if !loginProblem.isEmpty { Text(loginProblem).foregroundStyle(.red) }
                Toggle("Show in menu bar", isOn: $showInMenuBar)
                    .onChange(of: showInMenuBar) { onMenuBarChange() }
            } footer: {
                if !showInMenuBar { hint("Open \(appName) from Spotlight to get back here.") }
            }
            Section {
                DatePicker("Show receipt at", selection: printTime, displayedComponents: .hourAndMinute)
                    .onChange(of: printMinutes) { onPrintTimeChange() }
                ShortcutRecorder()
            }
            Section {
                Toggle("Auto-save receipts", isOn: Binding(get: { autoSave }, set: setAutoSave))
                if autoSave {
                    LabeledContent("Folder") {
                        Text(URL(filePath: saveFolder).lastPathComponent).help(saveFolder)
                        Button("Change") { chooseFolder() }
                    }
                    Picker("Format", selection: $saveAsPDF) {
                        Text("Image").tag(false)
                        Text("PDF").tag(true)
                    }
                }
            }
            Section {
                Picker("Apps on receipt", selection: $appLimit) {
                    ForEach([3, 5, 10], id: \.self) { Text("Top \($0)") }
                }
                LabeledContent("Hide apps") {
                    Menu("Choose") {
                        ForEach(knownApps.subtracting(hidden).sorted(), id: \.self) { app in
                            Button(app) { setHidden(hidden.union([app])) }
                        }
                    }
                    .fixedSize()
                }
                ForEach(hidden.sorted(), id: \.self) { app in
                    LabeledContent(app) {
                        Button("Show again") { setHidden(hidden.subtracting([app])) }
                    }
                }
            } footer: {
                hint("Choose apps to keep off your receipt. Their time still counts.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize()
    }

    private func setHidden(_ apps: Set<String>) {
        hidden = apps
        Settings.hiddenApps = apps
    }

    private func hint(_ text: String) -> some View {
        Text(text).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
    }

    private var printTime: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: printMinutes / 60, minute: printMinutes % 60, second: 0, of: Date()) ?? Date()
        } set: {
            printMinutes = Day.minutes($0)
        }
    }

    private func setLogin(_ on: Bool) {
        loginProblem = ""
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginProblem = "Move \(appName) to your Applications folder, then try again."
        }
        let status = SMAppService.mainApp.status
        opensAtLogin = status == .enabled
        if on && status == .requiresApproval {
            loginProblem = "Turn on \(appName) in System Settings, under Login Items."
        }
    }

    private func setAutoSave(_ on: Bool) {
        if on && saveFolder.isEmpty { chooseFolder() }
        autoSave = on && !saveFolder.isEmpty
    }

    private func chooseFolder() {
        let picker = NSOpenPanel()
        picker.canChooseFiles = false
        picker.canChooseDirectories = true
        picker.canCreateDirectories = true
        picker.prompt = "Save here"
        if picker.runModal() == .OK, let folder = picker.url { saveFolder = folder.path }
    }
}
