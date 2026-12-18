import AppKit
import SwiftUI

@MainActor
public final class HUDPanel: NSPanel {
    // V2: new key so installs with the old 540x270 saved frame pick up the new default size.
    private static let frameDefaultsKey = "PoiseFloatingBarFrameV2"

    public init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.nonactivatingPanel, .borderless, .resizable],
            backing: .buffered,
            defer: false
        )

        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .ignoresCycle,
            .stationary
        ]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        canHide = false
        animationBehavior = .none
        isMovableByWindowBackground = false
        becomesKeyOnlyIfNeeded = true
        minSize = NSSize(width: 300, height: 170)
        maxSize = NSSize(width: 860, height: 640)
        setScreenSharingHidden(true)

        setFrameAutosaveName(Self.frameDefaultsKey)
    }

    public func setScreenSharingHidden(_ hidden: Bool) {
        sharingType = hidden ? .none : .readOnly
        isExcludedFromWindowsMenu = hidden
    }

    public override var canBecomeKey: Bool { true }
    public override var canBecomeMain: Bool { false }

    public func restoreSavedFrameOrCenterDefault(width: CGFloat = 400, height: CGFloat = 200) {
        if setFrameUsingName(Self.frameDefaultsKey) {
            // Ensure restored frame is still visible on a connected display
            if let screen = self.screen ?? NSScreen.main ?? NSScreen.screens.first {
                let visible = screen.visibleFrame
                if !visible.intersects(frame) {
                    positionCenterTop(width: width, height: height)
                }
            }
            return
        }
        positionCenterTop(width: width, height: height)
    }

    public func positionCenterTop(width: CGFloat = 400, height: CGFloat = 200) {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        let x = visible.midX - (width / 2.0)
        let y = visible.maxY - height - 24
        setFrame(NSRect(x: x, y: y, width: width, height: height), display: true, animate: false)
        saveFrame(usingName: Self.frameDefaultsKey)
    }

    public func nudgeHorizontally(by delta: CGFloat) {
        var next = frame
        next.origin.x += delta
        if let screen = self.screen ?? NSScreen.main {
            let visible = screen.visibleFrame
            next.origin.x = max(visible.minX, min(visible.maxX - next.width, next.origin.x))
        }
        setFrame(next, display: true, animate: false)
        saveFrame(usingName: Self.frameDefaultsKey)
    }
}
