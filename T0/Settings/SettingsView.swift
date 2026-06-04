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
        VStack(spacing: 0) {
            Form {
                Section {
                    HStack(alignment: .center) {
                        Text("Global Hotkey")
                        Spacer()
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

            Text("Version \(versionText)")
                .font(.footnote)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 12)
                .textSelection(.enabled)
        }
        .frame(width: 360, height: 270)
        .onAppear {
            loginItemSettings.refresh()
        }
    }

    private var versionText: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String

        switch (version, build) {
        case let (version?, build?) where !version.isEmpty && !build.isEmpty:
            return "\(version) (\(build))"
        case let (version?, _) where !version.isEmpty:
            return version
        case let (_, build?) where !build.isEmpty:
            return build
        default:
            return "Unknown"
        }
    }
}
