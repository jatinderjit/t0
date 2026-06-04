import ServiceManagement
import SwiftUI

final class LoginItemSettings: ObservableObject {
    @Published private(set) var isStartAtLoginEnabled = false
    @Published private(set) var statusMessage: String?

    init() {
        refresh()
    }

    func refresh() {
        let status = SMAppService.mainApp.status
        isStartAtLoginEnabled = status == .enabled || status == .requiresApproval
        statusMessage = Self.message(for: status)
    }

    func setStartAtLoginEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refresh()
        } catch {
            refresh()
            statusMessage = error.localizedDescription
        }
    }

    private static func message(for status: SMAppService.Status) -> String? {
        switch status {
        case .requiresApproval:
            return "Allow T0 in System Settings to start automatically."
        case .notFound:
            return "Start at login is unavailable for this build."
        case .enabled, .notRegistered:
            return nil
        @unknown default:
            return nil
        }
    }
}

struct SettingsView: View {
    @ObservedObject private var prefs = UserPreferences.shared
    @StateObject private var loginItemSettings = LoginItemSettings()

    var body: some View {
        Form {
            Section {
                LabeledContent("Global Hotkey") {
                    HotKeyRecorderView(prefs: prefs)
                        .frame(width: 180, height: 26)
                }
            } footer: {
                Text("Click the shortcut field, then press a new key combination.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle(
                    "Start at Login",
                    isOn: Binding(
                        get: { loginItemSettings.isStartAtLoginEnabled },
                        set: { loginItemSettings.setStartAtLoginEnabled($0) }
                    )
                )
            } footer: {
                if let statusMessage = loginItemSettings.statusMessage {
                    Text(statusMessage)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 360, height: 180)
        .onAppear {
            loginItemSettings.refresh()
        }
    }
}
