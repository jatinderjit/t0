import AppKit
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let hotKeyManager = HotKeyManager()
    private var prefsSubscription: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "clock.arrow.2.circlepath",
                                   accessibilityDescription: "Epoch Converter")
            button.image?.isTemplate = true
            button.action = #selector(togglePopover(_:))
            button.target = self
        }

        // Popover
        popover = NSPopover()
        popover.behavior = .transient
        let hostingController = NSHostingController(rootView: PopoverRootView())
        hostingController.sizingOptions = [.preferredContentSize]
        popover.contentViewController = hostingController

        // Hotkey
        let prefs = UserPreferences.shared
        hotKeyManager.onActivate = { [weak self] in
            DispatchQueue.main.async { self?.handleHotKey() }
        }
        hotKeyManager.register(
            keyCode: UInt32(prefs.hotKeyCode),
            modifiers: UInt32(prefs.hotKeyModifiers)
        )

        prefsSubscription = prefs.$hotKeyCode
            .combineLatest(prefs.$hotKeyModifiers)
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] code, mods in
                self?.hotKeyManager.register(keyCode: UInt32(code), modifiers: UInt32(mods))
            }
    }

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            guard let button = statusItem.button else { return }
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func handleHotKey() {
        guard let str = ClipboardReader.readString() else {
            FloatingPanelController.shared.presentError("Clipboard is empty")
            return
        }
        switch ConversionEngine.parse(str) {
        case .success(let result):
            FloatingPanelController.shared.present(with: result)
        case .failure(let err):
            FloatingPanelController.shared.presentError(err.message)
        }
    }
}
