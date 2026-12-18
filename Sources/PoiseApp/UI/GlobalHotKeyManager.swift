import Carbon
import Foundation

public enum GlobalHotKeyAction: UInt32, CaseIterable, Sendable {
    case toggleListening = 1
    case toggleHUDVisibility = 2
    case triggerCueNow = 3
    case triggerFollowUp = 4
    case cycleRoundMode = 5
    case toggleCompactMode = 6
    case nudgeLeft = 7
    case nudgeRight = 8
    case clearSession = 9
    case scrollAnswerUp = 10
    case scrollAnswerDown = 11
}

@MainActor
public final class GlobalHotKeyManager {
    private var hotKeyRefs: [EventHotKeyRef] = []
    private var eventHandler: EventHandlerRef?
    private var onAction: ((GlobalHotKeyAction) -> Void)?

    public init() {}

    public func registerDefaults(onAction: @escaping (GlobalHotKeyAction) -> Void) {
        unregisterAll()
        self.onAction = onAction

        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData -> OSStatus in
                guard let userData, let event else { return noErr }
                var hotKeyID = EventHotKeyID()
                let status = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                if status == noErr, let action = GlobalHotKeyAction(rawValue: hotKeyID.id) {
                    let manager = Unmanaged<GlobalHotKeyManager>.fromOpaque(userData).takeUnretainedValue()
                    Task { @MainActor in
                        manager.onAction?(action)
                    }
                }
                return noErr
            },
            1,
            &eventSpec,
            selfPtr,
            &eventHandler
        )

        // Control+Option: almost no apps use it, so Poise doesn't steal their shortcuts.
        // (VoiceOver uses Control+Option as its own modifier when it is on.)
        let mods = UInt32(controlKey | optionKey)
        register(keyCode: UInt32(kVK_Space), modifiers: mods, action: .toggleListening)
        register(keyCode: UInt32(kVK_ANSI_H), modifiers: mods, action: .toggleHUDVisibility)
        register(keyCode: UInt32(kVK_Return), modifiers: mods, action: .triggerCueNow)
        register(keyCode: UInt32(kVK_ANSI_D), modifiers: mods, action: .triggerFollowUp)
        register(keyCode: UInt32(kVK_ANSI_M), modifiers: mods, action: .cycleRoundMode)
        register(keyCode: UInt32(kVK_ANSI_C), modifiers: mods, action: .toggleCompactMode)
        register(keyCode: UInt32(kVK_LeftArrow), modifiers: mods, action: .nudgeLeft)
        register(keyCode: UInt32(kVK_RightArrow), modifiers: mods, action: .nudgeRight)
        register(keyCode: UInt32(kVK_ANSI_K), modifiers: mods, action: .clearSession)
        register(keyCode: UInt32(kVK_UpArrow), modifiers: mods, action: .scrollAnswerUp)
        register(keyCode: UInt32(kVK_DownArrow), modifiers: mods, action: .scrollAnswerDown)
    }

    private func register(keyCode: UInt32, modifiers: UInt32, action: GlobalHotKeyAction) {
        let hotKeyID = EventHotKeyID(signature: OSType(0x504F4953), id: action.rawValue) // "POIS"
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &ref)
        if status == noErr, let ref {
            hotKeyRefs.append(ref)
        }
    }

    public func unregisterAll() {
        for ref in hotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
        if let handler = eventHandler {
            RemoveEventHandler(handler)
            eventHandler = nil
        }
    }
}
