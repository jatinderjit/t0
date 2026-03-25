import SwiftUI

struct LiveClockView: View {
    @State private var now: Date = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let seconds = Int64(now.timeIntervalSince1970)
        let milliseconds = Int64(now.timeIntervalSince1970 * 1000)

        VStack(spacing: 4) {
            Text("Current Epoch")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(seconds)")
                        .font(.system(.title2, design: .monospaced).bold())
                    Text("\(milliseconds) ms")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(spacing: 4) {
                    CopyButton(value: "\(seconds)")
                    CopyButton(value: "\(milliseconds)")
                }
            }
        }
        .padding(.horizontal, 4)
        .onReceive(timer) { date in now = date }
    }
}
