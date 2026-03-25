import SwiftUI

struct SettingsView: View {
    @ObservedObject private var prefs = UserPreferences.shared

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
        }
        .formStyle(.grouped)
        .frame(width: 360, height: 120)
    }
}
