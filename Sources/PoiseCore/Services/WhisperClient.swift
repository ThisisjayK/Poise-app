import Foundation

public enum WhisperError: LocalizedError, Sendable {
    case missingAPIKey(String)
    case missingWhisperModel(String)
    case invalidBinary(String)
    case httpError(Int, String)

    public var errorDescription: String? {
        switch self {
        case .missingAPIKey(let name):
            return "Add your \(name) API key in Settings to use this transcription engine."
        case .missingWhisperModel(let path):
            return "Whisper GGML model file not found at: \(path.isEmpty ? "(not set)" : path)"
        case .invalidBinary(let path):
            return "whisper-cli not found at: \(path)"
        case .httpError(let code, let body):
            return "Whisper API error (\(code)): \(String(body.prefix(200)))"
        }
    }
}

public enum WAVEncoder {
    /// Encodes mono 16-bit PCM samples at `sampleRate` into a standard RIFF WAVE payload.
    public static func encodePCM16Mono(samples: [Int16], sampleRate: Int = 16_000) -> Data {
        let dataSize = UInt32(samples.count * MemoryLayout<Int16>.size)
        let chunkSize = UInt32(36) + dataSize
        let byteRate = UInt32(sampleRate * 2)

        var data = Data()
        data.append("RIFF".data(using: .ascii)!)
        appendLE(&data, chunkSize)
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!)
        appendLE(&data, UInt32(16))       // PCM fmt chunk size
        appendLE(&data, UInt16(1))        // PCM format
        appendLE(&data, UInt16(1))        // mono
        appendLE(&data, UInt32(sampleRate))
        appendLE(&data, byteRate)
        appendLE(&data, UInt16(2))        // block align
        appendLE(&data, UInt16(16))       // bits per sample
        data.append("data".data(using: .ascii)!)
        appendLE(&data, dataSize)

        samples.withUnsafeBufferPointer { ptr in
            if let base = ptr.baseAddress {
                let raw = UnsafeBufferPointer(
                    start: UnsafeRawPointer(base).assumingMemoryBound(to: UInt8.self),
                    count: samples.count * 2
                )
                data.append(raw)
            }
        }
        return data
    }

    private static func appendLE<T: FixedWidthInteger>(_ data: inout Data, _ value: T) {
        var le = value.littleEndian
        withUnsafeBytes(of: &le) { data.append(contentsOf: $0) }
    }
}

public final class WhisperClient: @unchecked Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func transcribeWAV(
        wavData: Data,
        provider: STTProvider,
        settings: AppSettings
    ) async throws -> String {
        switch provider {
        case .appleSpeech, .geminiLive, .deepgram:
            return ""
        case .localWhisperCLI:
            return try await transcribeLocalCLI(wavData: wavData, settings: settings)
        case .openAIWhisper:
            let key = settings.openAIAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { throw WhisperError.missingAPIKey("OpenAI") }
            return try await transcribeRemote(
                wavData: wavData,
                endpoint: "https://api.openai.com/v1/audio/transcriptions",
                apiKey: key,
                model: "whisper-1"
            )
        case .groqWhisper:
            let key = settings.groqAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { throw WhisperError.missingAPIKey("Groq") }
            return try await transcribeRemote(
                wavData: wavData,
                endpoint: "https://api.groq.com/openai/v1/audio/transcriptions",
                apiKey: key,
                model: "whisper-large-v3-turbo"
            )
        }
    }

    private func transcribeLocalCLI(wavData: Data, settings: AppSettings) async throws -> String {
        let cliPath = settings.whisperCLIPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard FileManager.default.isExecutableFile(atPath: cliPath) else {
            throw WhisperError.invalidBinary(cliPath)
        }
        let modelPath = settings.whisperModelPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !modelPath.isEmpty, FileManager.default.fileExists(atPath: modelPath) else {
            throw WhisperError.missingWhisperModel(modelPath)
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("poise-\(UUID().uuidString).wav")
        try wavData.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        return try await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: cliPath)
            process.arguments = ["-m", modelPath, "-f", tempURL.path, "--no-timestamps", "-nt"]
            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = Pipe()
            try process.run()
            process.waitUntilExit()
            let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
            let text = String(data: outputData, encoding: .utf8) ?? ""
            return TranscriptUtils.cleanWhisperNoise(text)
        }.value
    }

    private func transcribeRemote(
        wavData: Data,
        endpoint: String,
        apiKey: String,
        model: String
    ) async throws -> String {
        guard let url = URL(string: endpoint) else { return "" }
        let boundary = "PoiseBoundary-\(UUID().uuidString)"
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        func appendField(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        appendField("model", model)
        appendField("language", "en")
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
        body.append(wavData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        req.httpBody = body
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { return "" }
        guard (200...299).contains(http.statusCode) else {
            let errText = String(data: data, encoding: .utf8) ?? ""
            throw WhisperError.httpError(http.statusCode, errText)
        }
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let text = json["text"] as? String {
            return TranscriptUtils.cleanWhisperNoise(text)
        }
        return ""
    }
}
