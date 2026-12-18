import Foundation

public enum TranscriptUtils {
    private static let whisperNoiseTokens: Set<String> = [
        "[blank_audio]",
        "[silence]",
        "[inaudible]",
        "[music]",
        "[applause]",
        "(music)",
        "(silence)",
        "(blank audio)"
    ]

    /// Removes Whisper silence/non-speech markers and normalizes spacing.
    public static func cleanWhisperNoise(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        for token in whisperNoiseTokens {
            text = text.replacingOccurrences(of: token, with: "", options: .caseInsensitive)
        }
        let collapsed = text
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        return collapsed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Combines a finalized question prefix with live partial speech without duplicating overlap.
    public static func combine(buffer: String, partial: String) -> String {
        let lhs = buffer.trimmingCharacters(in: .whitespacesAndNewlines)
        let rhs = partial.trimmingCharacters(in: .whitespacesAndNewlines)
        if lhs.isEmpty { return rhs }
        if rhs.isEmpty { return lhs }
        if lhs.lowercased().hasSuffix(rhs.lowercased()) { return lhs }
        if rhs.lowercased().contains(lhs.lowercased()) { return rhs }
        return "\(lhs) \(rhs)"
    }

    /// Detects likely speaker-bleed acoustic echo when mic captures interviewer audio playing from speakers.
    public static func isAcousticEcho(
        micUtterance: String,
        recentInterviewerTexts: [String]
    ) -> Bool {
        let micTokens = normalizedTokens(micUtterance)
        guard micTokens.count >= 3 else { return false }

        for line in recentInterviewerTexts.suffix(4) {
            let lineTokens = normalizedTokens(line)
            guard !lineTokens.isEmpty else { continue }
            let overlap = micTokens.filter { lineTokens.contains($0) }.count
            let ratio = Double(overlap) / Double(micTokens.count)
            if ratio >= 0.78 {
                return true
            }
        }
        return false
    }

    private static func normalizedTokens(_ text: String) -> Set<String> {
        let words = text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count >= 2 }
        return Set(words)
    }
}
