import AppKit
@preconcurrency import AVFoundation
@preconcurrency import CoreMedia
import Foundation
import PoiseCore
import SwiftUI

public enum HUDTab: String, CaseIterable, Identifiable {
    case chat = "Chat"
    case transcript = "Transcript"

    public var id: String { rawValue }
}

public struct ChatTurn: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var prompt: String
    public var response: String
    public var isStreaming: Bool
    /// For behavioral answers: which real story the cue retells, or a warning if none.
    public var storyNote: String = ""

    public init(id: UUID = UUID(), prompt: String, response: String, isStreaming: Bool = false) {
        self.id = id
        self.prompt = prompt
        self.response = response
        self.isStreaming = isStreaming
    }
}

@MainActor
public final class TeleprompterController: ObservableObject {
    @Published public var profile: CandidateProfile
    @Published public var settings: AppSettings
    @Published public var isListening: Bool = false
    @Published public var isHUDVisible: Bool = true
    @Published public var activeTab: HUDTab = .chat
    @Published public private(set) var answerScrollRequest = AnswerScrollRequest(lines: 0)
    @Published public var selectedPlaybook: PMCompetency = .productSense

    @Published public var liveInterviewerPartial: String = ""
    @Published public var liveCandidatePartial: String = ""
    @Published public var currentSession: MeetingSession
    @Published public var savedSessions: [MeetingSession] = []
    @Published public var copiedTranscriptToast: Bool = false
    @Published public var chatTurns: [ChatTurn] = []

    @Published public var currentCue: TeleprompterCue
    @Published public var cueHistory: [TeleprompterCue] = []
    @Published public var systemAudioLevel: Float = 0
    @Published public var micAudioLevel: Float = 0

    @Published public var statusText: String = "Idle · Ready to listen"
    @Published public var errorMessage: String?
    @Published public var permissionSnapshot: PermissionSnapshot = PermissionsHelper.currentSnapshot()
    @Published public var quickAskText: String = ""

    public var transcriptFeed: [TranscriptEntry] {
        currentSession.entries
    }

    public let store: ProfileStore
    public let sessionStore: SessionStore
    private let audioCapture = CallAudioCapture()
    nonisolated private let systemTranscriber = SpeechTranscriber(role: .systemAudio)
    nonisolated private let micTranscriber = SpeechTranscriber(role: .microphone)
    private let llmClient = LLMClient()

    private var activeCueTask: Task<Void, Never>?
    private var silenceDebounceTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var sessionSaveTask: Task<Void, Never>?
    private var audioActivityAssertion: NSObjectProtocol?

    private var lastTriggeredUtterance: String = ""
    private var pendingQuestionBuffer: String = ""
    private var shouldKeepListening: Bool = false
    private var reconnectAttempts: Int = 0
    private var isStartingAudio: Bool = false

    public var onTogglePanelVisibility: ((Bool) -> Void)?
    public var onClickThroughChanged: ((Bool) -> Void)?
    public var onScreenSharingHiddenChanged: ((Bool) -> Void)?
    public var onOpenSettings: (() -> Void)?
    public var onOpenProfileEditor: (() -> Void)?

    public init(store: ProfileStore = ProfileStore(), sessionStore: SessionStore = SessionStore()) {
        self.store = store
        self.sessionStore = sessionStore
        let loadedProfile = store.loadProfile()
        let loadedSettings = store.loadSettings()
        self.profile = loadedProfile
        self.settings = loadedSettings
        self.currentSession = Self.makeSession(profile: loadedProfile)
        self.savedSessions = sessionStore.listSessions()
        self.currentCue = PromptBuilder.offlineFallbackCue(
            question: "Ready for your early-career PM interview",
            competency: .productSense,
            profile: loadedProfile
        )

        audioCapture.delegate = self
        systemTranscriber.delegate = self
        micTranscriber.delegate = self
    }

    private static func makeSession(profile: CandidateProfile) -> MeetingSession {
        let target = profile.targetCompany.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = (target.isEmpty || target.hasPrefix("[")) ? "PM Interview" : "PM Interview · \(target)"
        return MeetingSession(title: label, targetCompany: target)
    }

    public func refreshPermissions() {
        permissionSnapshot = PermissionsHelper.currentSnapshot()
    }

    public func saveProfile(_ updated: CandidateProfile) {
        profile = updated
        if currentSession.entries.isEmpty {
            let target = updated.targetCompany.trimmingCharacters(in: .whitespacesAndNewlines)
            currentSession.targetCompany = target
            currentSession.title = (target.isEmpty || target.hasPrefix("[")) ? "PM Interview" : "PM Interview · \(target)"
        }
        do {
            try store.saveProfile(updated)
            errorMessage = nil
        } catch {
            errorMessage = "Could not save profile: \(error.localizedDescription)"
        }
    }

    public func saveSettings(_ updated: AppSettings) {
        let modeChanged = updated.audioCaptureMode != settings.audioCaptureMode
        let sttChanged = updated.sttProvider != settings.sttProvider
        let clickThroughChanged = updated.clickThrough != settings.clickThrough
        let screenSharingChanged = updated.hideFromScreenSharing != settings.hideFromScreenSharing
        let historySettingChanged = updated.disableSessionHistory != settings.disableSessionHistory
        settings = updated

        do {
            try store.saveSettings(updated)
            errorMessage = nil
        } catch {
            errorMessage = "Could not save settings: \(error.localizedDescription)"
        }

        if clickThroughChanged {
            onClickThroughChanged?(updated.clickThrough)
        }

        if screenSharingChanged {
            onScreenSharingHiddenChanged?(updated.hideFromScreenSharing)
        }

        if historySettingChanged {
            if updated.disableSessionHistory {
                sessionSaveTask?.cancel()
                cueHistory.removeAll()
            } else {
                savedSessions = sessionStore.listSessions()
            }
        }

        if isListening {
            if modeChanged || sttChanged {
                Task {
                    await stopListening()
                    await startListening()
                }
            } else {
                systemTranscriber.updateSettings(updated)
                micTranscriber.updateSettings(updated)
            }
        }
    }

    public func toggleListening() {
        Task {
            if isListening || isStartingAudio {
                await stopListening()
            } else {
                await startListening()
            }
        }
    }

    public func startListening() async {
        guard !isStartingAudio else { return }
        isStartingAudio = true
        defer { isStartingAudio = false }

        reconnectTask?.cancel()
        errorMessage = nil
        refreshPermissions()

        if settings.audioCaptureMode != .micOnly {
            if !permissionSnapshot.screenRecordingGranted {
                _ = PermissionsHelper.requestScreenRecording()
                refreshPermissions()
                if !permissionSnapshot.screenRecordingGranted {
                    errorMessage = "Grant Screen & System Audio Recording to Poise in System Settings, then reopen or retry."
                    statusText = "Needs Screen Audio permission"
                    shouldKeepListening = false
                    return
                }
            }
        }

        if settings.audioCaptureMode != .systemOnly {
            let micOK = await PermissionsHelper.requestMicrophone()
            if !micOK {
                if settings.audioCaptureMode == .systemAndMic {
                    errorMessage = "Microphone permission not granted; capturing Call Audio only until you allow Microphone in System Settings."
                } else {
                    errorMessage = "Microphone access denied. Switch to Call Audio Only or enable Microphone for Poise in System Settings."
                    statusText = "Needs Mic permission"
                    shouldKeepListening = false
                    return
                }
            }
        }

        if settings.sttProvider == .appleSpeech {
            let speechOK = await PermissionsHelper.requestSpeechRecognition()
            if !speechOK {
                errorMessage = "Speech Recognition permission denied. Enable it in System Settings or switch to Gemini Live / Deepgram."
                statusText = "Needs Speech permission"
                shouldKeepListening = false
                return
            }
        } else if settings.sttProvider == .deepgram {
            if settings.deepgramAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                errorMessage = "Add your Deepgram API key in Settings to use Deepgram Nova-3 streaming."
                statusText = "Needs Deepgram API key"
                shouldKeepListening = false
                return
            }
        } else if settings.sttProvider == .geminiLive {
            if settings.geminiAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                errorMessage = "Add your Gemini API key in Settings to use Gemini Live transcription."
                statusText = "Needs Gemini API key"
                shouldKeepListening = false
                return
            }
        }

        refreshPermissions()

        // If the previous session was ended, start a fresh session cleanly
        if currentSession.endedAt != nil {
            currentSession = Self.makeSession(profile: profile)
            cueHistory.removeAll()
        }

        beginActivityAssertion()

        let vocab = buildPMVocabulary()
        if settings.audioCaptureMode != .micOnly {
            systemTranscriber.start(settings: settings, contextualStrings: vocab)
        } else {
            systemTranscriber.stop()
        }
        if settings.audioCaptureMode != .systemOnly {
            micTranscriber.start(settings: settings, contextualStrings: vocab)
        } else {
            micTranscriber.stop()
        }

        do {
            try await audioCapture.start(mode: settings.audioCaptureMode)
            isListening = true
            shouldKeepListening = true
            reconnectAttempts = 0
            statusText = "Listening (\(settings.audioCaptureMode.shortTitle))"
        } catch {
            // Fall back to systemOnly in-memory if system+mic failed due to headset conflict, without overwriting saved settings
            if settings.audioCaptureMode == .systemAndMic {
                do {
                    micTranscriber.stop()
                    try await audioCapture.start(mode: .systemOnly)
                    isListening = true
                    shouldKeepListening = true
                    reconnectAttempts = 0
                    statusText = "Listening (Call Only fallback)"
                    errorMessage = "Mic hardware busy (e.g. headset switch); capturing Call Audio only."
                    return
                } catch {
                    // Fall through to clean stop below
                }
            }
            systemTranscriber.stop()
            micTranscriber.stop()
            endActivityAssertion()
            isListening = false
            shouldKeepListening = false
            errorMessage = "Audio capture failed: \(error.localizedDescription)"
            statusText = "Capture failed"
        }
    }

    public func stopListening() async {
        shouldKeepListening = false
        reconnectTask?.cancel()
        silenceDebounceTask?.cancel()
        await audioCapture.stop()
        systemTranscriber.stop()
        micTranscriber.stop()
        endActivityAssertion()
        isListening = false
        systemAudioLevel = 0
        micAudioLevel = 0
        statusText = "Paused"

        if !settings.disableSessionHistory, (!currentSession.entries.isEmpty || !currentSession.cues.isEmpty) {
            currentSession.endedAt = Date()
            persistCurrentSessionNow()
        }
    }

    public func flushSessionsOnTerminate() {
        sessionSaveTask?.cancel()
        if !settings.disableSessionHistory, (!currentSession.entries.isEmpty || !currentSession.cues.isEmpty) {
            if currentSession.endedAt == nil {
                currentSession.endedAt = Date()
            }
            persistCurrentSessionNow()
        }
        endActivityAssertion()
    }

    public func toggleHUDVisibility() {
        isHUDVisible.toggle()
        onTogglePanelVisibility?(isHUDVisible)
    }

    /// Asks the HUD to scroll the answer area by this many text lines (negative scrolls up).
    public func scrollAnswer(lines: Int) {
        answerScrollRequest = AnswerScrollRequest(lines: lines)
    }

    public func toggleCompactMode() {
        var updated = settings
        updated.compactMode.toggle()
        saveSettings(updated)
    }

    public func cycleRoundMode() {
        let all = PMRoundSelection.allCases
        if let idx = all.firstIndex(of: settings.roundSelection) {
            let next = all[(idx + 1) % all.count]
            setRoundMode(next)
            statusText = "Mode: \(next.displayName)"
        }
    }

    public func setRoundMode(_ selection: PMRoundSelection) {
        var updated = settings
        updated.roundSelection = selection
        saveSettings(updated)
        if let comp = selection.competency {
            selectedPlaybook = comp
        }
    }

    public func setAudioCaptureMode(_ mode: AudioCaptureMode) {
        var updated = settings
        updated.audioCaptureMode = mode
        saveSettings(updated)
    }

    public func clearSessionContext() {
        if !settings.disableSessionHistory, (!currentSession.entries.isEmpty || !currentSession.cues.isEmpty) {
            currentSession.endedAt = Date()
            persistCurrentSessionNow()
        }
        startNewSession()
    }

    public func clearAllSavedHistory() {
        sessionSaveTask?.cancel()
        do {
            try sessionStore.deleteAll()
            savedSessions = []
            errorMessage = nil
        } catch {
            errorMessage = "Could not clear saved history: \(error.localizedDescription)"
        }
        startNewSession()
    }

    public func startNewSession() {
        activeCueTask?.cancel()
        silenceDebounceTask?.cancel()
        currentSession = Self.makeSession(profile: profile)
        liveInterviewerPartial = ""
        liveCandidatePartial = ""
        pendingQuestionBuffer = ""
        lastTriggeredUtterance = ""
        cueHistory.removeAll()
        chatTurns.removeAll()
        errorMessage = nil
        currentCue = TeleprompterCue()
        statusText = isListening ? "New chat started" : "Idle"
    }

    public func loadSavedSession(_ session: MeetingSession) {
        if !currentSession.entries.isEmpty && currentSession.id != session.id {
            persistCurrentSessionNow()
        }
        currentSession = session
        liveInterviewerPartial = ""
        liveCandidatePartial = ""
        pendingQuestionBuffer = ""
        if let lastSavedCue = session.cues.last {
            currentCue = TeleprompterCue(
                questionText: lastSavedCue.questionText,
                competency: lastSavedCue.competency,
                competencyLabel: lastSavedCue.competency.displayName,
                opener: lastSavedCue.opener,
                beats: lastSavedCue.beats,
                personalTieIn: lastSavedCue.personalTieIn,
                watchout: lastSavedCue.watchout,
                rawText: "",
                isStreaming: false,
                latencyMs: nil
            )
        }
        statusText = "Viewing saved meeting"
    }

    public func revealSessionsFolder() {
        try? sessionStore.ensureDirectoryExists()
        NSWorkspace.shared.activateFileViewerSelecting([sessionStore.sessionsDirectory])
    }

    public func triggerCueNow() {
        let candidateText = latestInterviewerQuestionCandidate()
        guard !candidateText.isEmpty else {
            errorMessage = "No recent question heard yet. Ask a mock question or wait for the interviewer."
            return
        }
        generateCue(for: candidateText, isFollowUp: false)
    }

    public func triggerFollowUp() {
        let candidateText = latestInterviewerQuestionCandidate()
        let promptText = candidateText.isEmpty ? "Probe deeper on tradeoffs, metrics, and risks for my last answer." : candidateText
        generateCue(for: promptText, isFollowUp: true)
    }

    public func submitQuickAsk() {
        let q = quickAskText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        quickAskText = ""
        activeTab = .chat
        let treatAsFollowUp = !chatTurns.isEmpty
        generateCue(for: q, isFollowUp: treatAsFollowUp)
    }

    public func runMockQuestion(_ question: String, competency: PMCompetency? = nil) {
        activeTab = .chat
        appendTranscript(speaker: "Mock Interviewer", isInterviewer: true, text: question)
        let effectiveCompetency = competency ?? QuestionDetector.classify(question: question, overrideSelection: settings.roundSelection)
        selectedPlaybook = effectiveCompetency
        generateCue(for: question, forcedCompetency: effectiveCompetency, isFollowUp: false)
    }

    public func generateCue(
        for question: String,
        forcedCompetency: PMCompetency? = nil,
        isFollowUp: Bool = false
    ) {
        let cleaned = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }

        activeCueTask?.cancel()
        errorMessage = nil
        lastTriggeredUtterance = cleaned

        let competency = forcedCompetency ?? QuestionDetector.classify(
            question: cleaned,
            overrideSelection: settings.roundSelection
        )
        selectedPlaybook = competency

        let priorCue = currentCue
        if !settings.disableSessionHistory,
           !priorCue.isEmpty,
           priorCue.questionText != "Ready for your early-career PM interview" {
            if cueHistory.first?.questionText != priorCue.questionText || cueHistory.first?.opener != priorCue.opener {
                cueHistory.insert(priorCue, at: 0)
                if cueHistory.count > 12 { cueHistory.removeLast() }
            }
        }

        let instantCue = PromptBuilder.offlineFallbackCue(
            question: cleaned,
            competency: competency,
            profile: profile
        )

        let turnID = UUID()
        guard settings.isLLMConfigured else {
            currentCue = instantCue
            chatTurns.append(ChatTurn(id: turnID, prompt: cleaned, response: instantCue.displayText, isStreaming: false))
            if chatTurns.count > 20 { chatTurns.removeFirst(chatTurns.count - 20) }
            recordCueInSession(instantCue)
            statusText = "Offline cue"
            return
        }

        // Start cleanly without flashing fallback outlines; stream Cluely-style spoken prose straight into chat
        chatTurns.append(ChatTurn(id: turnID, prompt: cleaned, response: "", isStreaming: true))
        if chatTurns.count > 20 { chatTurns.removeFirst(chatTurns.count - 20) }

        let streamingCue = TeleprompterCue(
            questionText: cleaned,
            competency: competency,
            competencyLabel: competency.displayName,
            isStreaming: true
        )
        currentCue = streamingCue
        statusText = "Thinking..."

        let recentContext = currentSession.entries
            .suffix(4)
            .map { "\($0.speaker): \($0.text)" }
            .joined(separator: "\n")

        let payload = PromptBuilder.build(
            question: cleaned,
            recentTranscript: recentContext,
            competency: competency,
            profile: profile,
            priorCue: priorCue,
            isFollowUp: isFollowUp
        )

        let started = Date()
        let activeSettings = settings

        activeCueTask = Task { [weak self] in
            guard let self else { return }
            do {
                let (enforcedText, report) = try await self.llmClient.generateStrictlyEnforcedCue(
                    payload: payload,
                    settings: activeSettings,
                    isFollowUp: isFollowUp
                ) { [weak self] partialRaw in
                    await MainActor.run {
                        guard let self else { return }
                        let ms = Int(Date().timeIntervalSince(started) * 1000)
                        let cleanStream = ResponseRuleEnforcer.sanitizeForMinimalChat(partialRaw)
                        let streamLines = cleanStream.components(separatedBy: "\n\n").filter { !$0.isEmpty }
                        let partialCue = TeleprompterCue(
                            questionText: cleaned,
                            competency: competency,
                            competencyLabel: competency.displayName,
                            opener: streamLines.first ?? "",
                            beats: Array(streamLines.dropFirst()),
                            rawText: cleanStream,
                            isStreaming: true,
                            latencyMs: ms
                        )
                        self.currentCue = partialCue
                        if let idx = self.chatTurns.firstIndex(where: { $0.id == turnID }) {
                            self.chatTurns[idx].response = cleanStream
                            self.chatTurns[idx].isStreaming = true
                        }
                    }
                }

                let elapsed = Int(Date().timeIntervalSince(started) * 1000)
                let cleanFinal = ResponseRuleEnforcer.sanitizeForMinimalChat(enforcedText)
                let paragraphs = cleanFinal.components(separatedBy: "\n\n").filter { !$0.isEmpty }
                let finalCue = TeleprompterCue(
                    questionText: cleaned,
                    competency: competency,
                    competencyLabel: competency.displayName,
                    opener: paragraphs.first ?? cleanFinal,
                    beats: Array(paragraphs.dropFirst()),
                    rawText: cleanFinal,
                    isStreaming: false,
                    latencyMs: elapsed
                )
                self.currentCue = finalCue
                if let idx = self.chatTurns.firstIndex(where: { $0.id == turnID }) {
                    self.chatTurns[idx].response = cleanFinal
                    self.chatTurns[idx].isStreaming = false
                    if competency == .behavioral {
                        if let used = StoryMatcher.storyUsed(in: cleanFinal, candidates: payload.matchedContext.topStories) {
                            self.chatTurns[idx].storyNote = "Based on: \(used.title)"
                        } else {
                            self.chatTurns[idx].storyNote = "⚠︎ Doesn't match any of your stories. Tell a real one."
                        }
                    }
                }
                self.recordCueInSession(finalCue)
                self.statusText = report.passed ? "\(elapsed)ms" : "\(elapsed)ms · tuned"
            } catch is CancellationError {
                // Superseded by newer question
            } catch {
                self.currentCue = instantCue
                if let idx = self.chatTurns.firstIndex(where: { $0.id == turnID }) {
                    if self.chatTurns[idx].response.isEmpty {
                        self.chatTurns[idx].response = instantCue.displayText
                    }
                    self.chatTurns[idx].isStreaming = false
                }
                self.recordCueInSession(instantCue)
                self.errorMessage = error.localizedDescription
                self.statusText = "Offline fallback"
            }
        }
    }

    public func formattedTimestamp(for date: Date) -> String {
        currentSession.formattedTimestamp(for: date)
    }

    public func copyTranscriptToClipboard() {
        let payload = currentSession.formattedTranscript()
        guard !payload.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(payload, forType: .string)
        copiedTranscriptToast = true
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            self?.copiedTranscriptToast = false
        }
    }

    private func latestInterviewerQuestionCandidate() -> String {
        let combined = TranscriptUtils.combine(buffer: pendingQuestionBuffer, partial: liveInterviewerPartial)
        if !combined.isEmpty {
            return combined
        }
        if let lastInterviewer = currentSession.entries.last(where: { $0.isInterviewer }) {
            return lastInterviewer.text
        }
        if settings.audioCaptureMode == .micOnly, !liveCandidatePartial.isEmpty {
            return liveCandidatePartial
        }
        return currentSession.entries.last?.text ?? ""
    }

    private func handleTranscriptUpdate(text: String, role: AudioChannelRole, isFinal: Bool) {
        let trimmed = TranscriptUtils.cleanWhisperNoise(text)
        guard !trimmed.isEmpty else { return }

        let treatMicAsInterviewer = (settings.audioCaptureMode == .micOnly && role == .microphone)
        let isInterviewerSpeaker = (role == .systemAudio) || treatMicAsInterviewer

        if isInterviewerSpeaker {
            if isFinal {
                liveInterviewerPartial = ""
                appendTranscript(speaker: "Interviewer", isInterviewer: true, text: trimmed)
                pendingQuestionBuffer = combineQuestionBuffer(existing: pendingQuestionBuffer, addition: trimmed)
                scheduleAutoCueCheck()
            } else {
                guard trimmed != liveInterviewerPartial else { return }
                liveInterviewerPartial = trimmed
                scheduleAutoCueCheck()
            }
        } else {
            // Suppress speaker-bleed echo when user isn't wearing headphones
            let recentInterviewer = currentSession.entries.filter(\.isInterviewer).suffix(4).map(\.text)
            if isFinal {
                liveCandidatePartial = ""
                guard !TranscriptUtils.isAcousticEcho(micUtterance: trimmed, recentInterviewerTexts: Array(recentInterviewer)) else {
                    return
                }
                appendTranscript(speaker: "You", isInterviewer: false, text: trimmed)
                pendingQuestionBuffer = ""
                silenceDebounceTask?.cancel()
            } else {
                if !TranscriptUtils.isAcousticEcho(micUtterance: trimmed, recentInterviewerTexts: Array(recentInterviewer)) {
                    liveCandidatePartial = trimmed
                }
            }
        }
    }

    private func combineQuestionBuffer(existing: String, addition: String) -> String {
        let joined = TranscriptUtils.combine(buffer: existing, partial: addition)
        let words = joined.split(whereSeparator: { $0.isWhitespace })
        if words.count > 65 {
            return words.suffix(65).joined(separator: " ")
        }
        return joined
    }

    private func scheduleAutoCueCheck() {
        silenceDebounceTask?.cancel()
        guard settings.autoDetectQuestions else { return }
        // Always honor the user's silence delay; a question-shaped phrase is not
        // proof the speaker has finished, so it no longer shortens the wait.
        let triggerSeconds = max(0.45, settings.silenceTriggerSeconds)
        let delayNs = UInt64(triggerSeconds * 1_000_000_000)

        silenceDebounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: delayNs)
            guard !Task.isCancelled, let self else { return }
            let candidate = self.latestInterviewerQuestionCandidate()
            guard !candidate.isEmpty,
                  candidate != self.lastTriggeredUtterance,
                  QuestionDetector.shouldAutoTrigger(utterance: candidate) else {
                return
            }
            self.pendingQuestionBuffer = ""
            self.generateCue(for: candidate, isFollowUp: false)
        }
    }

    private func appendTranscript(speaker: String, isInterviewer: Bool, text: String) {
        if currentSession.endedAt != nil {
            currentSession.endedAt = nil
        }
        let entry = TranscriptEntry(speaker: speaker, isInterviewer: isInterviewer, text: text)
        currentSession.entries.append(entry)
        currentSession.updatedAt = Date()
        scheduleSessionSave()
    }

    private func recordCueInSession(_ cue: TeleprompterCue) {
        let record = SavedCueRecord(from: cue)
        currentSession.cues.append(record)
        currentSession.updatedAt = Date()
        scheduleSessionSave()
    }

    private func scheduleSessionSave() {
        sessionSaveTask?.cancel()
        guard !settings.disableSessionHistory else { return }
        sessionSaveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled, let self else { return }
            self.persistCurrentSessionNow()
        }
    }

    private func persistCurrentSessionNow() {
        guard !settings.disableSessionHistory else { return }
        guard !currentSession.entries.isEmpty || !currentSession.cues.isEmpty else { return }
        do {
            try sessionStore.save(currentSession)
            savedSessions = sessionStore.listSessions()
        } catch {
            // Avoid interrupting live interview UI unless fatal
        }
    }

    private func handleRecoverableAudioDisconnect(error: String, recoverable: Bool) {
        isListening = false
        systemAudioLevel = 0
        micAudioLevel = 0

        guard shouldKeepListening, recoverable, reconnectAttempts < 5 else {
            shouldKeepListening = false
            endActivityAssertion()
            errorMessage = error
            statusText = "Audio stopped"
            return
        }

        reconnectAttempts += 1
        let attempt = reconnectAttempts
        statusText = "Reconnecting audio (\(attempt)/5)..."
        reconnectTask?.cancel()
        reconnectTask = Task { [weak self] in
            let delayNs = UInt64(600_000_000 * attempt)
            try? await Task.sleep(nanoseconds: delayNs)
            guard !Task.isCancelled, let self, self.shouldKeepListening else { return }
            await self.audioCapture.stop()
            self.systemTranscriber.stop()
            self.micTranscriber.stop()
            await self.startListening()
        }
    }

    private func beginActivityAssertion() {
        guard audioActivityAssertion == nil else { return }
        audioActivityAssertion = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Live interview audio capture and transcription"
        )
    }

    private func endActivityAssertion() {
        if let assertion = audioActivityAssertion {
            ProcessInfo.processInfo.endActivity(assertion)
            audioActivityAssertion = nil
        }
    }

    private func buildPMVocabulary() -> [String] {
        var words: [String] = [
            "North Star", "DAU", "MAU", "WAU", "CTR", "CAC", "LTV", "ARPU",
            "retention", "activation", "onboarding", "funnel", "cohort", "guardrail",
            "Product Sense", "JTBD", "Jobs to be Done", "TAM", "SAM", "SOM",
            "A/B test", "Mixpanel", "Amplitude", "SQL", "PRD", "MVP",
            "roadmap", "monetization", "churn", "stickiness", "user persona"
        ]
        if !profile.targetCompany.isEmpty && !profile.targetCompany.hasPrefix("[") {
            words.append(profile.targetCompany)
        }
        for project in profile.projects where !project.name.hasPrefix("[") {
            words.append(project.name)
        }
        return words
    }
}

extension TeleprompterController: CallAudioCaptureDelegate {
    nonisolated public func callAudioDidReceive(sampleBuffer: CMSampleBuffer, role: AudioChannelRole, pcm16: [Int16], rms: Float) {
        let wrapped = UncheckedSampleBuffer(sampleBuffer)
        switch role {
        case .systemAudio:
            systemTranscriber.ingest(sampleBuffer: wrapped, pcm16: pcm16, rms: rms)
        case .microphone:
            micTranscriber.ingest(sampleBuffer: wrapped, pcm16: pcm16, rms: rms)
        }
        Task { @MainActor [weak self] in
            guard let self else { return }
            switch role {
            case .systemAudio: self.systemAudioLevel = rms
            case .microphone: self.micAudioLevel = rms
            }
        }
    }

    nonisolated public func callAudioDidReceive(pcmBuffer: AVAudioPCMBuffer, role: AudioChannelRole, pcm16: [Int16], rms: Float) {
        let wrapped = UncheckedPCMBuffer(pcmBuffer)
        switch role {
        case .systemAudio:
            systemTranscriber.ingest(pcmBuffer: wrapped, pcm16: pcm16, rms: rms)
        case .microphone:
            micTranscriber.ingest(pcmBuffer: wrapped, pcm16: pcm16, rms: rms)
        }
        Task { @MainActor [weak self] in
            guard let self else { return }
            switch role {
            case .systemAudio: self.systemAudioLevel = rms
            case .microphone: self.micAudioLevel = rms
            }
        }
    }

    nonisolated public func callAudioDidFail(error: String, recoverable: Bool) {
        Task { @MainActor [weak self] in
            self?.handleRecoverableAudioDisconnect(error: error, recoverable: recoverable)
        }
    }

    nonisolated public func callAudioDidWarn(message: String) {
        Task { @MainActor [weak self] in
            self?.errorMessage = message
        }
    }
}

/// One scroll-hotkey press. The id makes repeated presses of the same key distinct.
public struct AnswerScrollRequest: Equatable, Sendable {
    public let id = UUID()
    public let lines: Int
}

extension TeleprompterController: SpeechTranscriberDelegate {
    nonisolated public func transcriberDidUpdatePartial(text: String, role: AudioChannelRole) {
        Task { @MainActor [weak self] in
            self?.handleTranscriptUpdate(text: text, role: role, isFinal: false)
        }
    }

    nonisolated public func transcriberDidFinalize(text: String, role: AudioChannelRole) {
        Task { @MainActor [weak self] in
            self?.handleTranscriptUpdate(text: text, role: role, isFinal: true)
        }
    }

    nonisolated public func transcriberDidEncounterError(message: String) {
        Task { @MainActor [weak self] in
            self?.errorMessage = message
        }
    }
}

