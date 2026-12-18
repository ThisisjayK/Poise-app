import AppKit
import PoiseCore
import SwiftUI

private enum SettingsPane: String, CaseIterable, Identifiable {
    case model, audio, appearance, hud, permissions, shortcuts, test

    var id: String { rawValue }

    var title: String {
        switch self {
        case .model: return "AI Model"
        case .audio: return "Audio"
        case .appearance: return "Appearance"
        case .hud: return "HUD"
        case .permissions: return "Permissions"
        case .shortcuts: return "Shortcuts"
        case .test: return "Test"
        }
    }

    var subtitle: String {
        switch self {
        case .model: return "Which AI writes your answer cues."
        case .audio: return "What Poise listens to and when it answers."
        case .appearance: return "How the answer window looks during a call."
        case .hud: return "Screen-share visibility and meeting history."
        case .permissions: return "macOS access Poise needs to hear the call."
        case .shortcuts: return "Global shortcuts that work from any app."
        case .test: return "Try Poise before the interview starts."
        }
    }

    var icon: String {
        switch self {
        case .model: return "sparkles"
        case .audio: return "waveform"
        case .appearance: return "textformat.size"
        case .hud: return "eye.slash.fill"
        case .permissions: return "lock.shield.fill"
        case .shortcuts: return "command"
        case .test: return "checkmark.seal.fill"
        }
    }

}

/// View-only state for the Settings window. Settings themselves live on the controller.
@MainActor
private final class SettingsUIModel: ObservableObject {
    @Published var pane: SettingsPane? = .model
    @Published var showKeys = false
    @Published var testStatus: String?
    @Published var historyStatus: String?
    @Published var isRunningEval = false
    @Published var evalResults: [String] = []
}

public struct SettingsView: View {
    @ObservedObject public var controller: TeleprompterController
    @StateObject private var ui = SettingsUIModel()

    public init(controller: TeleprompterController) {
        self.controller = controller
    }

    public var body: some View {
        NavigationSplitView {
            List(SettingsPane.allCases, selection: $ui.pane) { item in
                Label {
                    Text(item.title)
                } icon: {
                    SettingsBadgeIcon(item.icon)
                        .scaleEffect(0.84)
                }
                .padding(.vertical, 2)
                .tag(item)
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 190, ideal: 200, max: 220)
        } detail: {
            let current = ui.pane ?? .model
            VStack(spacing: 0) {
                Form {
                    Section {} header: { paneHeader(current) }
                    switch current {
                    case .model: modelPane
                    case .audio: audioPane
                    case .appearance: appearancePane
                    case .hud: hudPane
                    case .permissions: permissionsPane
                    case .shortcuts: shortcutsPane
                    case .test: testPane
                    }
                }
                .formStyle(.grouped)
            }
            .navigationTitle(current.title)
        }
        .tint(Brand.accent)
        .frame(minWidth: 780, minHeight: 560)
        .onAppear { controller.refreshPermissions() }
    }

    // MARK: - Live binding

    /// Every change is saved and applied right away, like macOS System Settings.
    /// Reads from the controller each time, so shortcut changes made while this
    /// window is open are never overwritten by a stale copy.
    private func setting<T>(_ keyPath: WritableKeyPath<AppSettings, T>) -> Binding<T> {
        Binding(
            get: { controller.settings[keyPath: keyPath] },
            set: { newValue in
                var updated = controller.settings
                updated[keyPath: keyPath] = newValue
                controller.saveSettings(updated)
            }
        )
    }

    /// Slider binding that snaps to `step` without drawing tick marks.
    private func snapped(_ keyPath: WritableKeyPath<AppSettings, Double>, step: Double) -> Binding<Double> {
        Binding(
            get: { controller.settings[keyPath: keyPath] },
            set: { newValue in
                let rounded = (newValue / step).rounded() * step
                guard rounded != controller.settings[keyPath: keyPath] else { return }
                var updated = controller.settings
                updated[keyPath: keyPath] = rounded
                controller.saveSettings(updated)
            }
        )
    }

    private var providerBinding: Binding<LLMProvider> {
        Binding(
            get: { controller.settings.llmProvider },
            set: { newValue in
                var updated = controller.settings
                guard updated.llmProvider != newValue else { return }
                updated.llmProvider = newValue
                updated.llmModel = newValue.defaultModel
                controller.saveSettings(updated)
            }
        )
    }

    // MARK: - Header

    private func paneHeader(_ pane: SettingsPane) -> some View {
        HStack(spacing: 12) {
            Image(systemName: pane.icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Brand.secondary))
            VStack(alignment: .leading, spacing: 2) {
                Text(pane.title)
                    .font(.system(size: 17, weight: .semibold))
                Text(pane.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .foregroundStyle(.primary)
        .textCase(nil)
        .padding(.bottom, 12)
    }

    // MARK: - AI Model

    @ViewBuilder
    private var modelPane: some View {
        let s = controller.settings
        Section {
            Picker("Provider", selection: providerBinding) {
                ForEach(LLMProvider.allCases) { Text($0.displayName).tag($0) }
            }
            TextField("Model", text: setting(\.llmModel), prompt: Text(s.llmProvider.defaultModel))
            switch s.llmProvider {
            case .gemini: keyRow("API key", text: setting(\.geminiAPIKey))
            case .openAI: keyRow("API key", text: setting(\.openAIAPIKey))
            case .anthropic: keyRow("API key", text: setting(\.anthropicAPIKey))
            case .groq: keyRow("API key", text: setting(\.groqAPIKey))
            case .localOpenAI:
                LabeledContent("API key", value: "Not needed")
            }
            LabeledContent("Status") {
                statusPill(
                    s.isLLMConfigured ? "Ready" : "No key: offline answers only",
                    ok: s.isLLMConfigured
                )
            }
        } footer: {
            Text("Keys are stored only on this Mac, in a file only your account can read.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }

        Section("Advanced") {
            TextField("Custom endpoint", text: setting(\.customEndpoint), prompt: Text(s.llmProvider.defaultEndpoint))
            if s.llmProvider == .gemini {
                Toggle(isOn: setting(\.useGeminiWebGrounding)) {
                    Text("Live Google Search")
                    Text("Lets answers use fresh web results. Needs a paid Gemini plan.")
                }
            }
        }
    }

    // MARK: - Audio

    @ViewBuilder
    private var audioPane: some View {
        let s = controller.settings
        Section("Listen to") {
            Picker("Audio source", selection: setting(\.audioCaptureMode)) {
                ForEach(AudioCaptureMode.allCases) { mode in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(mode.shortTitle)
                        Text(audioModeDetail(mode))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .tag(mode)
                }
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
        }

        Section("Answering") {
            Toggle(isOn: setting(\.autoDetectQuestions)) {
                Text("Answer questions automatically")
                Text("When the interviewer asks a question, Poise writes a cue without you pressing anything.")
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Wait after they stop talking")
                    Spacer()
                    Text(String(format: "%.1f s", s.silenceTriggerSeconds))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                Slider(value: snapped(\.silenceTriggerSeconds, step: 0.1), in: 0.5...4.0) {
                    Text("Wait after they stop talking")
                } minimumValueLabel: {
                    Text("Fast").font(.caption).foregroundStyle(.secondary)
                } maximumValueLabel: {
                    Text("Patient").font(.caption).foregroundStyle(.secondary)
                }
                .labelsHidden()
                Text("Shorter answers sooner but may cut in mid-question. 1.5 s works well for most calls.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .disabled(!s.autoDetectQuestions)
        }

        Section("Transcription") {
            Picker("Engine", selection: setting(\.sttProvider)) {
                ForEach(STTProvider.allCases) { Text($0.displayName).tag($0) }
            }
            switch s.sttProvider {
            case .appleSpeech:
                Toggle(isOn: setting(\.requiresOnDeviceSpeech)) {
                    Text("On-device only")
                    Text("Keeps audio on this Mac. Can be less accurate.")
                }
            case .deepgram:
                keyRow("Deepgram key", text: setting(\.deepgramAPIKey))
            case .geminiLive:
                keyRow("Gemini key", text: setting(\.geminiAPIKey))
            case .localWhisperCLI:
                TextField("whisper-cli path", text: setting(\.whisperCLIPath))
                TextField("Model file (.bin)", text: setting(\.whisperModelPath))
            case .openAIWhisper:
                keyRow("OpenAI key", text: setting(\.openAIAPIKey))
            case .groqWhisper:
                keyRow("Groq key", text: setting(\.groqAPIKey))
            }
        }
    }

    private func audioModeDetail(_ mode: AudioCaptureMode) -> String {
        switch mode {
        case .systemAndMic: return "Hears the interviewer and you. Only the interviewer triggers answers."
        case .systemOnly: return "Hears the call only. Best with AirPods or Bluetooth headsets."
        case .micOnly: return "Hears your microphone only. For solo practice."
        }
    }

    // MARK: - Appearance

    @ViewBuilder
    private var appearancePane: some View {
        let s = controller.settings
        Section {
            AppearancePreview(fontSize: s.fontSize, opacity: s.hudOpacity)
                .listRowInsets(EdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10))
        }

        Section("Text size") {
            HStack(spacing: 10) {
                Button {
                    setting(\.fontSize).wrappedValue = max(11, s.fontSize - 1)
                } label: {
                    Image(systemName: "textformat.size.smaller")
                }
                .buttonStyle(PoiseButtonStyle())
                .disabled(s.fontSize <= 11)
                .help("Smaller text")

                Slider(value: snapped(\.fontSize, step: 1), in: 11...28) { Text("Text size") }
                    .labelsHidden()

                Button {
                    setting(\.fontSize).wrappedValue = min(28, s.fontSize + 1)
                } label: {
                    Image(systemName: "textformat.size.larger")
                }
                .buttonStyle(PoiseButtonStyle())
                .disabled(s.fontSize >= 28)
                .help("Larger text")

                Text("\(Int(s.fontSize)) pt")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .trailing)
            }
        }

        Section("Window") {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Background opacity")
                    Spacer()
                    Text("\(Int((s.hudOpacity * 100).rounded()))%")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                Slider(value: snapped(\.hudOpacity, step: 0.05), in: 0.2...1.0) { Text("Background opacity") }
                    .labelsHidden()
                Text("Lower lets you see what's behind the window. Text always stays fully visible.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Toggle(isOn: setting(\.compactMode)) {
                Text("Compact mode")
                Text("Shows only the latest answer instead of the whole chat. ⌃⌥C")
            }
            Toggle(isOn: setting(\.clickThrough)) {
                Text("Click-through")
                Text("Clicks pass through the window to the app behind it. Turn it off from the Poise menu bar icon.")
            }
        }
    }

    // MARK: - HUD

    @ViewBuilder
    private var hudPane: some View {
        let s = controller.settings
        Section {
            Toggle(isOn: setting(\.hideFromScreenSharing)) {
                Text("Hide from screen sharing")
                Text("Sets macOS window sharing to None on the HUD, Settings, and Profile windows. Turn off to make them visible during screen shares.")
            }
            LabeledContent("Capture visibility") {
                statusPill(
                    s.hideFromScreenSharing ? "Hidden from standard capture" : "Visible in screen shares",
                    ok: s.hideFromScreenSharing
                )
            }
        } header: {
            Text("Screen sharing")
        } footer: {
            Text("Uses NSWindow.sharingType (.none vs .readOnly). macOS still lists Poise in Activity Monitor, and full-display ScreenCaptureKit shares in newer call apps can differ from single-window sharing.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }

        Section("History") {
            Toggle(isOn: setting(\.disableSessionHistory)) {
                Text("Don't save meeting history")
                Text("Stops saving transcripts and cues to disk and hides the HUD History menu.")
            }
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Saved history")
                    Text(savedHistoryDetail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Clear History") {
                    controller.clearAllSavedHistory()
                    ui.historyStatus = "Cleared saved meeting history."
                }
                .buttonStyle(PoiseButtonStyle())
                .disabled(!hasAnyHistory)
                .help("Deletes saved session files from disk and clears the current HUD chat and transcript.")
            }
            if let status = ui.historyStatus, !hasAnyHistory {
                Label(status, systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        }
    }

    private var hasAnyHistory: Bool {
        !controller.savedSessions.isEmpty
            || !controller.cueHistory.isEmpty
            || !controller.chatTurns.isEmpty
            || !controller.currentSession.entries.isEmpty
            || !controller.currentSession.cues.isEmpty
    }

    private var savedHistoryDetail: String {
        let count = controller.savedSessions.count
        if count == 0 {
            return "No saved sessions on this Mac."
        }
        return "\(count) saved \(count == 1 ? "session" : "sessions") on disk."
    }

    // MARK: - Permissions

    @ViewBuilder
    private var permissionsPane: some View {
        let p = controller.permissionSnapshot
        Section {
            permissionRow(
                icon: "rectangle.dashed.badge.record",
                title: "Screen & System Audio Recording",
                detail: "Needed to hear the other people on Zoom, Meet or Teams.",
                granted: p.screenRecordingGranted
            ) {
                _ = PermissionsHelper.requestScreenRecording()
                PermissionsHelper.openScreenRecordingSettings()
            }
            permissionRow(
                icon: "mic.fill",
                title: "Microphone",
                detail: "Needed to hear you.",
                granted: p.microphoneGranted
            ) {
                Task {
                    _ = await PermissionsHelper.requestMicrophone()
                    controller.refreshPermissions()
                }
                PermissionsHelper.openMicrophoneSettings()
            }
            permissionRow(
                icon: "waveform.badge.mic",
                title: "Speech Recognition",
                detail: "Needed for Apple Speech transcription.",
                granted: p.speechRecognitionGranted
            ) {
                Task {
                    _ = await PermissionsHelper.requestSpeechRecognition()
                    controller.refreshPermissions()
                }
                PermissionsHelper.openSpeechSettings()
            }
        } footer: {
            HStack {
                Text(controller.settings.hideFromScreenSharing
                     ? "HUD screen-share hiding is on (Settings -> HUD)."
                     : "Poise windows show up in screen shares like any other app.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Check Again") { controller.refreshPermissions() }
                    .buttonStyle(PoiseButtonStyle())
                    .help("Re-reads permission status from macOS.")
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Shortcuts

    @ViewBuilder
    private var shortcutsPane: some View {
        Section {
            shortcutRow("Start or pause listening", keys: ["⌃", "⌥", "Space"])
            shortcutRow("Answer now from recent speech", keys: ["⌃", "⌥", "↩"])
            shortcutRow("Follow-up on the last answer", keys: ["⌃", "⌥", "D"])
            shortcutRow("Show or hide the answer window", keys: ["⌃", "⌥", "H"])
            shortcutRow("Change interview type", keys: ["⌃", "⌥", "M"])
            shortcutRow("Compact mode on or off", keys: ["⌃", "⌥", "C"])
            shortcutRow("Move window left or right", keys: ["⌃", "⌥", "←", "→"])
            shortcutRow("Scroll the answer up or down", keys: ["⌃", "⌥", "↑", "↓"])
            shortcutRow("Clear the chat", keys: ["⌃", "⌥", "K"])
        } footer: {
            Text("Shortcuts work from any app and never take focus away from your call. They use Control+Option so they don't clash with other apps. VoiceOver uses the same keys when it's on.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Test

    @ViewBuilder
    private var testPane: some View {
        Section {
            HStack(spacing: 8) {
                Button("Behavioral Question") {
                    controller.runMockQuestion(
                        "Tell me about a time you disagreed with your manager.",
                        competency: .behavioral
                    )
                    ui.testStatus = "Sent a behavioral question to the answer window."
                }
                .buttonStyle(PoiseButtonStyle(.primary))
                .help("Sends a sample behavioral question so you can see a cue built from your stories.")

                Button("Analytical Question") {
                    controller.runMockQuestion(
                        "What North Star Metric and guardrail metrics would you choose for a new Spotify feature for commuters?",
                        competency: .analytical
                    )
                    ui.testStatus = "Sent an analytical question to the answer window."
                }
                .buttonStyle(PoiseButtonStyle())
                .help("Sends a sample metrics question.")
                Spacer()
            }
            if let status = ui.testStatus {
                Label(status, systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        } header: {
            Text("Quick check")
        } footer: {
            Text("Each test uses one AI request.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }

        Section {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rule check")
                    Text("Asks one question of each of the \(PMCompetency.allCases.count) types and checks the answers against Poise's rules.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    runRuleCheck()
                } label: {
                    HStack(spacing: 6) {
                        if ui.isRunningEval { ProgressView().controlSize(.small) }
                        Text(ui.isRunningEval ? "Running…" : "Run")
                    }
                }
                .buttonStyle(PoiseButtonStyle())
                .disabled(ui.isRunningEval)
                .help("Uses about \(PMCompetency.allCases.count) to \(PMCompetency.allCases.count * 2) AI requests.")
            }
            if !ui.evalResults.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(ui.evalResults, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 11.5, design: .monospaced))
                            .foregroundStyle(line.hasPrefix("PASS") ? Color.green : Brand.warning)
                    }
                }
            }
        }
    }

    private func runRuleCheck() {
        ui.isRunningEval = true
        ui.evalResults.removeAll()
        let activeSettings = controller.settings
        let activeProfile = controller.profile
        let ui = self.ui
        Task {
            let client = LLMClient()
            var rows: [String] = []
            var passed = 0
            for comp in PMCompetency.allCases {
                let q = comp.sampleQuestions[0]
                if activeSettings.isLLMConfigured {
                    let payload = PromptBuilder.build(question: q, recentTranscript: "", competency: comp, profile: activeProfile)
                    do {
                        let (_, report) = try await client.generateStrictlyEnforcedCue(payload: payload, settings: activeSettings) { _ in }
                        if report.passed { passed += 1 }
                        let tag = report.passed ? "PASS" : "FAIL(\(report.violations.map(\.rule).joined(separator: ",")))"
                        rows.append("\(tag) · \(comp.displayName) (\(report.wordCount)w)")
                    } catch {
                        rows.append("ERR · \(comp.displayName): \(error.localizedDescription)")
                    }
                } else {
                    let fallback = PromptBuilder.offlineFallbackCue(question: q, competency: comp, profile: activeProfile)
                    let report = ResponseRuleEnforcer.evaluate(response: fallback.displayText, competency: comp)
                    if report.passed { passed += 1 }
                    rows.append("\(report.passed ? "PASS" : "FAIL") · \(comp.displayName) [Offline]")
                }
            }
            ui.evalResults = rows
            ui.testStatus = "Rule check: \(passed)/\(PMCompetency.allCases.count) passed."
            ui.isRunningEval = false
        }
    }

    // MARK: - Rows

    @ViewBuilder
    private func keyRow(_ title: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            HStack(spacing: 6) {
                Group {
                    if ui.showKeys {
                        TextField("", text: text, prompt: Text("Paste key"))
                    } else {
                        SecureField("", text: text, prompt: Text("Paste key"))
                    }
                }
                .textFieldStyle(.roundedBorder)
                .labelsHidden()
                Button {
                    ui.showKeys.toggle()
                } label: {
                    Image(systemName: ui.showKeys ? "eye.slash" : "eye")
                        .frame(width: 14)
                }
                .buttonStyle(PoiseButtonStyle())
                .help(ui.showKeys ? "Hide keys" : "Show keys")
            }
        }
    }

    private func statusPill(_ text: String, ok: Bool) -> some View {
        Label(text, systemImage: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(ok ? Color.green : Brand.warning)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill((ok ? Color.green : Brand.warning).opacity(0.14)))
    }

    private func permissionRow(
        icon: String,
        title: String,
        detail: String,
        granted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 11) {
            SettingsBadgeIcon(icon)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            statusPill(granted ? "Allowed" : "Needed", ok: granted)
            if !granted {
                Button("Allow…", action: action)
                    .buttonStyle(PoiseButtonStyle(.primary))
                    .help("Opens System Settings so you can turn this on.")
            }
        }
        .padding(.vertical, 2)
    }

    private func shortcutRow(_ title: String, keys: [String]) -> some View {
        HStack {
            Text(title)
            Spacer()
            HStack(spacing: 3) {
                ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                    Text(key)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 14)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Color.primary.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .strokeBorder(Color.primary.opacity(0.13), lineWidth: 0.5)
                                )
                        )
                }
            }
        }
    }
}

/// Live preview of the answer window at the chosen text size and opacity,
/// drawn over a colorful backdrop so the opacity change is easy to see.
private struct AppearancePreview: View {
    let fontSize: Double
    let opacity: Double

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0x2F/255, green: 0x30/255, blue: 0x34/255),
                    Brand.secondary,
                    Brand.accent.opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Spacer()
                    Text("Tell me about a time you disagreed with your manager.")
                        .font(.system(size: max(12, fontSize - 1), weight: .medium))
                        .lineLimit(2)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.12)))
                }
                Text("I'd take this in three parts: the context, where we disagreed, and the data that settled it.")
                    .font(.system(size: fontSize))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(.white)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Color(red: 0.08, green: 0.09, blue: 0.11).opacity(0.9 * min(1, max(0.2, opacity))))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.75)
            )
            .padding(18)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 150)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .animation(.easeOut(duration: 0.15), value: fontSize)
        .animation(.easeOut(duration: 0.15), value: opacity)
        .accessibilityLabel("Preview of the answer window")
    }
}
