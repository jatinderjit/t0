import SwiftUI
import AppKit

struct LiveClockView: View {
    @State private var now: Date = Date()
    @State private var copiedSeconds = false
    @State private var copiedMilliseconds = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let seconds = Int64(now.timeIntervalSince1970)
        let milliseconds = Int64(now.timeIntervalSince1970 * 1000)

        VStack(spacing: 4) {
            Text("Current Epoch")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Button {
                        copySeconds("\(seconds)")
                    } label: {
                        Text(copiedSeconds ? "Copied!" : "\(seconds)")
                            .font(.system(.title2, design: .monospaced).bold())
                            .foregroundColor(copiedSeconds ? .green : .primary)
                            .animation(.easeInOut(duration: 0.15), value: copiedSeconds)
                    }
                    .buttonStyle(.plain)
                    .help("Click to copy seconds")

                    Button {
                        copyMilliseconds("\(milliseconds)")
                    } label: {
                        Text(copiedMilliseconds ? "Copied!" : "\(milliseconds) ms")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(copiedMilliseconds ? .green : .secondary)
                            .animation(.easeInOut(duration: 0.15), value: copiedMilliseconds)
                    }
                    .buttonStyle(.plain)
                    .help("Click to copy milliseconds")
                }
                Spacer()
            }
        }
        .padding(.horizontal, 4)
        .onReceive(timer) { date in now = date }
    }

    private func copySeconds(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
        copiedSeconds = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedSeconds = false }
    }

    private func copyMilliseconds(_ value: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
        copiedMilliseconds = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedMilliseconds = false }
    }
}
