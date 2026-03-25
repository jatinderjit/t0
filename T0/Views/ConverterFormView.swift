import SwiftUI

@MainActor
final class ConversionViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var result: ConversionResult? = nil
    @Published var errorMessage: String? = nil

    func parse() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            result = nil
            errorMessage = nil
            return
        }
        switch ConversionEngine.parse(inputText) {
        case .success(let r):
            result = r
            errorMessage = nil
        case .failure(let err):
            result = nil
            errorMessage = err.message
        }
    }

    func setNow() {
        inputText = ""
        result = nil
        errorMessage = nil
    }

    func loadFromClipboard() {
        if let str = ClipboardReader.readString() {
            inputText = str
            parse()
        }
    }
}

struct ConverterFormView: View {
    @ObservedObject var vm: ConversionViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Epoch or ISO 8601\u{2026}", text: $vm.inputText)
                .font(.system(.body, design: .monospaced))
                .textFieldStyle(.roundedBorder)
                .onChange(of: vm.inputText) { _ in vm.parse() }

            if let error = vm.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            if let r = vm.result {
                Divider()
                VStack(spacing: 2) {
                    OutputRow(label: "UTC", value: r.utcString)
                    OutputRow(label: "Local", value: r.localString)
                    OutputRow(label: "Epoch s", value: String(format: "%.0f", r.epochSeconds))
                    OutputRow(label: "Epoch ms", value: String(format: "%.0f", r.epochMilliseconds))
                }
            }
        }
    }
}
