import PoiseCore
import SwiftUI

public struct TeleprompterHUDView: View {
    @ObservedObject public var controller: TeleprompterController
    public var onSnapToWebcam: () -> Void
    public var onHideHUD: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @StateObject private var answerScroll = AnswerScrollModel()

    public init(
        controller: TeleprompterController,
        onSnapToWebcam: @escaping () -> Void,
        onHideHUD: @escaping () -> Void
    ) {
        self.controller = controller
        self.onSnapToWebcam = onSnapToWebcam
        self.onHideHUD = onHideHUD
    }

    public var body: some View {
        VStack(spacing: 0) {
            topInputBar
            hairlineDivider

            if let error = controller.errorMessage {
                errorBanner(error)
                hairlineDivider
            }

            if controller.activeTab == .chat {
                chatArea
            } else {
                minimalTranscriptArea
            }

            if controller.isListening && controller.activeTab == .chat && !controller.chatTurns.isEmpty {
                VoiceWaveView(level: liveLevel)
                    .frame(height: 26)
                    .padding(.horizontal, 12)
                    .transition(.opacity)
            }

            hairlineDivider
            bottomActionBar
        }
        .background(panelBackground)
        .overlay(
            RoundedRectangle(cornerRadius: Self.corner, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: Self.corner, style: .continuous))
        .preferredColorScheme(.dark)
    }

    private static let corner: CGFloat = 18

    @ViewBuilder
    private var panelBackground: some View {
        if reduceTransparency {
            RoundedRectangle(cornerRadius: Self.corner, style: .continuous)
                .fill(Color(red: 0.10, green: 0.11, blue: 0.13))
                .opacity(backgroundOpacity)
        } else {
            ZStack {
                VisualEffectSurface(material: .hudWindow, blendingMode: .behindWindow, darkAppearance: true)
                Color(red: 0.07, green: 0.07, blue: 0.09)
                    .opacity(0.55)
            }
            .opacity(backgroundOpacity)
            .clipShape(RoundedRectangle(cornerRadius: Self.corner, style: .continuous))
        }
    }

    /// Background opacity from Settings. Text stays fully opaque so it's always readable.
    private var backgroundOpacity: Double {
        min(1, max(0.2, controller.settings.hudOpacity))
    }

    private var hairlineDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.09))
            .frame(height: 0.5)
    }

    private var topInputBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkle.magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)
            TextField("Ask Poise about this meeting", text: $controller.quickAskText)
                .textFieldStyle(.plain)
                .font(.system(size: 15))
                .foregroundStyle(.primary)
                .onSubmit { controller.submitQuickAsk() }

            Button(action: {
                if controller.quickAskText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    controller.triggerCueNow()
                } else {
                    controller.submitQuickAsk()
                }
            }) {
                Image(systemName: hasQuickAskText ? "arrow.up" : "return")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(hasQuickAskText ? Brand.onPrimary : Color.secondary)
                    .frame(width: 26, height: 26)
                    .background(
                        Circle().fill(hasQuickAskText ? Brand.primary : Color.white.opacity(0.10))
                    )
                    .animation(.easeOut(duration: 0.15), value: hasQuickAskText)
            }
            .buttonStyle(ApplePressButtonStyle())
            .hoverHint(hasQuickAskText ? "Ask" : "Answer now  ⌃⌥↩")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(WindowDragHandle())
    }

    /// Loudest of call and mic audio, 0 to 1, for the voice visual.
    private var liveLevel: Double {
        Double(max(controller.systemAudioLevel, controller.micAudioLevel))
    }

    private var hasQuickAskText: Bool {
        !controller.quickAskText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 10.5))
                .foregroundStyle(.yellow)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(.primary.opacity(0.9))
                .lineLimit(2)
            Spacer()
            Button("Dismiss") { controller.errorMessage = nil }
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(.secondary)
                .buttonStyle(ApplePressButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .background(Color.yellow.opacity(0.10))
    }

    /// Scrolls the answer area by whole text lines, clamped to the content.
    private func scrollAnswer(byLines lines: Int, fontSize: Double) {
        guard lines != 0, let geometry = answerScroll.geometry else { return }
        let font = NSFont.systemFont(ofSize: fontSize)
        // Matches the answer text: system font at fontSize with 3.5pt lineSpacing.
        let lineHeight = font.ascender - font.descender + font.leading + 3.5
        let minY = -geometry.contentInsets.top
        let maxY = max(minY, geometry.contentSize.height - geometry.containerSize.height + geometry.contentInsets.bottom)
        let target = min(maxY, max(minY, geometry.contentOffset.y + CGFloat(lines) * lineHeight))
        if reduceMotion {
            answerScroll.position.scrollTo(y: target)
        } else {
            withAnimation(.easeOut(duration: 0.12)) {
                answerScroll.position.scrollTo(y: target)
            }
        }
    }

    private var chatArea: some View {
        let fontSize = controller.settings.fontSize

        return VStack(alignment: .leading, spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 14) {
                        if controller.chatTurns.isEmpty {
                            VStack(spacing: 10) {
                                if controller.isListening {
                                    VoiceWaveView(level: liveLevel)
                                        .frame(height: 64)
                                        .padding(.horizontal, 6)
                                } else {
                                    Image(systemName: "waveform.circle")
                                        .font(.system(size: 30, weight: .light))
                                        .foregroundStyle(.secondary)
                                }
                                Text(controller.isListening ? "Listening to \(controller.settings.audioCaptureMode.shortTitle)" : "Ready when you are")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.primary.opacity(0.9))
                                if controller.isListening {
                                    Text("Questions and answer cues will appear here.")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                } else {
                                    HStack(spacing: 6) {
                                        Text("Press")
                                        MacKeycapLabel("⌃", "⌥", "Space")
                                        Text("to start listening")
                                    }
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 22)
                        } else {
                            ForEach(controller.settings.compactMode ? Array(controller.chatTurns.suffix(1)) : controller.chatTurns) { turn in
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Spacer(minLength: 36)
                                        Text(turn.prompt)
                                            .font(.system(size: max(12, fontSize - 1), weight: .medium))
                                            .foregroundStyle(.primary.opacity(0.92))
                                            .lineLimit(3)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .fill(Color.white.opacity(0.11))
                                            )
                                    }

                                    if !turn.storyNote.isEmpty {
                                        Text(turn.storyNote)
                                            .font(.system(size: max(11, fontSize - 3), weight: .semibold))
                                            .foregroundStyle(turn.storyNote.hasPrefix("⚠︎") ? Brand.warning : Brand.accent)
                                            .lineLimit(2)
                                    }

                                    if !turn.response.isEmpty {
                                        WordRevealText(turn.response, animate: turn.isStreaming && !reduceMotion)
                                            .font(.system(size: fontSize))
                                            .lineSpacing(3.5)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .textSelection(.enabled)
                                    }

                                    if turn.isStreaming {
                                        if turn.response.isEmpty {
                                            VStack(spacing: 6) {
                                                ThinkingDots(spacing: 9)
                                                    .frame(height: 80)
                                                    .frame(maxWidth: .infinity)
                                                Text("Thinking…")
                                                    .font(.system(size: 12, weight: .medium))
                                                    .foregroundStyle(.secondary)
                                            }
                                            .transition(.opacity)
                                        } else {
                                            ThinkingDots(spacing: 5)
                                                .frame(width: 44, height: 14)
                                                .transition(.opacity)
                                        }
                                    }
                                }
                                .id(turn.id)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollPosition($answerScroll.position)
                .onScrollGeometryChange(for: ScrollGeometry.self, of: { $0 }) { _, geometry in
                    answerScroll.geometry = geometry
                }
                .onChange(of: controller.answerScrollRequest) { _, request in
                    scrollAnswer(byLines: request.lines, fontSize: fontSize)
                }
                // Jump once to the top of a new answer, then leave the scroll position
                // alone while it streams in, so the user reads from the start.
                .onChange(of: controller.chatTurns.count) { _, _ in
                    if let lastID = controller.chatTurns.last?.id {
                        if reduceMotion {
                            proxy.scrollTo(lastID, anchor: .top)
                        } else {
                            withAnimation(.easeOut(duration: 0.15)) {
                                proxy.scrollTo(lastID, anchor: .top)
                            }
                        }
                    }
                }
            }

            if !controller.liveInterviewerPartial.isEmpty {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Brand.accent)
                        .frame(width: 5, height: 5)
                    Text("THEM: \(controller.liveInterviewerPartial)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.head)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 7)
            } else if !controller.liveCandidatePartial.isEmpty {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 5, height: 5)
                    Text("ME: \(controller.liveCandidatePartial)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.head)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 7)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var minimalTranscriptArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button(action: { controller.activeTab = .chat }) {
                    Label("Back", systemImage: "chevron.left")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(ApplePressButtonStyle())

                Text(controller.currentSession.title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .lineLimit(1)

                Spacer()

                if !controller.settings.disableSessionHistory {
                    Menu {
                        Button("New Meeting") { controller.clearSessionContext() }
                        Button("Reveal Saved Folder") { controller.revealSessionsFolder() }
                        if !controller.savedSessions.isEmpty {
                            Divider()
                            ForEach(controller.savedSessions.prefix(12)) { session in
                                Button("\(session.title) (\(session.entries.count))") {
                                    controller.loadSavedSession(session)
                                }
                            }
                        }
                    } label: {
                        Label("History", systemImage: "clock")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                }

                Button(action: { controller.copyTranscriptToClipboard() }) {
                    Text(controller.copiedTranscriptToast ? "Copied" : "Copy")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(controller.copiedTranscriptToast ? Color.green : .secondary)
                }
                .buttonStyle(ApplePressButtonStyle())
                .disabled(controller.transcriptFeed.isEmpty)
            }
            .padding(.horizontal, 14)
            .padding(.top, 9)
            .background(WindowDragHandle())

            hairlineDivider

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 9) {
                    if controller.transcriptFeed.isEmpty && controller.liveInterviewerPartial.isEmpty && controller.liveCandidatePartial.isEmpty {
                        Text("No transcript captured yet.")
                            .font(.system(size: 12))
                            .foregroundStyle(.tertiary)
                            .padding(.top, 12)
                    }

                    ForEach(controller.transcriptFeed) { entry in
                        HStack(alignment: .top, spacing: 10) {
                            Text(controller.formattedTimestamp(for: entry.timestamp))
                                .font(.system(size: 10.5, design: .monospaced))
                                .monospacedDigit()
                                .foregroundStyle(.tertiary)
                                .frame(width: 32, alignment: .leading)
                                .padding(.top, 2)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.isInterviewer ? "THEM" : "ME")
                                    .font(.system(size: 9, weight: .semibold))
                                    .tracking(0.6)
                                    .foregroundStyle(entry.isInterviewer ? Brand.accent : Color.secondary)
                                Text(entry.text)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.primary.opacity(0.92))
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 4)

                            if entry.isInterviewer {
                                Button("Cue") {
                                    controller.activeTab = .chat
                                    controller.generateCue(for: entry.text)
                                }
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2.5)
                                .background(Color.white.opacity(0.08), in: Capsule())
                                .buttonStyle(ApplePressButtonStyle())
                            }
                        }
                    }

                    if !controller.liveInterviewerPartial.isEmpty {
                        liveTranscriptLine(label: "THEM", text: controller.liveInterviewerPartial)
                    }
                    if !controller.liveCandidatePartial.isEmpty {
                        liveTranscriptLine(label: "ME", text: controller.liveCandidatePartial)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func liveTranscriptLine(label: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("live")
                .font(.system(size: 10.5, design: .monospaced))
                .foregroundStyle(.tertiary)
                .frame(width: 32, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(text)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var bottomActionBar: some View {
        HStack(spacing: 6) {
            listenButton

            Spacer(minLength: 8)

            HStack(spacing: 2) {
                Button(action: {
                    controller.activeTab = (controller.activeTab == .chat) ? .transcript : .chat
                }) {
                    Image(systemName: "text.bubble")
                }
                .buttonStyle(HUDIconButtonStyle(isActive: controller.activeTab == .transcript))
                .hoverHint(controller.activeTab == .transcript ? "Back to answers" : "Show live transcript")

                Button(action: { controller.triggerCueNow() }) {
                    Image(systemName: "bolt.fill")
                }
                .buttonStyle(HUDIconButtonStyle())
                .hoverHint("Answer now from what was just said  ⌃⌥↩")

                Menu {
                    Menu("Audio Source") {
                        ForEach(AudioCaptureMode.allCases) { mode in
                            Button(action: { controller.setAudioCaptureMode(mode) }) {
                                if controller.settings.audioCaptureMode == mode {
                                    Label(mode.displayName, systemImage: "checkmark")
                                } else {
                                    Text(mode.displayName)
                                }
                            }
                        }
                    }
                    Menu("Interview Mode (\(controller.settings.roundSelection.shortLabel))") {
                        ForEach(PMRoundSelection.allCases) { mode in
                            Button(action: { controller.setRoundMode(mode) }) {
                                if controller.settings.roundSelection == mode {
                                    Label(mode.displayName, systemImage: "checkmark")
                                } else {
                                    Text(mode.displayName)
                                }
                            }
                        }
                    }
                    Divider()
                    Button("Edit My Profile & Stories...") {
                        controller.onOpenProfileEditor?()
                    }
                    Button("Settings...") {
                        controller.onOpenSettings?()
                    }
                    Divider()
                    Button("Reset Bar Position", action: onSnapToWebcam)
                    Button("Hide Bar (Ctrl+Option+H)", action: onHideHUD)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 30, height: 28)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .hoverHint("More: audio, interview type, profile, settings")

                Divider()
                    .frame(height: 16)
                    .padding(.horizontal, 4)

                Button(action: { controller.clearSessionContext() }) {
                    Image(systemName: "square.and.pencil")
                }
                .buttonStyle(HUDIconButtonStyle())
                .hoverHint("New chat  ⌃⌥K")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(WindowDragHandle())
    }

    private var listenButton: some View {
        Button(action: { controller.toggleListening() }) {
            HStack(spacing: 7) {
                if controller.isListening {
                    LiveAudioWaveform(
                        systemLevel: controller.systemAudioLevel,
                        micLevel: controller.micAudioLevel
                    )
                    Text("Listening")
                } else {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Listen")
                }
            }
            .font(.system(size: 12, weight: .semibold))
        }
        .buttonStyle(HUDPillButtonStyle(isOn: controller.isListening))
        .hoverHint(controller.isListening ? "Pause listening  ⌃⌥Space" : "Start listening  ⌃⌥Space")
    }
}

/// Square toolbar button: quiet at rest, highlighted on hover and press, filled when active.
private struct HUDIconButtonStyle: ButtonStyle {
    var isActive = false

    func makeBody(configuration: Configuration) -> some View {
        HUDIconBody(configuration: configuration, isActive: isActive)
    }

    private struct HUDIconBody: View {
        let configuration: Configuration
        let isActive: Bool
        @StateObject private var hover = HoverState()
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(isActive || hover.hovering ? Color.primary : Color.secondary)
                .frame(width: 30, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.white.opacity(pressed ? 0.18 : (isActive ? 0.14 : (hover.hovering ? 0.09 : 0))))
                )
                .scaleEffect(pressed && !reduceMotion ? 0.94 : 1)
                .contentShape(Rectangle())
                .onHover { hover.hovering = $0 }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: hover.hovering)
                .animation(reduceMotion ? nil : .spring(response: 0.18, dampingFraction: 0.85), value: pressed)
        }
    }
}

/// Listen pill: neutral when idle, primary while listening.
private struct HUDPillButtonStyle: ButtonStyle {
    var isOn: Bool

    func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, isOn: isOn)
    }

    private struct PillBody: View {
        let configuration: Configuration
        let isOn: Bool
        @StateObject private var hover = HoverState()
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(background(pressed: pressed))
                .overlay(
                    Capsule().strokeBorder(Color.white.opacity(isOn ? 0.18 : 0.10), lineWidth: 0.5)
                )
                .scaleEffect(pressed && !reduceMotion ? 0.96 : 1)
                .contentShape(Capsule())
                .onHover { hover.hovering = $0 }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: hover.hovering)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: isOn)
                .animation(reduceMotion ? nil : .spring(response: 0.18, dampingFraction: 0.85), value: pressed)
        }

        @ViewBuilder
        private func background(pressed: Bool) -> some View {
            if isOn {
                // Listening: solid accent blue, brighter on hover, deeper when pressed.
                Capsule().fill(Brand.accent)
                    .brightness(pressed ? -0.08 : (hover.hovering ? 0.06 : 0))
            } else {
                Capsule().fill(Color.white.opacity(pressed ? 0.18 : (hover.hovering ? 0.14 : 0.09)))
            }
        }
    }
}

/// Scroll state of the answer area. `geometry` is not @Published so updating it on
/// every scroll frame doesn't re-render the HUD.
private final class AnswerScrollModel: ObservableObject {
    @Published var position = ScrollPosition()
    var geometry: ScrollGeometry?
}
