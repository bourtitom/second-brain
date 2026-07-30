import AppKit
import Carbon
import SwiftData
import SwiftUI

@MainActor
final class AppCoordinator: NSObject, ObservableObject, NSWindowDelegate, AppActionHandling {
    let container: ModelContainer
    let historyState = HistoryState()

    @Published private(set) var hotKeyError: String?

    private var capturePanel: NSPanel?
    private var historyWindow: NSWindow?
    private var hotKeyController: GlobalHotKeyController?
    private var localKeyMonitor: Any?
    private var isStarted = false

    init(container: ModelContainer) {
        self.container = container
        super.init()
    }

    deinit {
        if let localKeyMonitor { NSEvent.removeMonitor(localKeyMonitor) }
    }

    func start() {
        guard !isStarted else { return }
        isStarted = true

        let controller = GlobalHotKeyController { [weak self] action in
            DispatchQueue.main.async {
                self?.perform(action)
            }
        }
        do {
            try controller.register()
            hotKeyController = controller
        } catch {
            hotKeyError = error.localizedDescription
        }

        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleLocalKey(event) ?? event
        }
    }

    func stop() {
        guard isStarted else { return }
        isStarted = false

        if let localKeyMonitor {
            NSEvent.removeMonitor(localKeyMonitor)
            self.localKeyMonitor = nil
        }
        hotKeyController?.invalidate()
        hotKeyController = nil
    }

    func perform(_ action: AppAction) {
        AppActionRouter.perform(action, on: self)
    }

    func hideHistory() {
        historyWindow?.orderOut(nil)
    }

    func showCapture() {
        if let capturePanel {
            activate(capturePanel)
            if let textView = firstTextView(in: capturePanel.contentView) {
                capturePanel.makeFirstResponder(textView)
            }
            return
        }

        let view = CaptureView(close: { [weak self] in self?.closeCapture() })
        .modelContainer(container)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 540, height: 224),
            styleMask: [.titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.delegate = self
        panel.contentViewController = NSHostingController(rootView: view)
        panel.center()
        capturePanel = panel
        activate(panel)
    }

    func closeCapture() {
        guard let panel = capturePanel else { return }
        capturePanel = nil
        panel.orderOut(nil)
        panel.contentViewController = nil
        panel.close()
    }

    func showHistory() {
        if let historyWindow {
            historyWindow.deminiaturize(nil)
            activate(historyWindow)
            return
        }

        let view = HistoryView(state: historyState).modelContainer(container)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 980, height: 650),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Second Brain — Historique"
        window.setFrameAutosaveName("HistoryWindow")
        window.delegate = self
        window.contentViewController = NSHostingController(rootView: view)
        window.center()
        historyWindow = window
        activate(window)
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else { return }
        if window === capturePanel {
            capturePanel = nil
        } else if window === historyWindow {
            historyWindow = nil
        }
    }

    private func activate(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func handleLocalKey(_ event: NSEvent) -> NSEvent? {
        guard event.window === historyWindow else { return event }
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        if modifiers == .command {
            if event.keyCode == UInt16(kVK_LeftArrow) {
                historyState.move(by: -1)
                return nil
            }
            if event.keyCode == UInt16(kVK_RightArrow) {
                historyState.move(by: 1)
                return nil
            }
        }

        guard modifiers.isEmpty,
              !isEditingText(in: historyWindow),
              let character = event.charactersIgnoringModifiers?.lowercased() else {
            return event
        }
        if character == "q" {
            historyState.move(by: -1)
            return nil
        }
        if character == "e" {
            historyState.move(by: 1)
            return nil
        }
        return event
    }

    private func isEditingText(in window: NSWindow?) -> Bool {
        guard let responder = window?.firstResponder else { return false }
        return responder is NSTextView || responder is NSTextField
    }

    private func firstTextView(in view: NSView?) -> NSTextView? {
        guard let view else { return nil }
        if let textView = view as? NSTextView { return textView }
        return view.subviews.lazy.compactMap(firstTextView(in:)).first
    }
}
