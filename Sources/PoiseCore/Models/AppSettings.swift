import Foundation

public enum LLMProvider: String, CaseIterable, Codable, Sendable, Identifiable {
    case gemini
    case openAI
    case anthropic
    case groq
    case localOpenAI

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .gemini: return "Google Gemini"
        case .openAI: return "OpenAI"
        case .anthropic: return "Anthropic Claude"
        case .groq: return "Groq (free tier, open models)"
        case .localOpenAI: return "Local Server (llama-server / Ollama)"
        }
    }

    public var defaultModel: String {
        switch self {
        case .gemini: return "gemini-3.5-flash-lite"
        case .openAI: return "gpt-4o-mini"
        case .anthropic: return "claude-3-5-haiku-latest"
        case .groq: return "openai/gpt-oss-120b"
        case .localOpenAI: return "local-model"
        }
    }

    public var defaultEndpoint: String {
        switch self {
        case .gemini: return "https://generativelanguage.googleapis.com/v1beta"
        case .openAI: return "https://api.openai.com/v1/chat/completions"
        case .anthropic: return "https://api.anthropic.com/v1/messages"
        case .groq: return "https://api.groq.com/openai/v1/chat/completions"
        case .localOpenAI: return "http://127.0.0.1:8080/v1/chat/completions"
        }
    }
}

public enum STTProvider: String, CaseIterable, Codable, Sendable, Identifiable {
    case appleSpeech
    case deepgram
    case geminiLive
    case localWhisperCLI
    case openAIWhisper
    case groqWhisper

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .appleSpeech: return "Apple Speech (Built-in, Live)"
        case .deepgram: return "Deepgram Nova-3 (Industry Standard, ~300ms)"
        case .geminiLive: return "Gemini Live (gemini-transcribe-live-1)"
        case .localWhisperCLI: return "Local whisper-cli (Offline)"
        case .openAIWhisper: return "OpenAI Whisper API"
        case .groqWhisper: return "Groq Whisper API (Fast)"
        }
    }
}

public enum AudioCaptureMode: String, CaseIterable, Codable, Sendable, Identifiable {
    case systemAndMic
    case systemOnly
    case micOnly

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .systemAndMic: return "Call + Mic (Call triggers AI, Mic logs You)"
        case .systemOnly: return "Call Audio Only (Interviewer triggers AI)"
        case .micOnly: return "Microphone Only (Solo Voice Practice)"
        }
    }

    public var shortTitle: String {
        switch self {
        case .systemAndMic: return "Call + Mic"
        case .systemOnly: return "Call Only"
        case .micOnly: return "Mic Only"
        }
    }
}

public struct AppSettings: Codable, Sendable, Equatable {
    public var llmProvider: LLMProvider
    public var llmModel: String
    public var customEndpoint: String
    public var sttProvider: STTProvider
    public var audioCaptureMode: AudioCaptureMode
    public var whisperCLIPath: String
    public var whisperModelPath: String

    // Keys stored in ~/Library/Application Support/Northstar/config.json (0600 permissions)
    // to avoid mid-interview macOS Keychain password prompts on ad-hoc builds.
    public var geminiAPIKey: String
    public var openAIAPIKey: String
    public var anthropicAPIKey: String
    public var groqAPIKey: String
    public var deepgramAPIKey: String

    // HUD Ergonomics & Visibility
    public var hudOpacity: Double
    public var fontSize: Double
    public var compactMode: Bool
    public var clickThrough: Bool
    public var hideFromScreenSharing: Bool
    public var disableSessionHistory: Bool
    public var autoDetectQuestions: Bool
    public var silenceTriggerSeconds: Double
    public var roundSelection: PMRoundSelection
    public var requiresOnDeviceSpeech: Bool
    public var useGeminiWebGrounding: Bool

    public enum CodingKeys: String, CodingKey {
        case llmProvider
        case llmModel
        case customEndpoint
        case sttProvider
        case audioCaptureMode
        case whisperCLIPath
        case whisperModelPath
        case geminiAPIKey
        case openAIAPIKey
        case anthropicAPIKey
        case groqAPIKey
        case deepgramAPIKey
        case hudOpacity
        case fontSize
        case compactMode
        case clickThrough
        case hideFromScreenSharing
        case disableSessionHistory
        case autoDetectQuestions
        case silenceTriggerSeconds
        case roundSelection
        case requiresOnDeviceSpeech
        case useGeminiWebGrounding
    }

    public init(
        llmProvider: LLMProvider = .gemini,
        llmModel: String = LLMProvider.gemini.defaultModel,
        customEndpoint: String = "",
        sttProvider: STTProvider = .appleSpeech,
        audioCaptureMode: AudioCaptureMode = .systemAndMic,
        whisperCLIPath: String = "/opt/homebrew/bin/whisper-cli",
        whisperModelPath: String = "",
        geminiAPIKey: String = "",
        openAIAPIKey: String = "",
        anthropicAPIKey: String = "",
        groqAPIKey: String = "",
        deepgramAPIKey: String = "",
        hudOpacity: Double = 0.88,
        fontSize: Double = 13.5,
        compactMode: Bool = false,
        clickThrough: Bool = false,
        hideFromScreenSharing: Bool = true,
        disableSessionHistory: Bool = true,
        autoDetectQuestions: Bool = true,
        silenceTriggerSeconds: Double = 1.5,
        roundSelection: PMRoundSelection = .auto,
        requiresOnDeviceSpeech: Bool = false,
        useGeminiWebGrounding: Bool = false
    ) {
        self.llmProvider = llmProvider
        self.llmModel = llmModel
        self.customEndpoint = customEndpoint
        self.sttProvider = sttProvider
        self.audioCaptureMode = audioCaptureMode
        self.whisperCLIPath = whisperCLIPath
        self.whisperModelPath = whisperModelPath
        self.geminiAPIKey = geminiAPIKey
        self.openAIAPIKey = openAIAPIKey
        self.anthropicAPIKey = anthropicAPIKey
        self.groqAPIKey = groqAPIKey
        self.deepgramAPIKey = deepgramAPIKey
        self.hudOpacity = hudOpacity
        self.fontSize = fontSize
        self.compactMode = compactMode
        self.clickThrough = clickThrough
        self.hideFromScreenSharing = hideFromScreenSharing
        self.disableSessionHistory = disableSessionHistory
        self.autoDetectQuestions = autoDetectQuestions
        self.silenceTriggerSeconds = silenceTriggerSeconds
        self.roundSelection = roundSelection
        self.requiresOnDeviceSpeech = requiresOnDeviceSpeech
        self.useGeminiWebGrounding = useGeminiWebGrounding
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let provider = try c.decodeIfPresent(LLMProvider.self, forKey: .llmProvider) ?? .gemini
        llmProvider = provider
        llmModel = try c.decodeIfPresent(String.self, forKey: .llmModel) ?? provider.defaultModel
        customEndpoint = try c.decodeIfPresent(String.self, forKey: .customEndpoint) ?? ""
        sttProvider = try c.decodeIfPresent(STTProvider.self, forKey: .sttProvider) ?? .appleSpeech
        audioCaptureMode = try c.decodeIfPresent(AudioCaptureMode.self, forKey: .audioCaptureMode) ?? .systemAndMic
        whisperCLIPath = try c.decodeIfPresent(String.self, forKey: .whisperCLIPath) ?? "/opt/homebrew/bin/whisper-cli"
        whisperModelPath = try c.decodeIfPresent(String.self, forKey: .whisperModelPath) ?? ""
        geminiAPIKey = try c.decodeIfPresent(String.self, forKey: .geminiAPIKey) ?? ""
        openAIAPIKey = try c.decodeIfPresent(String.self, forKey: .openAIAPIKey) ?? ""
        anthropicAPIKey = try c.decodeIfPresent(String.self, forKey: .anthropicAPIKey) ?? ""
        groqAPIKey = try c.decodeIfPresent(String.self, forKey: .groqAPIKey) ?? ""
        deepgramAPIKey = try c.decodeIfPresent(String.self, forKey: .deepgramAPIKey) ?? ""
        hudOpacity = try c.decodeIfPresent(Double.self, forKey: .hudOpacity) ?? 0.88
        fontSize = try c.decodeIfPresent(Double.self, forKey: .fontSize) ?? 13.5
        compactMode = try c.decodeIfPresent(Bool.self, forKey: .compactMode) ?? false
        clickThrough = try c.decodeIfPresent(Bool.self, forKey: .clickThrough) ?? false
        hideFromScreenSharing = try c.decodeIfPresent(Bool.self, forKey: .hideFromScreenSharing) ?? true
        disableSessionHistory = try c.decodeIfPresent(Bool.self, forKey: .disableSessionHistory) ?? true
        autoDetectQuestions = try c.decodeIfPresent(Bool.self, forKey: .autoDetectQuestions) ?? true
        let decodedSilence = try c.decodeIfPresent(Double.self, forKey: .silenceTriggerSeconds)
        let decodedGrounding = try c.decodeIfPresent(Bool.self, forKey: .useGeminiWebGrounding)
        silenceTriggerSeconds = decodedSilence ?? 1.5
        roundSelection = try c.decodeIfPresent(PMRoundSelection.self, forKey: .roundSelection) ?? .auto
        requiresOnDeviceSpeech = try c.decodeIfPresent(Bool.self, forKey: .requiresOnDeviceSpeech) ?? false
        useGeminiWebGrounding = decodedGrounding ?? false
    }

    public var activeAPIKey: String {
        switch llmProvider {
        case .gemini: return geminiAPIKey
        case .openAI: return openAIAPIKey
        case .anthropic: return anthropicAPIKey
        case .groq: return groqAPIKey
        case .localOpenAI: return ""
        }
    }

    public var isLLMConfigured: Bool {
        switch llmProvider {
        case .localOpenAI: return true
        default: return !activeAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
}
