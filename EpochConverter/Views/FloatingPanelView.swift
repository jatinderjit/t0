import SwiftUI

struct FloatingPanelView: View {
    let result: ConversionResult
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Epoch Converter")
                    .font(.headline)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            Divider()
            OutputRow(label: "UTC", value: result.utcString)
            OutputRow(label: "Local", value: result.localString)
            OutputRow(label: "Epoch s", value: String(format: "%.0f", result.epochSeconds))
            OutputRow(label: "Epoch ms", value: String(format: "%.0f", result.epochMilliseconds))
        }
        .padding(16)
        .frame(width: 360)
    }
}
