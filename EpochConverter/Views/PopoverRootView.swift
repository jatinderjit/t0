import SwiftUI

struct PopoverRootView: View {
    var body: some View {
        VStack(spacing: 0) {
            LiveClockView()
                .padding(12)

            Divider()

            ConverterFormView()
                .padding(12)

            Divider()

            // Toolbar row
            HStack {
                Button("Now") {
                    // TODO: wire to ConverterFormView vm
                }
                .buttonStyle(.plain)
                .foregroundColor(.accentColor)
                Spacer()
                Button(action: { NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil) }) {
                    Image(systemName: "gear")
                }
                .buttonStyle(.plain)
                .help("Settings")
                Button(action: { NSApp.terminate(nil) }) {
                    Image(systemName: "power")
                }
                .buttonStyle(.plain)
                .help("Quit")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .frame(width: 320)
    }
}
