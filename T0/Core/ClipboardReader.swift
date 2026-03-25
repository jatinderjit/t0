import AppKit

enum ClipboardReader {
    static func readString() -> String? {
        NSPasteboard.general.string(forType: .string)
    }
}
