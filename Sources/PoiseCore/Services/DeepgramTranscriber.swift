import Foundation

public struct DeepgramEvent: Equatable, Sendable {
    public let transcript: String
    public let isFinalSegment: Bool
    public let isSpeechEnd: Bool
    public let isUtteranceEnd: Bool

    public init(
        transcript: String,
        isFinalSegment: Bool,
        isSpeechEnd: Bool,
        isUtteranceEnd: Bool
    ) {
        self.transcript = transcript
        self.isFinalSegment = isFinalSegment
        self.isSpeechEnd = isSpeechEnd
        self.isUtteranceEnd = isUtteranceEnd
    }
}

public final class DeepgramClient: @unchecked Sendable {
    private let session: URLSession
    private let queue = DispatchQueue(label: "com.personal.poise.deepgram")

    private var webSocketTask: URLSessionWebSocketTask?
    private var apiKey: String = ""
    private var keyterms: [String] = []
    private var isRunning = false
    private var pcmQueue: [Int16] = []
    private var committedSegments: [String] = []
    private var lastFrameSentAt = Date()
    private var keepAliveWork: DispatchWorkItem?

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
            self.keyterms = Array(customVocabulary.filter { !$0.isEmpty }.prefix(25))
            self.isRunning = true
            self.pcmQueue.removeAll()
            self.committedSegments.removeAll()
            self.connect()
        }
    }

    public func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            self.isRunning = false
            self.keepAliveWork?.cancel()
            self.keepAliveWork = nil
            self.flushCommittedLocked()
            self.tearDownSocketLocked()
            self.pcmQueue.removeAll()
        }
    }

    public func appendPCM16(_ samples: [Int16]) {
        guard !samples.isEmpty else { return }
        queue.async { [weak self] in
            guard let self, self.isRunning else { return }

            self.pcmQueue.append(contentsOf: samples)
            if self.pcmQueue.count > 48_000 {
                self.pcmQueue.removeFirst(self.pcmQueue.count - 48_000)
            }

            // Stream 100ms chunks (1,600 samples at 16 kHz) for ~300ms transcription latency
            guard self.webSocketTask != nil, self.pcmQueue.count >= 1_600 else { return }
            let chunk = self.pcmQueue
            self.pcmQueue.removeAll(keepingCapacity: true)
            self.sendPCMFrameLocked(chunk)
        }
    }

    private func connect() {
        guard isRunning, !apiKey.isEmpty else {
            if apiKey.isEmpty {
                onError?("Add your Deepgram API key in Settings to use Deepgram Nova-3 streaming.")
            }
            return
        }

        guard let request = Self.websocketRequest(apiKey: apiKey, keyterms: keyterms) else { return }
        let task = session.webSocketTask(with: request)
        self.webSocketTask = task
        self.lastFrameSentAt = Date()
        task.resume()
        scheduleKeepAliveLocked()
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
                        if event.isUtteranceEnd {
                            self.flushCommittedLocked()
                        } else if !event.transcript.isEmpty {
                            if event.isFinalSegment {
                                self.committedSegments.append(event.transcript)
                                let combined = self.committedSegments.joined(separator: " ")
                                if event.isSpeechEnd {
                                    self.committedSegments.removeAll()
                                    self.onFinal?(combined)
                                } else {
                                    self.onPartial?(combined)
                                }
                            } else {
                                let interim = (self.committedSegments + [event.transcript]).joined(separator: " ")
                                self.onPartial?(interim)
                            }
                        } else if event.isSpeechEnd {
                            self.flushCommittedLocked()
                        }
                    }
                    self.receiveLoop(for: task)

                case .failure(let error):
                    self.tearDownSocketLocked()
                    if self.isRunning {
                        self.onError?("Deepgram reconnecting: \(error.localizedDescription)")
                        self.queue.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                            guard let self, self.isRunning else { return }
                            self.connect()
                        }
                    }
                }
            }
        }
    }

    private func sendPCMFrameLocked(_ samples: [Int16]) {
        guard let task = webSocketTask else { return }
        let data = Self.pcm16Data(from: samples)
        lastFrameSentAt = Date()
        task.send(.data(data)) { _ in }
    }

    private func scheduleKeepAliveLocked() {
        keepAliveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRunning, let task = self.webSocketTask else { return }
            if Date().timeIntervalSince(self.lastFrameSentAt) >= 5.0 {
                task.send(.string("{\"type\":\"KeepAlive\"}")) { _ in }
            }
            self.scheduleKeepAliveLocked()
        }
        keepAliveWork = work
        queue.asyncAfter(deadline: .now() + 6.0, execute: work)
    }

    private func flushCommittedLocked() {
        guard !committedSegments.isEmpty else { return }
        let final = committedSegments.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        committedSegments.removeAll()
        if !final.isEmpty {
            onFinal?(final)
        }
    }

    private func tearDownSocketLocked() {
        keepAliveWork?.cancel()
        keepAliveWork = nil
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
    }

    // MARK: - Protocol Helpers (Testable)

    public static func websocketRequest(apiKey: String, keyterms: [String] = []) -> URLRequest? {
        var components = URLComponents(string: "wss://api.deepgram.com/v1/listen")
        var items: [URLQueryItem] = [
            URLQueryItem(name: "model", value: "nova-3"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "encoding", value: "linear16"),
            URLQueryItem(name: "sample_rate", value: "16000"),
            URLQueryItem(name: "channels", value: "1"),
            URLQueryItem(name: "interim_results", value: "true"),
            URLQueryItem(name: "smart_format", value: "true"),
            URLQueryItem(name: "punctuate", value: "true"),
            URLQueryItem(name: "endpointing", value: "350"),
            URLQueryItem(name: "utterance_end_ms", value: "900"),
            URLQueryItem(name: "vad_events", value: "true")
        ]
        for term in keyterms.prefix(15) {
            let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                items.append(URLQueryItem(name: "keyterm", value: trimmed))
            }
        }
        components?.queryItems = items
        guard let url = components?.url else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue("Token \(apiKey)", forHTTPHeaderField: "Authorization")
        return req
    }

    public static func pcm16Data(from samples: [Int16]) -> Data {
        samples.withUnsafeBufferPointer { ptr -> Data in
            guard let base = ptr.baseAddress else { return Data() }
            return Data(bytes: base, count: samples.count * MemoryLayout<Int16>.size)
        }
    }

    public static func parseServerMessage(_ data: Data) -> DeepgramEvent? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = obj["type"] as? String else {
            return nil
        }

        if type == "UtteranceEnd" {
            return DeepgramEvent(transcript: "", isFinalSegment: true, isSpeechEnd: true, isUtteranceEnd: true)
        }

        guard type == "Results",
              let channel = obj["channel"] as? [String: Any],
              let alternatives = channel["alternatives"] as? [[String: Any]],
              let firstAlt = alternatives.first,
              let transcript = firstAlt["transcript"] as? String else {
            return nil
        }

        let isFinalSegment = (obj["is_final"] as? Bool) ?? false
        let isSpeechEnd = (obj["speech_final"] as? Bool) ?? false
        return DeepgramEvent(
            transcript: transcript.trimmingCharacters(in: .whitespacesAndNewlines),
            isFinalSegment: isFinalSegment,
            isSpeechEnd: isSpeechEnd,
            isUtteranceEnd: false
        )
    }
}
