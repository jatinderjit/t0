import SwiftUI

struct FloatingPanelErrorView: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("T0")
                    .font(.headline)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            Divider()
            Label(message, systemImage: "exclamationmark.triangle")
                .foregroundColor(.secondary)
                .font(.callout)
        }
        .padding(16)
        .frame(width: 360)
    }
}

struct FloatingPanelView: View {
    @ObservedObject var vm: ConversionViewModel
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("T0")
                    .font(.headline)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            Divider()
            ConverterFormView(vm: vm)
            Spacer()
        }
        .padding(16)
        .frame(width: 360)
    }
}
