import Foundation

/// Deterministic checks that catch an answer going off the rails live:
/// numbers that aren't in the candidate's context, phrases the profile's
/// guardrails ban, and stiff, uncontracted phrasing.
public enum GroundingChecks {

    // MARK: - Made-up numbers

    /// Phrases that frame a number as an explicit assumption rather than a fact.
    static let assumptionMarkers: [String] = [
        "let's say", "lets say", "let's assume", "assume", "assuming", "ballpark",
        "rough estimate", "my estimate", "i'd estimate", "i would estimate",
        "i'd guess", "back-of-the-envelope", "back of the envelope",
        "hypothetically", "for example", "say we", "if we say"
    ]

    /// Nouns that turn a plain number into a factual claim about counts or durations.
    static let claimNouns =
        "users|customers|people|interviews|patients|clients|tests|test cases|participants|companies|teams|engineers|weeks|months|stakeholders|accounts|downloads|signups|sign-ups|members|students"

    static let numberWords: [String: Double] = [
        "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7,
        "eight": 8, "nine": 9, "ten": 10, "eleven": 11, "twelve": 12, "thirteen": 13,
        "fourteen": 14, "fifteen": 15, "sixteen": 16, "seventeen": 17, "eighteen": 18,
        "nineteen": 19, "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50,
        "sixty": 60, "seventy": 70, "eighty": 80, "ninety": 90, "hundred": 100
    ]

    static let scaleWords: [String: Double] = [
        "k": 1_000, "thousand": 1_000, "m": 1_000_000, "million": 1_000_000,
        "b": 1_000_000_000, "bn": 1_000_000_000, "billion": 1_000_000_000
    ]

    /// Numeric claims (percent, money, scaled amounts, counts) in the answer that
    /// don't appear in the grounding text and aren't framed as an assumption.
    public static func unsupportedNumbers(in answer: String, groundingText: String) -> [String] {
        let allowed = numericValues(in: groundingText)
        var flagged: [String] = []
        for sentence in sentences(of: answer) {
            let lower = sentence.lowercased()
            if assumptionMarkers.contains(where: { lower.contains($0) }) { continue }
            for (raw, value) in numericClaims(in: sentence) where !allowed.contains(where: { approxEqual($0, value) }) {
                flagged.append(raw)
            }
        }
        return flagged
    }

    /// Parses a run of number words ("five hundred", "twenty five") into a value.
    static func parseNumberWords(_ phrase: String) -> Double? {
        var total = 0.0
        var current = 0.0
        var sawAny = false
        for token in phrase.lowercased().split(whereSeparator: { $0 == " " || $0 == "-" }) {
            let word = String(token)
            if word == "and" { continue }
            if word == "hundred" {
                current = (current == 0 ? 1 : current) * 100
            } else if let value = numberWords[word] {
                current += value
            } else {
                return nil
            }
            sawAny = true
        }
        total += current
        return sawAny ? total : nil
    }

    static func numericClaims(in text: String) -> [(String, Double)] {
        let single = numberWords.keys.sorted { $0.count > $1.count }.joined(separator: "|")
        // One or more number words in a row, e.g. "five hundred", "twenty-five"
        let numWord = "(?:\(single))(?:[\\s-]+(?:and\\s+)?(?:\(single)))*"
        let scale = "thousand|million|billion|bn|k|m|b"
        let patterns: [String] = [
            // 12%, 12 percent, 12.5%
            "(?<![\\w.])(\\d[\\d,]*(?:\\.\\d+)?)\\s*(%|percent\\b)",
            // twelve percent
            "\\b(\(numWord))\\s+(percent)\\b",
            // $30B, $1.2 million, $199
            "\\$\\s?(\\d[\\d,]*(?:\\.\\d+)?)\\s*(\(scale))?\\b",
            // 30 billion, 500K
            "(?<![\\w$.])(\\d[\\d,]*(?:\\.\\d+)?)\\s*(\(scale))\\b",
            // thirty billion
            "\\b(\(numWord))\\s+(thousand|million|billion)\\b",
            // 30 users, 12 weeks (counts of 10 or more)
            "(?<![\\w$.])(\\d[\\d,]*)\\+?\\s+(?:\(claimNouns))\\b"
        ]
        var claims: [(String, Double)] = []
        var seenRanges: [Range<String.Index>] = []
        let plainCountIndex = patterns.count - 1
        for (index, pattern) in patterns.enumerated() {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { continue }
            let ns = text as NSString
            for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
                guard let range = Range(match.range, in: text) else { continue }
                if seenRanges.contains(where: { $0.overlaps(range) }) { continue }
                let numberText = ns.substring(with: match.range(at: 1)).lowercased()
                var value = Double(numberText.replacingOccurrences(of: ",", with: "")) ?? parseNumberWords(numberText) ?? -1
                if value < 0 { continue }
                if match.numberOfRanges > 2, match.range(at: 2).location != NSNotFound {
                    let suffix = ns.substring(with: match.range(at: 2)).lowercased()
                    if let mult = scaleWords[suffix] { value *= mult }
                }
                // Plain counts under 10 are everyday speech ("two options"), not claims
                if index == plainCountIndex && value < 10 { continue }
                seenRanges.append(range)
                claims.append((String(text[range]), value))
            }
        }
        return claims
    }

    /// Every number in the grounding text, with K/M/B scales applied.
    static func numericValues(in text: String) -> [Double] {
        guard let regex = try? NSRegularExpression(
            pattern: "(\\d[\\d,]*(?:\\.\\d+)?)\\s*(thousand|million|billion|bn|k|m|b)?\\b",
            options: [.caseInsensitive]
        ) else { return [] }
        let ns = text as NSString
        var values: [Double] = []
        for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            guard let base = Double(ns.substring(with: match.range(at: 1)).replacingOccurrences(of: ",", with: "")) else { continue }
            values.append(base)
            if match.range(at: 2).location != NSNotFound,
               let mult = scaleWords[ns.substring(with: match.range(at: 2)).lowercased()] {
                values.append(base * mult)
            }
        }
        for (word, value) in numberWords where text.lowercased().range(of: "\\b\(word)\\b", options: .regularExpression) != nil {
            values.append(value)
        }
        return values
    }

    static func approxEqual(_ a: Double, _ b: Double) -> Bool {
        if a == b { return true }
        let larger = max(abs(a), abs(b))
        return larger > 0 && abs(a - b) / larger < 0.005
    }

    static func sentences(of text: String) -> [String] {
        var result: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { sub, _, _, _ in
            if let sub, !sub.trimmingCharacters(in: .whitespaces).isEmpty { result.append(sub) }
        }
        return result.isEmpty ? [text] : result
    }

    // MARK: - Guardrail phrases

    /// Banned phrases pulled from the guardrails' NEVER lines: quoted phrases and
    /// "NO Name" items, skipping the approved alternatives inside "(say ...)".
    public static func bannedPhrases(fromGuardrails guardrails: String) -> [String] {
        var phrases: [String] = []
        for rawLine in guardrails.components(separatedBy: "\n") {
            guard rawLine.range(of: "\\bnever\\b", options: [.regularExpression, .caseInsensitive]) != nil else { continue }
            let line = rawLine.replacingOccurrences(
                of: "\\(say [^)]*\\)", with: "", options: [.regularExpression, .caseInsensitive]
            )
            phrases += captures(in: line, pattern: "'([^']{2,80})'")
            phrases += captures(in: line, pattern: "\\bNO ([A-Z][A-Za-z-]+)")
        }
        return Array(Set(phrases.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }))
    }

    public static func guardrailHits(in answer: String, guardrails: String) -> [String] {
        let lower = answer.lowercased()
        return bannedPhrases(fromGuardrails: guardrails).filter { phrase in
            let escaped = NSRegularExpression.escapedPattern(for: phrase.lowercased())
            // Don't let "20%" match inside "120%"
            return lower.range(of: "(?<![\\w.])\(escaped)(?![\\w])", options: .regularExpression) != nil
        }.sorted()
    }

    static func captures(in text: String, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map {
            ns.substring(with: $0.range(at: 1))
        }
    }

    // MARK: - Voice drift

    static let uncontractedForms: [String] = [
        "i am", "i would", "i will", "we are", "we would", "we will", "it is", "that is",
        "do not", "does not", "did not", "is not", "are not", "they are", "you are",
        "cannot", "was not", "would not", "could not", "should not", "i have not"
    ]

    /// Stiff, uncontracted phrases ("I would", "we are") found in the answer.
    public static func uncontractedPhrases(in answer: String) -> [String] {
        let lower = answer.lowercased()
        var found: [String] = []
        for form in uncontractedForms {
            let pattern = "\\b\(form)\\b"
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let count = regex.numberOfMatches(in: lower, range: NSRange(location: 0, length: (lower as NSString).length))
            found += Array(repeating: form, count: count)
        }
        return found
    }
}
