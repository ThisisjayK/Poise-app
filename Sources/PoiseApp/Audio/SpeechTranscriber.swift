@preconcurrency import AVFoundation
@preconcurrency import CoreMedia
import Foundation
import PoiseCore
@preconcurrency import Speech

public protocol SpeechTranscriberDelegate: AnyObject, Sendable {
    func transcriberDidUpdatePartial(text: String, role: AudioChannelRole)
    func transcriberDidFinalize(text: String, role: AudioChannelRole)
    func transcriberDidEncounterError(message: String)
}

public struct UncheckedSampleBuffer: @unchecked Sendable {
    public let buffer: CMSampleBuffer
    public init(_ buffer: CMSampleBuffer) { self.buffer = buffer }
}

public struct UncheckedPCMBuffer: @unchecked Sendable {
    public let buffer: AVAudioPCMBuffer
    public init(_ buffer: AVAudioPCMBuffer) { self.buffer = buffer }
}

/// Manages dual-channel transcription (System Audio = Interviewer, Microphone = Candidate)
/// using guarded rolling Apple SFSpeechRecognizer sessions or VAD-chunked Whisper transcription.
public final class SpeechTranscriber: @unchecked Sendable {
    public weak var delegate: SpeechTranscriberDelegate?

    private let role: AudioChannelRole
    private let queue = DispatchQueue(label: "com.personal.poise.transcriber")
    private let whisperClient = WhisperClient()
    private let geminiLive = GeminiLiveClient()
    private let deepgram = DeepgramClient()

    private var settings = AppSettings()
    private var contextualStrings: [String] = []
    private var isRunning = false

    // Apple Speech rolling state
    private var recognizer: SFSpeechRecognizer?
    private var activeRequest: SFSpeechAudioBufferRecognitionRequest?
    private var activeTask: SFSpeechRecognitionTask?
    private var activeSessionToken: UUID?
    private var lastPartialText = ""
    private var sessionStartedAt = Date()
    private var consecutiveErrors = 0
    private var forceOfflineFallback = false
    private var pendingRestartWork: DispatchWorkItem?

    // Whisper VAD chunk state
    private var whisperBuffer: [Int16] = []
    private var speechDetectedInChunk = false
    private var lastVoiceAt = Date()
    private var isUploadingChunk = false

    public init(role: AudioChannelRole) {
        self.role = role
        self.recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    }

    public func start(settings: AppSettings, contextualStrings: [String]) {
        queue.async { [weak self] in
            guard let self else { return }
            self.settings = settings
            self.contextualStrings = Array(contextualStrings.prefix(80))
            self.isRunning = true
            self.consecutiveErrors = 0
            self.forceOfflineFallback = false
            self.pendingRestartWork?.cancel()
            self.pendingRestartWork = nil
            self.whisperBuffer.removeAll()
            self.speechDetectedInChunk = false

            if settings.sttProvider == .appleSpeech {
                self.startAppleSpeechSession()
            } else if settings.sttProvider == .deepgram {
                self.startDeepgramSession()
            } else if settings.sttProvider == .geminiLive {
                self.startGeminiLiveSession()
            }
        }
    }

    public func updateSettings(_ settings: AppSettings) {
        queue.async { [weak self] in
            self?.settings = settings
        }
    }

    public func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            self.isRunning = false
            self.pendingRestartWork?.cancel()
            self.pendingRestartWork = nil
            self.tearDownAppleSession(commitPartial: true)
            self.deepgram.stop()
            self.geminiLive.stop()
            self.whisperBuffer.removeAll()
            self.speechDetectedInChunk = false
        }
    }

    public func ingest(sampleBuffer: UncheckedSampleBuffer, pcm16: [Int16], rms: Float) {
        queue.async { [weak self] in
            guard let self, self.isRunning else { return }
            switch self.settings.sttProvider {
            case .appleSpeech:
                self.rotateAppleSessionIfNeeded()
                if let nativeBuffer = AudioBufferUtils.make16kHzInt16PCMBuffer(from: pcm16) {
                    self.activeRequest?.append(nativeBuffer)
                } else {
                    self.activeRequest?.appendAudioSampleBuffer(sampleBuffer.buffer)
                }
            case .deepgram:
                self.deepgram.appendPCM16(pcm16)
            case .geminiLive:
                self.geminiLive.appendPCM16(pcm16, rms: rms)
            case .localWhisperCLI, .openAIWhisper, .groqWhisper:
                self.ingestForWhisper(pcm16: pcm16, rms: rms)
            }
        }
    }

    public func ingest(pcmBuffer: UncheckedPCMBuffer, pcm16: [Int16], rms: Float) {
        queue.async { [weak self] in
            guard let self, self.isRunning else { return }
            switch self.settings.sttProvider {
            case .appleSpeech:
                self.rotateAppleSessionIfNeeded()
                if let nativeBuffer = AudioBufferUtils.make16kHzInt16PCMBuffer(from: pcm16) {
                    self.activeRequest?.append(nativeBuffer)
                } else {
                    self.activeRequest?.append(pcmBuffer.buffer)
                }
            case .deepgram:
                self.deepgram.appendPCM16(pcm16)
            case .geminiLive:
                self.geminiLive.appendPCM16(pcm16, rms: rms)
            case .localWhisperCLI, .openAIWhisper, .groqWhisper:
                self.ingestForWhisper(pcm16: pcm16, rms: rms)
            }
        }
    }

    private func startDeepgramSession() {
        let role = self.role
        deepgram.onPartial = { [weak self] text in
            self?.delegate?.transcriberDidUpdatePartial(text: text, role: role)
        }
        deepgram.onFinal = { [weak self] text in
            self?.delegate?.transcriberDidFinalize(text: text, role: role)
        }
        deepgram.onError = { [weak self] msg in
            self?.delegate?.transcriberDidEncounterError(message: msg)
        }
        deepgram.start(apiKey: settings.deepgramAPIKey, customVocabulary: contextualStrings)
    }

    private func startGeminiLiveSession() {
        let role = self.role
        geminiLive.onPartial = { [weak self] text in
            self?.delegate?.transcriberDidUpdatePartial(text: text, role: role)
        }
        geminiLive.onFinal = { [weak self] text in
            self?.delegate?.transcriberDidFinalize(text: text, role: role)
        }
        geminiLive.onError = { [weak self] msg in
            self?.delegate?.transcriberDidEncounterError(message: msg)
        }
        geminiLive.start(apiKey: settings.geminiAPIKey, customVocabulary: contextualStrings)
    }

    private func startAppleSpeechSession() {
        guard isRunning else { return }
        if recognizer == nil {
            recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        }
        guard let recognizer, recognizer.isAvailable else {
            scheduleRestartAfterBackoff()
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.addsPunctuation = true
        request.contextualStrings = contextualStrings
        if (settings.requiresOnDeviceSpeech || forceOfflineFallback) && recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }

        let sessionToken = UUID()
        self.activeSessionToken = sessionToken
        self.activeRequest = request
        self.lastPartialText = ""
        self.sessionStartedAt = Date()

        self.activeTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            self.queue.async {
                // Ignore stale callbacks from previously canceled recognition tasks
                guard self.isRunning, self.activeSessionToken == sessionToken else { return }

                if let result {
                    self.consecutiveErrors = 0
                    let transcript = result.bestTranscription.formattedString.trimmingCharacters(in: .whitespacesAndNewlines)
                    if result.isFinal {
                        self.lastPartialText = ""
                        if !transcript.isEmpty {
                            self.delegate?.transcriberDidFinalize(text: transcript, role: self.role)
                        }
                        self.restartAppleSessionImmediately()
                    } else if !transcript.isEmpty {
                        self.lastPartialText = transcript
                        self.delegate?.transcriberDidUpdatePartial(text: transcript, role: self.role)
                    }
                } else if let error {
                    let nsErr = error as NSError
                    let age = Date().timeIntervalSince(self.sessionStartedAt)

                    // 216 = request intentionally canceled by teardown
                    if nsErr.code == 216 {
                        return
                    }

                    // 1110 = no speech detected during silence; only restart immediately if session ran long enough
                    if nsErr.code == 1110 {
                        self.consecutiveErrors = 0
                        if age >= 2.0 {
                            self.restartAppleSessionImmediately()
                        } else {
                            self.scheduleRestartAfterBackoff()
                        }
                        return
                    }

                    // Guard against macOS localspeechrecognition (kLSRErrorDomain) crash loops when on-device assets are missing
                    if nsErr.domain == "kLSRErrorDomain" {
                        self.forceOfflineFallback = false
                        self.consecutiveErrors += 1
                        if self.consecutiveErrors == 2 {
                            self.delegate?.transcriberDidEncounterError(
                                message: "macOS Apple Speech XPC failed (missing Dictation asset). Enable macOS Dictation or switch Transcription to Gemini Live / Deepgram Nova-3."
                            )
                        }
                        self.scheduleRestartAfterBackoff()
                        return
                    }

                    if nsErr.domain == NSURLErrorDomain, recognizer.supportsOnDeviceRecognition {
                        self.forceOfflineFallback = true
                    }
                    self.consecutiveErrors += 1
                    if self.consecutiveErrors <= 2 {
                        self.delegate?.transcriberDidEncounterError(message: error.localizedDescription)
                    }
                    self.scheduleRestartAfterBackoff()
                }
            }
        }
    }

    private func rotateAppleSessionIfNeeded() {
        // Apple speech tasks cap around 60s; rotate cleanly at 45s
        if activeRequest != nil, Date().timeIntervalSince(sessionStartedAt) >= 45 {
            restartAppleSessionImmediately()
        }
    }

    private func restartAppleSessionImmediately() {
        tearDownAppleSession(commitPartial: true)
        if isRunning && settings.sttProvider == .appleSpeech {
            startAppleSpeechSession()
        }
    }

    private func scheduleRestartAfterBackoff() {
        tearDownAppleSession(commitPartial: true)
        guard isRunning, settings.sttProvider == .appleSpeech else { return }

        pendingRestartWork?.cancel()
        let baseDelay = max(0.8, 0.5 * pow(1.8, Double(max(0, consecutiveErrors - 1))))
        let delay = min(6.0, baseDelay)
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRunning, self.settings.sttProvider == .appleSpeech else { return }
            self.startAppleSpeechSession()
        }
        pendingRestartWork = work
        queue.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func tearDownAppleSession(commitPartial: Bool) {
        if commitPartial {
            let committed = lastPartialText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !committed.isEmpty {
                delegate?.transcriberDidFinalize(text: committed, role: role)
            }
        }
        lastPartialText = ""
        activeSessionToken = nil
        activeRequest?.endAudio()
        activeTask?.cancel()
        activeRequest = nil
        activeTask = nil
    }

    private func ingestForWhisper(pcm16: [Int16], rms: Float) {
        guard !pcm16.isEmpty else { return }
        let now = Date()
        if rms > 0.045 {
            speechDetectedInChunk = true
            lastVoiceAt = now
        }

        if speechDetectedInChunk {
            whisperBuffer.append(contentsOf: pcm16)
            // Guard memory if network upload stalls
            let hardCap = 16_000 * 20
            if whisperBuffer.count > hardCap {
                whisperBuffer.removeFirst(whisperBuffer.count - hardCap)
            }
        } else {
            // Keep ~0.4s rolling pre-roll so word beginnings aren't clipped
            whisperBuffer.append(contentsOf: pcm16)
            if whisperBuffer.count > 6_400 {
                whisperBuffer.removeFirst(whisperBuffer.count - 6_400)
            }
        }

        flushWhisperIfReady(now: now)
    }

    private func flushWhisperIfReady(now: Date) {
        let silenceElapsed = now.timeIntervalSince(lastVoiceAt)
        let maxChunkSamples = 16_000 * 10
        let shouldFlush = speechDetectedInChunk && !isUploadingChunk && (
            (silenceElapsed >= 0.95 && whisperBuffer.count >= 8_000) ||
            whisperBuffer.count >= maxChunkSamples
        )

        guard shouldFlush else { return }

        let samples = whisperBuffer
        whisperBuffer.removeAll()
        speechDetectedInChunk = false
        isUploadingChunk = true
        let currentSettings = settings

        Task { [weak self] in
            guard let self else { return }
            let wav = WAVEncoder.encodePCM16Mono(samples: samples, sampleRate: 16_000)
            do {
                let rawText = try await self.whisperClient.transcribeWAV(
                    wavData: wav,
                    provider: currentSettings.sttProvider,
                    settings: currentSettings
                )
                let cleaned = TranscriptUtils.cleanWhisperNoise(rawText)
                if !cleaned.isEmpty {
                    self.delegate?.transcriberDidFinalize(text: cleaned, role: self.role)
                }
            } catch {
                self.delegate?.transcriberDidEncounterError(message: error.localizedDescription)
            }
            self.queue.async {
                self.isUploadingChunk = false
                if self.isRunning {
                    self.flushWhisperIfReady(now: Date())
                }
            }
        }
    }
}
