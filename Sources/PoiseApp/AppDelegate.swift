import AppKit
import PoiseCore
import SwiftUI

@MainActor
public final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = TeleprompterController()
    private let hotKeys = GlobalHotKeyManager()

    private var statusItem: NSStatusItem?
    private var hudPanel: HUDPanel?
    private var settingsWindow: NSWindow?
    private var profileWindow: NSWindow?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Question-type index: ~20 s the first time, then loaded from cache.
        DispatchQueue.global(qos: .utility).async {
            QuestionClassifier.shared.warmUp()
        }

        setupMenuBar()
        setupHUDPanel()
        setupHotKeys()

        controller.onTogglePanelVisibility = { [weak self] visible in
            guard let self, let panel = self.hudPanel else { return }
            if visible {
                panel.orderFrontRegardless()
            } else {
                panel.orderOut(nil)
            }
        }
        controller.onClickThroughChanged = { [weak self] clickThrough in
            self?.hudPanel?.ignoresMouseEvents = clickThrough
        }
        controller.onScreenSharingHiddenChanged = { [weak self] hidden in
            self?.applyWindowVisibilityPolicy(hidden: hidden)
        }
        controller.onOpenSettings = { [weak self] in
            self?.openSettingsWindow()
        }
        controller.onOpenProfileEditor = { [weak self] in
            self?.openProfileWindow()
        }
    }

    public func applicationWillTerminate(_ notification: Notification) {
        hotKeys.unregisterAll()
        controller.flushSessionsOnTerminate()
    }

    private func setupMenuBar() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            if let iconURL = Bundle.main.url(forResource: "MenuBarIconTemplate", withExtension: "png"),
               let image = NSImage(contentsOf: iconURL) {
                image.size = NSSize(width: 24, height: 16)
                image.isTemplate = true
                button.image = image
                button.toolTip = "Poise"
            } else {
                button.image = NSImage(systemSymbolName: "dot.scope", accessibilityDescription: "Poise")
                button.image?.isTemplate = true
            }
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Show / Hide Teleprompter (Ctrl+Option+H)", action: #selector(menuToggleHUD), keyEquivalent: "")
        menu.addItem(withTitle: "Start / Pause Call Listening (Ctrl+Option+Space)", action: #selector(menuToggleListen), keyEquivalent: "")
        menu.addItem(withTitle: "Generate Cue Now (Ctrl+Option+Return)", action: #selector(menuTriggerCue), keyEquivalent: "")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Reset Bar Position", action: #selector(menuSnapWebcam), keyEquivalent: "")
        menu.addItem(withTitle: "Toggle Click-Through Mode", action: #selector(menuToggleClickThrough), keyEquivalent: "")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Edit My Resume, Stories & Company Info...", action: #selector(menuOpenProfile), keyEquivalent: "")
        menu.addItem(withTitle: "Settings, API Keys & Permissions...", action: #selector(menuOpenSettings), keyEquivalent: ",")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Quit Poise", action: #selector(menuQuit), keyEquivalent: "q")

        for menuItem in menu.items where menuItem.action != nil {
            menuItem.target = self
        }
        item.menu = menu
        self.statusItem = item
    }

    private func setupHUDPanel() {
        let panel = HUDPanel(contentRect: NSRect(x: 0, y: 0, width: 400, height: 200))
        let rootView = TeleprompterHUDView(
            controller: controller,
            onSnapToWebcam: { [weak panel] in
                panel?.positionCenterTop(width: 400, height: 200)
            },
            onHideHUD: { [weak self] in
                self?.controller.toggleHUDVisibility()
            }
        )
        panel.contentView = NSHostingView(rootView: rootView)
        panel.ignoresMouseEvents = controller.settings.clickThrough
        panel.setScreenSharingHidden(controller.settings.hideFromScreenSharing)
        panel.restoreSavedFrameOrCenterDefault(width: 400, height: 200)
        panel.orderFrontRegardless()
        self.hudPanel = panel
    }

    private func setupHotKeys() {
        hotKeys.registerDefaults { [weak self] action in
            guard let self else { return }
            switch action {
            case .toggleListening:
                self.controller.toggleListening()
            case .toggleHUDVisibility:
                self.controller.toggleHUDVisibility()
            case .triggerCueNow:
                if !self.controller.isHUDVisible {
                    self.controller.toggleHUDVisibility()
                }
                self.controller.triggerCueNow()
            case .triggerFollowUp:
                if !self.controller.isHUDVisible {
                    self.controller.toggleHUDVisibility()
                }
                self.controller.triggerFollowUp()
            case .cycleRoundMode:
                self.controller.cycleRoundMode()
            case .toggleCompactMode:
                self.controller.toggleCompactMode()
            case .nudgeLeft:
                self.hudPanel?.nudgeHorizontally(by: -90)
            case .nudgeRight:
                self.hudPanel?.nudgeHorizontally(by: 90)
            case .clearSession:
                self.controller.clearSessionContext()
            case .scrollAnswerUp:
                self.controller.scrollAnswer(lines: -2)
            case .scrollAnswerDown:
                self.controller.scrollAnswer(lines: 2)
            }
        }
    }

    private func openSettingsWindow() {
        let hidden = controller.settings.hideFromScreenSharing
        if let existing = settingsWindow {
            applyCapturePolicy(to: existing, hidden: hidden)
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 820, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Poise Settings"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.toolbarStyle = .unified
        window.isReleasedWhenClosed = false
        window.contentMinSize = NSSize(width: 780, height: 560)
        window.center()
        window.contentView = NSHostingView(rootView: SettingsView(controller: controller))
        applyCapturePolicy(to: window, hidden: hidden)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.settingsWindow = window
    }

    private func openProfileWindow() {
        let hidden = controller.settings.hideFromScreenSharing
        if let existing = profileWindow {
            applyCapturePolicy(to: existing, hidden: hidden)
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 780, height: 660),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Poise · My PM Profile & Story Bank"
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.center()
        window.contentView = NSHostingView(rootView: ProfileEditorView(controller: controller))
        applyCapturePolicy(to: window, hidden: hidden)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.profileWindow = window
    }

    private func applyWindowVisibilityPolicy(hidden: Bool) {
        hudPanel?.setScreenSharingHidden(hidden)
        if let settingsWindow {
            applyCapturePolicy(to: settingsWindow, hidden: hidden)
        }
        if let profileWindow {
            applyCapturePolicy(to: profileWindow, hidden: hidden)
        }
    }

    private func applyCapturePolicy(to window: NSWindow, hidden: Bool) {
        window.sharingType = hidden ? .none : .readOnly
        window.isExcludedFromWindowsMenu = hidden
    }

    @objc private func menuToggleHUD() { controller.toggleHUDVisibility() }
    @objc private func menuToggleListen() { controller.toggleListening() }
    @objc private func menuTriggerCue() { controller.triggerCueNow() }
    @objc private func menuSnapWebcam() { hudPanel?.positionCenterTop(width: 400, height: 200) }

    @objc private func menuToggleClickThrough() {
        var updated = controller.settings
        updated.clickThrough.toggle()
        controller.saveSettings(updated)
    }

    @objc private func menuOpenProfile() { openProfileWindow() }
    @objc private func menuOpenSettings() { openSettingsWindow() }
    @objc private func menuQuit() { NSApp.terminate(nil) }
}
