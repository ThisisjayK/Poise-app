import Foundation

public struct TeleprompterCue: Equatable, Sendable {
    public var questionText: String
    public var competency: PMCompetency
    public var competencyLabel: String
    public var opener: String
    public var beats: [String]
    public var personalTieIn: String
    public var watchout: String
    public var rawText: String
    public var isStreaming: Bool
    public var latencyMs: Int?

    public init(
        questionText: String = "",
        competency: PMCompetency = .productSense,
        competencyLabel: String = "Ready",
        opener: String = "",
        beats: [String] = [],
        personalTieIn: String = "",
        watchout: String = "",
        rawText: String = "",
        isStreaming: Bool = false,
        latencyMs: Int? = nil
    ) {
        self.questionText = questionText
        self.competency = competency
        self.competencyLabel = competencyLabel
        self.opener = opener
        self.beats = beats
        self.personalTieIn = personalTieIn
        self.watchout = watchout
        self.rawText = rawText
        self.isStreaming = isStreaming
        self.latencyMs = latencyMs
    }

    public var isEmpty: Bool {
        opener.isEmpty && beats.isEmpty && personalTieIn.isEmpty && watchout.isEmpty && rawText.isEmpty
    }

    /// Minimal, distraction-free display text rendered inside the Cluely-style chat view.
    public var displayText: String {
        let sanitizedRaw = ResponseRuleEnforcer.sanitizeForMinimalChat(rawText)
        if !sanitizedRaw.isEmpty {
            return sanitizedRaw
        }
        var lines: [String] = []
        if !opener.isEmpty { lines.append(opener) }
        for beat in beats { lines.append("- \(beat)") }
        if !personalTieIn.isEmpty { lines.append(personalTieIn) }
        return ResponseRuleEnforcer.sanitizeForMinimalChat(lines.joined(separator: "\n"))
    }
}

public enum CueParser {
    private enum Section {
        case none
        case type
        case opener
        case beats
        case you
        case watchout
    }

    public static func parse(
        _ raw: String,
        question: String,
        competency: PMCompetency,
        isStreaming: Bool,
        latencyMs: Int? = nil
    ) -> TeleprompterCue {
        var label = competency.displayName
        var openerLines: [String] = []
        var beats: [String] = []
        var youLines: [String] = []
        var watchoutLines: [String] = []
        var current: Section = .none

        let lines = raw.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        for rawLine in lines {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }

            if let value = extractTagValue(trimmed, tag: "[TYPE]") {
                current = .type
                if !value.isEmpty { label = value }
                continue
            }
            if let value = extractTagValue(trimmed, tag: "[OPENER]") {
                current = .opener
                if !value.isEmpty { openerLines.append(value) }
                continue
            }
            if let value = extractTagValue(trimmed, tag: "[BEATS]") {
                current = .beats
                let cleaned = stripBulletPrefix(value)
                if !cleaned.isEmpty {
                    beats.append(cleaned)
                }
                continue
            }
            if let value = extractTagValue(trimmed, tag: "[YOU]") {
                current = .you
                if !value.isEmpty { youLines.append(value) }
                continue
            }
            if let value = extractTagValue(trimmed, tag: "[WATCHOUT]") {
                current = .watchout
                if !value.isEmpty { watchoutLines.append(value) }
                continue
            }

            switch current {
            case .type:
                label = trimmed
            case .opener:
                openerLines.append(trimmed)
            case .beats:
                let cleaned = stripBulletPrefix(trimmed)
                if !cleaned.isEmpty {
                    beats.append(cleaned)
                }
            case .you:
                youLines.append(trimmed)
            case .watchout:
                watchoutLines.append(trimmed)
            case .none:
                break
            }
        }

        // Graceful fallback if the LLM didn't emit the bracket tags yet
        let hasStructuredContent = !openerLines.isEmpty || !beats.isEmpty || !youLines.isEmpty || !watchoutLines.isEmpty
        if !hasStructuredContent && !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let fallbackLines = raw
                .components(separatedBy: .newlines)
                .map { stripBulletPrefix($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
                .filter { !$0.isEmpty }
            if let first = fallbackLines.first {
                openerLines = [first]
                beats = Array(fallbackLines.dropFirst().prefix(5))
            }
        }

        return TeleprompterCue(
            questionText: question,
            competency: competency,
            competencyLabel: label,
            opener: ResponseRuleEnforcer.sanitizeForMinimalChat(openerLines.joined(separator: " ")),
            beats: beats.map { ResponseRuleEnforcer.sanitizeForMinimalChat($0) }.filter { !$0.isEmpty },
            personalTieIn: ResponseRuleEnforcer.sanitizeForMinimalChat(youLines.joined(separator: " ")),
            watchout: ResponseRuleEnforcer.sanitizeForMinimalChat(watchoutLines.joined(separator: " ")),
            rawText: ResponseRuleEnforcer.sanitizeForMinimalChat(raw),
            isStreaming: isStreaming,
            latencyMs: latencyMs
        )
    }

    private static func extractTagValue(_ line: String, tag: String) -> String? {
        guard line.uppercased().hasPrefix(tag) else { return nil }
        return line.dropFirst(tag.count).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func stripBulletPrefix(_ line: String) -> String {
        var result = line.trimmingCharacters(in: .whitespaces)
        if result == "-" || result == "*" || result == "•" {
            return ""
        }
        for prefix in ["- ", "* ", "• "] {
            if result.hasPrefix(prefix) {
                result = String(result.dropFirst(prefix.count))
                return result.trimmingCharacters(in: .whitespaces)
            }
        }
        // Strip leading "1. ", "2) ", or bare "1." mid-stream
        if let range = result.range(of: #"^\d+[\.\)]\s*"#, options: .regularExpression) {
            result.removeSubrange(range)
        }
        return result.trimmingCharacters(in: .whitespaces)
    }
}
