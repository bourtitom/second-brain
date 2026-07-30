import AppKit
import SwiftUI

@main
struct SecondBrainApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("Second Brain", systemImage: "brain.head.profile") {
            MenuBarContent(coordinator: appDelegate.coordinator)
        }
        .menuBarExtraStyle(.menu)
    }
}

private struct MenuBarContent: View {
    @ObservedObject var coordinator: AppCoordinator

    var body: some View {
        Button("Nouvelle capture  ⌃Espace") {
            coordinator.perform(.capture)
        }
        .keyboardShortcut(" ", modifiers: .control)

        Button("Ouvrir l’historique  ⇧⌘H") {
            coordinator.perform(.history)
        }
        .keyboardShortcut("h", modifiers: [.command, .shift])

        if let error = coordinator.hotKeyError {
            Divider()
            Text(error)
        }

        Divider()
        Button("Quitter Second Brain") { NSApp.terminate(nil) }
            .keyboardShortcut("q", modifiers: .command)
    }
}
