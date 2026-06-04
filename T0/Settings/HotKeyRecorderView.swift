import AppKit
import Carbon
import SwiftUI

// MARK: - Helpers

private func carbonModifiers(from flags: NSEvent.ModifierFlags) -> Int {
    var carbon = 0
    if flags.contains(.command) { carbon |= Int(cmdKey) }
    if flags.contains(.shift)   { carbon |= Int(shiftKey) }
    if flags.contains(.option)  { carbon |= Int(optionKey) }
    if flags.contains(.control) { carbon |= Int(controlKey) }
    return carbon
}

func hotkeyDisplayString(keyCode: Int, carbonMods: Int) -> String {
    var s = ""
    if carbonMods & Int(controlKey) != 0 { s += "⌃" }
    if carbonMods & Int(optionKey)  != 0 { s += "⌥" }
    if carbonMods & Int(shiftKey)   != 0 { s += "⇧" }
    if carbonMods & Int(cmdKey)     != 0 { s += "⌘" }
    s += keyDisplayName(for: keyCode)
    return s
}

private func keyDisplayName(for keyCode: Int) -> String {
    switch keyCode {
    case kVK_ANSI_A: return "A"
    case kVK_ANSI_B: return "B"
    case kVK_ANSI_C: return "C"
    case kVK_ANSI_D: return "D"
    case kVK_ANSI_E: return "E"
    case kVK_ANSI_F: return "F"
    case kVK_ANSI_G: return "G"
    case kVK_ANSI_H: return "H"
    case kVK_ANSI_I: return "I"
    case kVK_ANSI_J: return "J"
    case kVK_ANSI_K: return "K"
    case kVK_ANSI_L: return "L"
    case kVK_ANSI_M: return "M"
    case kVK_ANSI_N: return "N"
    case kVK_ANSI_O: return "O"
    case kVK_ANSI_P: return "P"
    case kVK_ANSI_Q: return "Q"
    case kVK_ANSI_R: return "R"
    case kVK_ANSI_S: return "S"
    case kVK_ANSI_T: return "T"
    case kVK_ANSI_U: return "U"
    case kVK_ANSI_V: return "V"
    case kVK_ANSI_W: return "W"
    case kVK_ANSI_X: return "X"
    case kVK_ANSI_Y: return "Y"
    case kVK_ANSI_Z: return "Z"
    case kVK_ANSI_0: return "0"
    case kVK_ANSI_1: return "1"
    case kVK_ANSI_2: return "2"
    case kVK_ANSI_3: return "3"
    case kVK_ANSI_4: return "4"
    case kVK_ANSI_5: return "5"
    case kVK_ANSI_6: return "6"
    case kVK_ANSI_7: return "7"
    case kVK_ANSI_8: return "8"
    case kVK_ANSI_9: return "9"
    case kVK_Space:  return "Space"
    case kVK_Return: return "↩"
    case kVK_Tab:    return "⇥"
    case kVK_Delete: return "⌫"
    case kVK_F1:  return "F1"
    case kVK_F2:  return "F2"
    case kVK_F3:  return "F3"
    case kVK_F4:  return "F4"
    case kVK_F5:  return "F5"
    case kVK_F6:  return "F6"
    case kVK_F7:  return "F7"
    case kVK_F8:  return "F8"
    case kVK_F9:  return "F9"
    case kVK_F10: return "F10"
    case kVK_F11: return "F11"
    case kVK_F12: return "F12"
    default: return "(\(keyCode))"
    }
}

// MARK: - NSView

final class HotKeyRecorderNSView: NSView {
    var onRecord: ((Int, Int) -> Void)?
    var keyCode: Int = kVK_ANSI_E
    var carbonMods: Int = Int(cmdKey | shiftKey)

    private var isRecording = false

    override var acceptsFirstResponder: Bool { true }
    override var intrinsicContentSize: NSSize { NSSize(width: 180, height: 26) }

    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 5, yRadius: 5)
        (isRecording
            ? NSColor.controlAccentColor.withAlphaComponent(0.1)
            : NSColor.controlBackgroundColor
        ).setFill()
        path.fill()
        NSColor.separatorColor.setStroke()
        path.lineWidth = 1
        path.stroke()

        let text: String
        let color: NSColor
        if isRecording {
            text = "Type shortcut…"
            color = NSColor.placeholderTextColor
        } else {
            text = hotkeyDisplayString(keyCode: keyCode, carbonMods: carbonMods)
            color = NSColor.labelColor
        }

        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: color
        ]
        let size = text.size(withAttributes: attrs)
        let pt = NSPoint(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2
        )
        text.draw(at: pt, withAttributes: attrs)
    }

    override func mouseDown(with event: NSEvent) {
        isRecording = true
        needsDisplay = true
        window?.makeFirstResponder(self)
    }

    override func becomeFirstResponder() -> Bool {
        return super.becomeFirstResponder()
    }

    override func resignFirstResponder() -> Bool {
        isRecording = false
        needsDisplay = true
        return super.resignFirstResponder()
    }

    override func keyDown(with event: NSEvent) {
        guard isRecording else { return }

        if event.keyCode == UInt16(kVK_Escape) {
            window?.makeFirstResponder(nil)
            return
        }

        let relevantFlags = event.modifierFlags
            .intersection(.deviceIndependentFlagsMask)
            .subtracting([.capsLock, .numericPad, .function, .help])

        guard !relevantFlags.isEmpty else {
            NSSound.beep()
            return
        }

        keyCode = Int(event.keyCode)
        carbonMods = carbonModifiers(from: relevantFlags)
        onRecord?(keyCode, carbonMods)
        window?.makeFirstResponder(nil)
        needsDisplay = true
    }

    override func flagsChanged(with event: NSEvent) {
        if isRecording { needsDisplay = true }
    }
}

// MARK: - SwiftUI wrapper

struct HotKeyRecorderView: NSViewRepresentable {
    @ObservedObject var prefs: UserPreferences

    func makeNSView(context: Context) -> HotKeyRecorderNSView {
        let view = HotKeyRecorderNSView()
        view.keyCode = prefs.hotKeyCode
        view.carbonMods = prefs.hotKeyModifiers
        view.onRecord = { keyCode, mods in
            prefs.hotKeyCode = keyCode
            prefs.hotKeyModifiers = mods
        }
        return view
    }

    func updateNSView(_ nsView: HotKeyRecorderNSView, context: Context) {
        nsView.keyCode = prefs.hotKeyCode
        nsView.carbonMods = prefs.hotKeyModifiers
        nsView.needsDisplay = true
    }
}
