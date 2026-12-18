import Foundation

public enum LLMError: LocalizedError, Sendable {
    case missingAPIKey(LLMProvider)
    case invalidEndpoint(String)
    case rateLimited(String)
    case httpError(Int, String)
    case emptyResponse
    /// The model stopped before finishing (token limit, safety, dropped stream).
    case incomplete(reason: String, partial: String)

    public var errorDescription: String? {
        switch self {
        case .missingAPIKey(let provider):
            return "Add your \(provider.displayName) API key in Settings, or switch to a local server."
        case .invalidEndpoint(let url):
            return "Invalid endpoint URL: \(url)"
        case .rateLimited(let detail):
            return "Rate limit reached (\(detail)). Instant PM playbook cue is shown below."
        case .httpError(let code, let body):
            let clipped = String(body.prefix(240))
            return "API error (\(code)): \(clipped)"
        case .emptyResponse:
            return "Model returned an empty response."
        case .incomplete(let reason, _):
            return "Answer stopped early (\(reason))."
        }
    }
}

/// Records why answers stopped early, for diagnostics (read by PoiseEvals).
public final class EarlyStopLog: @unchecked Sendable {
    private let lock = NSLock()
    private var reasons: [String] = []
    public func record(_ reason: String) { lock.lock(); reasons.append(reason); lock.unlock() }
    public func all() -> [String] { lock.lock(); defer { lock.unlock() }; return reasons }
}

public final class LLMClient: @unchecked Sendable {
    public static let earlyStops = EarlyStopLog()
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func streamCue(
        payload: PromptPayload,
        settings: AppSettings,
        onDelta: @escaping @Sendable (String) async -> Void
    ) async throws -> String {
        if !settings.isLLMConfigured {
            throw LLMError.missingAPIKey(settings.llmProvider)
        }

        do {
            return try await performStreamCue(
                payload: payload,
                settings: settings,
                includeSearchGrounding: settings.useGeminiWebGrounding,
                onDelta: onDelta
            )
        } catch LLMError.rateLimited where settings.llmProvider == .gemini && settings.useGeminiWebGrounding {
            // Free-tier Gemini keys may lack Google Search Grounding quota; fall back cleanly without failing the call
            return try await performStreamCue(payload: payload, settings: settings, includeSearchGrounding: false, onDelta: onDelta)
        } catch LLMError.httpError(let code, _) where settings.llmProvider == .gemini && settings.useGeminiWebGrounding && (code == 400 || code == 429) {
            return try await performStreamCue(payload: payload, settings: settings, includeSearchGrounding: false, onDelta: onDelta)
        }
    }

    private func performStreamCue(
        payload: PromptPayload,
        settings: AppSettings,
        includeSearchGrounding: Bool,
        onDelta: @escaping @Sendable (String) async -> Void
    ) async throws -> String {
        let request = try buildRequest(payload: payload, settings: settings, includeSearchGrounding: includeSearchGrounding)
        var lastError: Error?

        for attempt in 0..<2 {
            if Task.isCancelled { throw CancellationError() }
            do {
                let (bytes, response) = try await session.bytes(for: request)
                guard let http = response as? HTTPURLResponse else {
                    throw LLMError.emptyResponse
                }
                if http.statusCode == 429 {
                    throw LLMError.rateLimited(settings.llmProvider.displayName)
                }
                if (500...599).contains(http.statusCode), attempt == 0 {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    continue
                }
                guard (200...299).contains(http.statusCode) else {
                    var errorBody = ""
                    for try await line in bytes.lines {
                        errorBody += line
                        if errorBody.count > 400 { break }
                    }
                    throw LLMError.httpError(http.statusCode, errorBody)
                }

                var accumulated = ""
                var finishReason: String?
                for try await line in bytes.lines {
                    if Task.isCancelled { break }
                    if let chunk = Self.extractStreamText(line: line, provider: settings.llmProvider), !chunk.isEmpty {
                        accumulated += chunk
                        await onDelta(accumulated)
                    }
                    if let reason = Self.extractFinishReason(line: line, provider: settings.llmProvider) {
                        finishReason = reason
                    }
                }

                if accumulated.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    throw LLMError.emptyResponse
                }
                let cleaned = ResponseRuleEnforcer.sanitizeForMinimalChat(accumulated)
                // Gemini and Groq report why they stopped; anything but a normal stop is a cut-off answer
                if !Task.isCancelled {
                    switch settings.llmProvider {
                    case .gemini where finishReason != "STOP",
                         .groq where finishReason != "stop":
                        throw LLMError.incomplete(reason: finishReason ?? "stream ended without a finish reason", partial: cleaned)
                    case .openAI where finishReason == "length",
                         .localOpenAI where finishReason == "length":
                        throw LLMError.incomplete(reason: "length", partial: cleaned)
                    default:
                        break
                    }
                }
                return cleaned
            } catch let error as LLMError {
                throw error
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                lastError = error
                if attempt == 0 {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    continue
                }
                throw error
            }
        }
        throw lastError ?? LLMError.emptyResponse
    }

    /// Generates a cue and enforces all Poise rules, running one fast corrective rewrite pass if any rule fails.
    /// Number checks run only on questions about the candidate's past; product-thinking
    /// questions reason from stated assumptions, so their numbers aren't fact-checked.
    public func generateStrictlyEnforcedCue(
        payload: PromptPayload,
        settings: AppSettings,
        isFollowUp: Bool = false,
        onDelta: @escaping @Sendable (String) async -> Void
    ) async throws -> (text: String, report: RuleEvalReport) {
        let first = try await streamCueRetryingIncomplete(payload: payload, settings: settings, onDelta: onDelta)
        let report = ResponseRuleEnforcer.evaluate(
            response: first,
            competency: payload.competency,
            isFollowUp: isFollowUp,
            groundingText: payload.competency.asksAboutCandidate ? payload.userPrompt : "",
            guardrails: payload.guardrails,
            minimumWords: isFollowUp ? 40 : 110
        )
        if report.passed {
            return (first, report)
        }

        // Only rewrite if a hard content/length rule failed; formatting rules are already sanitized
        // Keep the original candidate context in the rewrite so it can't drift into invention.
        // The original request goes first so the rewrite shares the cached prompt prefix.
        let repairPayload = PromptPayload(
            systemPrompt: payload.systemPrompt,
            userPrompt: "ORIGINAL REQUEST AND CANDIDATE CONTEXT (the only source of facts):\n"
                + payload.userPrompt
                + "\n\nREWRITE TASK:\n"
                + ResponseRuleEnforcer.repairPrompt(for: first, report: report),
            competency: payload.competency,
            matchedContext: payload.matchedContext,
            guardrails: payload.guardrails
        )
        let repaired = try await streamCueRetryingIncomplete(payload: repairPayload, settings: settings, onDelta: onDelta)
        let finalReport = ResponseRuleEnforcer.evaluate(
            response: repaired,
            competency: payload.competency,
            isFollowUp: isFollowUp,
            groundingText: payload.competency.asksAboutCandidate ? payload.userPrompt : "",
            guardrails: payload.guardrails,
            minimumWords: isFollowUp ? 40 : 110
        )
        return (repaired, finalReport)
    }

    /// Retries once if the model stops early; if it stops early again, returns the
    /// partial text so the rule checker flags it as unfinished.
    private func streamCueRetryingIncomplete(
        payload: PromptPayload,
        settings: AppSettings,
        onDelta: @escaping @Sendable (String) async -> Void
    ) async throws -> String {
        do {
            return try await streamCue(payload: payload, settings: settings, onDelta: onDelta)
        } catch LLMError.incomplete(let reason, _) {
            Self.earlyStops.record(reason)
            do {
                return try await streamCue(payload: payload, settings: settings, onDelta: onDelta)
            } catch LLMError.incomplete(let secondReason, let partial) {
                Self.earlyStops.record("\(secondReason) (after retry)")
                return partial
            }
        }
    }

    public func buildRequest(payload: PromptPayload, settings: AppSettings, includeSearchGrounding: Bool = false) throws -> URLRequest {
        let model = settings.llmModel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? settings.llmProvider.defaultModel
            : settings.llmModel.trimmingCharacters(in: .whitespacesAndNewlines)

        switch settings.llmProvider {
        case .gemini:
            let base = settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? LLMProvider.gemini.defaultEndpoint
                : settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
            let urlString = "\(base)/models/\(model):streamGenerateContent?alt=sse"
            guard let url = URL(string: urlString) else { throw LLMError.invalidEndpoint(urlString) }
            var req = URLRequest(url: url, timeoutInterval: 18)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue(settings.geminiAPIKey.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "x-goog-api-key")

            var genConfig: [String: Any] = [
                "temperature": 0.4,
                "maxOutputTokens": payload.maxOutputTokens
            ]
            let lowerModel = model.lowercased()
            if lowerModel.contains("gemini-3") {
                genConfig["thinkingConfig"] = ["thinkingLevel": "minimal"]
            } else if lowerModel.contains("gemini-2.5") && lowerModel.contains("flash") {
                genConfig["thinkingConfig"] = ["thinkingBudget": 0]
            }

            var body: [String: Any] = [
                "systemInstruction": [
                    "parts": [["text": payload.systemPrompt]]
                ],
                "contents": [
                    [
                        "role": "user",
                        "parts": [["text": payload.userPrompt]]
                    ]
                ],
                "generationConfig": genConfig
            ]
            if includeSearchGrounding && settings.useGeminiWebGrounding {
                body["tools"] = [["googleSearch": [:]]]
            }
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            return req

        case .openAI, .groq, .localOpenAI:
            let endpoint = settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? settings.llmProvider.defaultEndpoint
                : settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let url = URL(string: endpoint) else { throw LLMError.invalidEndpoint(endpoint) }
            var req = URLRequest(url: url, timeoutInterval: 18)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            let key = (settings.llmProvider == .groq ? settings.groqAPIKey : settings.openAIAPIKey)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if settings.llmProvider != .localOpenAI || !key.isEmpty {
                req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            }
            var body: [String: Any] = [
                "model": model,
                "stream": true,
                "temperature": 0.35,
                "max_tokens": payload.maxOutputTokens,
                "messages": [
                    ["role": "system", "content": payload.systemPrompt],
                    ["role": "user", "content": payload.userPrompt]
                ]
            ]
            if settings.llmProvider == .groq {
                // Groq reasoning models: keep thinking short for live speed, hide it from the
                // answer, and leave headroom in case reasoning counts toward max tokens.
                let lower = model.lowercased()
                if lower.contains("gpt-oss") {
                    body["reasoning_effort"] = "low"
                    body["include_reasoning"] = false
                    body["max_tokens"] = payload.maxOutputTokens + 1_000
                } else if lower.contains("qwen3") {
                    body["reasoning_effort"] = "none"
                }
            }
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            return req

        case .anthropic:
            let endpoint = settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? LLMProvider.anthropic.defaultEndpoint
                : settings.customEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let url = URL(string: endpoint) else { throw LLMError.invalidEndpoint(endpoint) }
            var req = URLRequest(url: url, timeoutInterval: 18)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
            req.setValue(settings.anthropicAPIKey.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "x-api-key")
            let body: [String: Any] = [
                "model": model,
                "stream": true,
                "max_tokens": payload.maxOutputTokens,
                "temperature": 0.35,
                "system": payload.systemPrompt,
                "messages": [
                    ["role": "user", "content": payload.userPrompt]
                ]
            ]
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            return req
        }
    }

    /// Gemini's finishReason (STOP, MAX_TOKENS, SAFETY, ...) from a stream line, if present.
    public static func extractFinishReason(line: String, provider: LLMProvider) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("data:"),
              let data = trimmed.dropFirst(5).trimmingCharacters(in: .whitespaces).data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        switch provider {
        case .gemini:
            return (obj["candidates"] as? [[String: Any]])?.first?["finishReason"] as? String
        case .openAI, .groq, .localOpenAI:
            return (obj["choices"] as? [[String: Any]])?.first?["finish_reason"] as? String
        case .anthropic:
            return nil
        }
    }

    public static func extractStreamText(line: String, provider: LLMProvider) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("data:") else { return nil }
        let jsonPart = trimmed.dropFirst(5).trimmingCharacters(in: .whitespaces)
        if jsonPart == "[DONE]" || jsonPart.isEmpty { return nil }
        guard let data = jsonPart.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }

        switch provider {
        case .gemini:
            if let candidates = obj["candidates"] as? [[String: Any]],
               let first = candidates.first,
               let content = first["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]] {
                return parts.compactMap { part -> String? in
                    if let isThought = part["thought"] as? Bool, isThought { return nil }
                    return part["text"] as? String
                }.joined()
            }
            return nil

        case .openAI, .groq, .localOpenAI:
            if let choices = obj["choices"] as? [[String: Any]],
               let first = choices.first,
               let delta = first["delta"] as? [String: Any],
               let content = delta["content"] as? String {
                return content
            }
            return nil

        case .anthropic:
            if let type = obj["type"] as? String,
               type == "content_block_delta",
               let delta = obj["delta"] as? [String: Any],
               let text = delta["text"] as? String {
                return text
            }
            return nil
        }
    }
}
