import AppKit
import SwiftUI

final class FloatingPanelController: NSWindowController {
    static let shared = FloatingPanelController()
    private var eventMonitor: Any?

    private init() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 390),
            styleMask: [.titled, .nonactivatingPanel, .fullSizeContentView, .hudWindow],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        super.init(window: panel)
    }

    required init?(coder: NSCoder) { fatalError() }

    func present(initialText: String) {
        let vm = ConversionViewModel()
        vm.inputText = initialText
        vm.parse()
        let view = FloatingPanelView(vm: vm) { [weak self] in self?.dismiss() }
        window?.contentView = NSHostingView(rootView: view)
        window?.center()
        showWindow(nil)
        installEscapeMonitor()
    }

    private func installEscapeMonitor() {
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Escape
                self?.dismiss()
                return nil
            }
            return event
        }
    }

    func presentError(_ message: String) {
        let view = FloatingPanelErrorView(message: message) { [weak self] in self?.dismiss() }
        window?.contentView = NSHostingView(rootView: view)
        window?.center()
        showWindow(nil)
        installEscapeMonitor()
    }

    func dismiss() {
        window?.orderOut(nil)
        if let m = eventMonitor {
            NSEvent.removeMonitor(m)
            eventMonitor = nil
        }
    }
}
