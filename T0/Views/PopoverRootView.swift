import SwiftUI

struct PopoverRootView: View {
    @StateObject private var vm = ConversionViewModel()

    var body: some View {
        VStack(spacing: 0) {
            LiveClockView()
                .padding(12)

            Divider()

            ConverterFormView(vm: vm)
                .padding(12)

            Divider()


            // Toolbar row
            HStack {
                Button("Now") {
                    vm.setNow()
                }
                .buttonStyle(.plain)
                .foregroundColor(.accentColor)
                Spacer()
                if #available(macOS 14.0, *) {
                    SettingsLink {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.plain)
                    .help("Settings")
                } else {
                    Button(action: { NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil) }) {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.plain)
                    .help("Settings")
                }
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
        .onAppear {
            if vm.inputText.isEmpty,
               let str = ClipboardReader.readString(),
               case .success = ConversionEngine.parse(str) {
                vm.inputText = str
                vm.parse()
            }
        }
    }
}
