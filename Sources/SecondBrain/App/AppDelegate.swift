import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    let coordinator: AppCoordinator

    override init() {
        do {
            coordinator = AppCoordinator(container: try PersistenceController.makeContainer())
        } catch {
            fatalError("Impossible d’initialiser le stockage SwiftData : \(error.localizedDescription)")
        }
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        coordinator.start()
        AppLifecycleRouter.handle(.launch, on: coordinator)
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        AppLifecycleRouter.handle(.reopen, on: coordinator)
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        coordinator.stop()
    }
}
