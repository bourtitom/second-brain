import Carbon
import Foundation

final class GlobalHotKeyController {
    private static let signature: OSType = 0x5342524E // SBRN
    private static let captureID: UInt32 = 1
    private static let historyID: UInt32 = 2

    private var hotKeys: [EventHotKeyRef?] = []
    private var eventHandler: EventHandlerRef?
    private let handler: (AppAction) -> Void

    init(handler: @escaping (AppAction) -> Void) {
        self.handler = handler
    }

    deinit {
        invalidate()
    }

    func invalidate() {
        hotKeys.compactMap { $0 }.forEach { UnregisterEventHotKey($0) }
        hotKeys.removeAll()
        if let eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
    }

    func register() throws {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard let event, let userData else { return OSStatus(eventNotHandledErr) }
                var hotKeyID = EventHotKeyID()
                let result = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                guard result == noErr,
                      hotKeyID.signature == GlobalHotKeyController.signature,
                      let action = GlobalHotKeyController.action(for: hotKeyID.id) else {
                    return OSStatus(eventNotHandledErr)
                }
                let controller = Unmanaged<GlobalHotKeyController>
                    .fromOpaque(userData)
                    .takeUnretainedValue()
                controller.handler(action)
                return noErr
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
        guard status == noErr else { throw HotKeyError.registrationFailed(status) }

        try register(id: Self.captureID, keyCode: UInt32(kVK_Space), modifiers: UInt32(controlKey))
        try register(
            id: Self.historyID,
            keyCode: UInt32(kVK_ANSI_H),
            modifiers: UInt32(cmdKey | shiftKey)
        )
    }

    private static func action(for id: UInt32) -> AppAction? {
        switch id {
        case captureID: .capture
        case historyID: .history
        default: nil
        }
    }

    private func register(id: UInt32, keyCode: UInt32, modifiers: UInt32) throws {
        var reference: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: Self.signature, id: id)
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &reference
        )
        guard status == noErr else { throw HotKeyError.registrationFailed(status) }
        hotKeys.append(reference)
    }
}

enum HotKeyError: LocalizedError {
    case registrationFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .registrationFailed(let status):
            "Impossible d’enregistrer le raccourci global (code \(status))."
        }
    }
}
