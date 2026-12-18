import Foundation

public struct GeminiLiveEvent: Equatable, Sendable {
    public let transcriptDelta: String?
    public let isInterim: Bool
    public let isTurnComplete: Bool
    public let isSetupComplete: Bool

    public init(
        transcriptDelta: String?,
        isInterim: Bool = false,
        isTurnComplete: Bool,
        isSetupComplete: Bool
    ) {
        self.transcriptDelta = transcriptDelta
        self.isInterim = isInterim
        self.isTurnComplete = isTurnComplete
        self.isSetupComplete = isSetupComplete
    }
}

public final class GeminiLiveClient: @unchecked Sendable {
    private let session: URLSession
    private let queue = DispatchQueue(label: "com.personal.poise.geminilive")

    private var webSocketTask: URLSessionWebSocketTask?
    private var apiKey: String = ""
    private var vocabulary: [String] = []
    private var isRunning = false
    private var isReady = false
    private var connectedAt = Date()
    private var pcmQueue: [Int16] = []
    private var currentTurnTranscript = ""
    private var lastVoiceAt = Date()
    private var silenceFlushWork: DispatchWorkItem?

    public var onPartial: (@Sendable (String) -> Void)?
    public var onFinal: (@Sendable (String) -> Void)?
    public var onError: (@Sendable (String) -> Void)?

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func start(apiKey: String, customVocabulary: [String]) {
        queue.async { [weak self] in
            guard let self else { return }
            self.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            self.vocabulary = Array(customVocabulary.prefix(800))
            self.isRunning = true
            self.pcmQueue.removeAll()
            self.currentTurnTranscript = ""
            self.connect()
        }
    }

    public func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            self.isRunning = false
            self.silenceFlushWork?.cancel()
            self.silenceFlushWork = nil
            self.flushCurrentTurnLocked()
            self.tearDownSocketLocked()
            self.pcmQueue.removeAll()
        }
    }

    public func appendPCM16(_ samples: [Int16], rms: Float) {
        guard !samples.isEmpty else { return }
        queue.async { [weak self] in
            guard let self, self.isRunning else { return }

            if rms > 0.035 {
                self.lastVoiceAt = Date()
                self.scheduleSilenceFinalizeLocked()
            }

            // Rotate before Gemini Live's 10-minute WebSocket limit
            if self.isReady, Date().timeIntervalSince(self.connectedAt) >= 510 {
                self.flushCurrentTurnLocked()
                self.tearDownSocketLocked()
                self.connect()
            }

            self.pcmQueue.append(contentsOf: samples)
            // Cap buffered audio during reconnects
            if self.pcmQueue.count > 48_000 {
                self.pcmQueue.removeFirst(self.pcmQueue.count - 48_000)
            }

            // Send ~100ms frames (1,600 samples at 16 kHz) for lower live latency
            guard self.isReady, self.pcmQueue.count >= 1_600 else { return }
            let chunk = self.pcmQueue
            self.pcmQueue.removeAll(keepingCapacity: true)
            self.sendAudioChunkLocked(chunk)
        }
    }

    private func connect() {
        guard isRunning, !apiKey.isEmpty else {
            if apiKey.isEmpty {
                onError?("Add your Gemini API key in Settings to use Gemini Live transcription.")
            }
            return
        }

        guard let url = Self.websocketURL(apiKey: apiKey) else { return }
        let task = session.webSocketTask(with: url)
        self.webSocketTask = task
        self.isReady = false
        self.connectedAt = Date()
        task.resume()

        if let setupJSON = Self.buildSetupPayload(customVocabulary: vocabulary) {
            task.send(.string(setupJSON)) { [weak self] error in
                guard let self else { return }
                if let error {
                    self.queue.async {
                        if self.isRunning {
                            self.onError?("Gemini Live setup error: \(error.localizedDescription)")
                        }
                    }
                }
            }
        }

        receiveLoop(for: task)
    }

    private func receiveLoop(for task: URLSessionWebSocketTask) {
        task.receive { [weak self] result in
            guard let self else { return }
            self.queue.async { [weak self] in
                guard let self, self.isRunning, self.webSocketTask === task else { return }

                switch result {
                case .success(let message):
                    let rawData: Data?
                    switch message {
                    case .string(let s): rawData = s.data(using: .utf8)
                    case .data(let d): rawData = d
                    @unknown default: rawData = nil
                    }

                    if let rawData, let event = Self.parseServerMessage(rawData) {
                        if event.isSetupComplete {
                            self.isReady = true
                        }
                        if let delta = event.transcriptDelta, !delta.isEmpty {
                            let merged = Self.mergeTranscriptDelta(existing: self.currentTurnTranscript, delta: delta)
                            self.currentTurnTranscript = merged
                            if event.isInterim && !event.isTurnComplete {
                                self.onPartial?(merged)
                                self.scheduleSilenceFinalizeLocked()
                            } else {
                                // Finalized transcription turn from Gemini Live
                                self.silenceFlushWork?.cancel()
                                self.currentTurnTranscript = ""
                                self.onFinal?(merged)
                            }
                        } else if event.isTurnComplete {
                            self.silenceFlushWork?.cancel()
                            self.flushCurrentTurnLocked()
                        }
                    }
                    self.receiveLoop(for: task)

                case .failure(let error):
                    self.tearDownSocketLocked()
                    if self.isRunning {
                        self.onError?("Gemini Live reconnecting: \(error.localizedDescription)")
                        self.queue.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                            guard let self, self.isRunning else { return }
                            self.connect()
                        }
                    }
                }
            }
        }
    }

    private func sendAudioChunkLocked(_ samples: [Int16]) {
        guard let task = webSocketTask, let json = Self.buildAudioPayload(samples: samples) else { return }
        task.send(.string(json)) { _ in }
    }

    private func scheduleSilenceFinalizeLocked() {
        silenceFlushWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRunning else { return }
            if Date().timeIntervalSince(self.lastVoiceAt) >= 1.0 {
                self.flushCurrentTurnLocked()
            }
        }
        silenceFlushWork = work
        queue.asyncAfter(deadline: .now() + 1.15, execute: work)
    }

    private func flushCurrentTurnLocked() {
        let final = currentTurnTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        currentTurnTranscript = ""
        if !final.isEmpty {
            onFinal?(final)
        }
    }

    private func tearDownSocketLocked() {
        isReady = false
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
    }

    // MARK: - Protocol Helpers (Testable)

    public static func websocketURL(apiKey: String) -> URL? {
        var components = URLComponents(string: "wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent")
        components?.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        return components?.url
    }

    public static func buildSetupPayload(customVocabulary: [String]) -> String? {
        var transcriptionConfig: [String: Any] = [
            "languageCodes": ["en-US"],
            "mode": "SMART"
        ]
        let vocab = Array(customVocabulary.filter { !$0.isEmpty }.prefix(800))
        if !vocab.isEmpty {
            transcriptionConfig["customVocabulary"] = vocab
        }

        let obj: [String: Any] = [
            "setup": [
                "model": "models/gemini-transcribe-live-1",
                "generationConfig": [
                    "responseModalities": ["TEXT"]
                ],
                "inputAudioTranscription": transcriptionConfig
            ]
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: obj, options: [.withoutEscapingSlashes]),
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }

    public static func buildAudioPayload(samples: [Int16]) -> String? {
        let byteData = samples.withUnsafeBufferPointer { ptr -> Data in
            guard let base = ptr.baseAddress else { return Data() }
            return Data(bytes: base, count: samples.count * MemoryLayout<Int16>.size)
        }
        let obj: [String: Any] = [
            "realtimeInput": [
                "audio": [
                    "data": byteData.base64EncodedString(),
                    "mimeType": "audio/pcm;rate=16000"
                ]
            ]
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: obj, options: [.withoutEscapingSlashes]),
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }

    public static func parseServerMessage(_ data: Data) -> GeminiLiveEvent? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        let isSetupComplete = obj["setupComplete"] != nil
        var delta: String?
        var isInterim = false
        var isTurnComplete = false

        if let voiceActivity = obj["voiceActivity"] as? [String: Any],
           let activityType = voiceActivity["type"] as? String,
           activityType == "ACTIVITY_END" {
            isTurnComplete = true
        }

        if let serverContent = obj["serverContent"] as? [String: Any] {
            if let turnComplete = serverContent["turnComplete"] as? Bool, turnComplete {
                isTurnComplete = true
            }
            if let generationComplete = serverContent["generationComplete"] as? Bool, generationComplete {
                isTurnComplete = true
            }
            if let inputTranscription = serverContent["inputTranscription"] as? [String: Any],
               let text = inputTranscription["text"] as? String {
                delta = text
                isInterim = false
                isTurnComplete = true
            } else if let interim = serverContent["interimInputTranscription"] as? [String: Any],
                      let text = interim["text"] as? String {
                delta = text
                isInterim = true
            }
        }
        return GeminiLiveEvent(
            transcriptDelta: delta,
            isInterim: isInterim,
            isTurnComplete: isTurnComplete,
            isSetupComplete: isSetupComplete
        )
    }

    public static func mergeTranscriptDelta(existing: String, delta: String) -> String {
        let cleanDelta = delta.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanDelta.isEmpty { return existing }
        if existing.isEmpty { return cleanDelta }
        if cleanDelta.lowercased().hasPrefix(existing.lowercased()) {
            return cleanDelta
        }
        if existing.hasSuffix(" ") || cleanDelta.hasPrefix(",") || cleanDelta.hasPrefix(".") || cleanDelta.hasPrefix("?") {
            return existing + cleanDelta
        }
        return existing + " " + cleanDelta
    }
}
