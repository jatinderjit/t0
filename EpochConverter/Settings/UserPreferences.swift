import Foundation
import Carbon

final class UserPreferences: ObservableObject {
    static let shared = UserPreferences()

    @Published var hotKeyCode: Int {
        didSet { UserDefaults.standard.set(hotKeyCode, forKey: "hotKeyCode") }
    }
    @Published var hotKeyModifiers: Int {
        didSet { UserDefaults.standard.set(hotKeyModifiers, forKey: "hotKeyModifiers") }
    }

    init() {
        let storedCode = UserDefaults.standard.integer(forKey: "hotKeyCode")
        hotKeyCode = storedCode == 0 ? kVK_ANSI_E : storedCode
        let storedMods = UserDefaults.standard.integer(forKey: "hotKeyModifiers")
        hotKeyModifiers = storedMods == 0 ? Int(cmdKey | shiftKey) : storedMods
    }
}
