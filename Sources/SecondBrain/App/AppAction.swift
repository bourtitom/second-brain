import Foundation

enum AppAction {
    case capture
    case history
}

enum AppLifecycleEvent {
    case launch
    case reopen
}

@MainActor
protocol AppActionHandling: AnyObject {
    func hideHistory()
    func showCapture()
    func showHistory()
}

enum AppActionRouter {
    @MainActor
    static func perform(_ action: AppAction, on handler: AppActionHandling) {
        switch action {
        case .capture:
            handler.hideHistory()
            handler.showCapture()
        case .history:
            handler.showHistory()
        }
    }
}

enum AppLifecycleRouter {
    @MainActor
    static func handle(_ event: AppLifecycleEvent, on handler: AppActionHandling) {
        switch event {
        case .launch, .reopen:
            AppActionRouter.perform(.history, on: handler)
        }
    }
}
