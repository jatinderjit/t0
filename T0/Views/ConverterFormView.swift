import SwiftUI

@MainActor
final class ConversionViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var result: ConversionResult? = nil
    @Published var errorMessage: String? = nil
    @Published var offsetText: String = ""

    var adjustedResult: ConversionResult? {
        guard let r = result,
              let offset = DurationParser.parse(offsetText),
              offset != 0 else { return nil }
        let date = Date(timeIntervalSince1970: r.epochSeconds + offset)
        return ConversionEngine.dateToResult(date, inputKind: r.inputKind)
    }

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
        offsetText = ""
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

                HStack {
                    Text("\u{00b1}")
                        .foregroundColor(.secondary)
                        .frame(width: 70, alignment: .leading)
                    TextField("+1h, -30m, 2d\u{2026}", text: $vm.offsetText)
                        .font(.system(.body, design: .monospaced))
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.vertical, 2)

                if let adjusted = vm.adjustedResult {
                    Divider()
                    VStack(spacing: 2) {
                        OutputRow(label: "UTC", value: adjusted.utcString)
                        OutputRow(label: "Local", value: adjusted.localString)
                        OutputRow(label: "Epoch s", value: String(format: "%.0f", adjusted.epochSeconds))
                        OutputRow(label: "Epoch ms", value: String(format: "%.0f", adjusted.epochMilliseconds))
                    }
                }
            }
        }
    }
}
