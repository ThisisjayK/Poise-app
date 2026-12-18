import Foundation

public struct RuleViolation: Equatable, Sendable {
    public let rule: String
    public let detail: String

    public init(rule: String, detail: String) {
        self.rule = rule
        self.detail = detail
    }
}

public struct RuleEvalReport: Equatable, Sendable {
    public let competency: PMCompetency
    public let wordCount: Int
    public let violations: [RuleViolation]

    public var passed: Bool { violations.isEmpty }

    public init(competency: PMCompetency, wordCount: Int, violations: [RuleViolation]) {
        self.competency = competency
        self.wordCount = wordCount
        self.violations = violations
    }
}

public enum ResponseRuleEnforcer {
    public static let bannedBuzzwords: [String] = [
        "delve", "tapestry", "landscape", "leverage", "unlock", "crucial",
        "nuanced", "testament", "game-changer", "robust", "seamless",
        "holistic", "synergy", "elevate", "foster", "realm"
    ]

    private static let bannedJargon: [String] = [
        "utilize", "results-driven", "drive alignment", "value proposition",
        "thought leader", "move the needle", "low-hanging fruit",
        "strategic", "unfair advantage", "orchestrat", "empower", "streamline",
        "best-in-class", "cutting-edge", "paradigm", "actionable insights"
    ]

    /// Three or more stiff, uncontracted phrases ("I would", "we are") reads as robotic.
    public static let maxUncontractedPhrases = 2

    private static let outlinePrefixes: [String] = [
        "situation:", "task:", "action:", "result:", "learning:",
        "opener:", "segment:", "mvp:", "tradeoff:", "drivers:",
        "context:", "summary:", "horizon:", "wedge:", "competition:",
        "method:", "bias check:"
    ]

    private static let bannedMetaPrefixes: [String] = [
        "great question!",
        "great question.",
        "that's a great question.",
        "certainly!",
        "certainly,",
        "absolutely!",
        "absolutely,",
        "sure!",
        "sure,",
        "here is what you can say:",
        "here's what you can say:",
        "here are some talking points:",
        "here's how to answer:",
        "based on your resume,",
        "based on your background,",
        "as an early-career pm,",
        "as an entry-level pm,",
        "you should say:"
    ]

    /// Cleans LLM output into minimal, Cluely-style spoken conversational text without outline tags, bullet clutter, or em dashes.
    public static func sanitizeForMinimalChat(_ raw: String) -> String {
        var text = raw.replacingOccurrences(of: "\r\n", with: "\n")
        text = text.replacingOccurrences(of: "—", with: ", ")
        text = text.replacingOccurrences(of: " -- ", with: ", ")

        let tagPrefixes = ["[TYPE]", "[OPENER]", "[BEATS]", "[YOU]", "[WATCHOUT]"]
        var cleanedLines: [String] = []
        for rawLine in text.components(separatedBy: "\n") {
            var line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }

            let upper = line.uppercased()
            var strippedTag = false
            for tag in tagPrefixes where upper.hasPrefix(tag) {
                if tag == "[TYPE]" || tag == "[BEATS]" {
                    let remainder = String(line.dropFirst(tag.count)).trimmingCharacters(in: .whitespaces)
                    if !remainder.isEmpty { line = remainder } else { strippedTag = true }
                } else {
                    line = String(line.dropFirst(tag.count)).trimmingCharacters(in: .whitespaces)
                }
                break
            }
            if strippedTag || line.isEmpty { continue }

            // Convert outline bullet prefixes into clean flowing lines for conversational reading
            for bulletPrefix in ["- ", "* ", "• "] where line.hasPrefix(bulletPrefix) {
                line = String(line.dropFirst(bulletPrefix.count)).trimmingCharacters(in: .whitespaces)
                break
            }

            // Remove bold markdown wrappers (**...**) so the minimal chat stays calm
            line = line.replacingOccurrences(of: "**", with: "")

            let lower = line.lowercased()
            for label in outlinePrefixes where lower.hasPrefix(label) {
                line = String(line.dropFirst(label.count)).trimmingCharacters(in: .whitespaces)
                if let first = line.first {
                    line = first.uppercased() + line.dropFirst()
                }
                break
            }

            let lowerAfterLabel = line.lowercased()
            for prefix in bannedMetaPrefixes where lowerAfterLabel.hasPrefix(prefix) {
                line = String(line.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
                break
            }

            if !line.isEmpty {
                cleanedLines.append(line)
            }
        }

        return cleanedLines.joined(separator: "\n\n")
    }

    public static func evaluate(
        response: String,
        competency: PMCompetency,
        isFollowUp: Bool = false,
        groundingText: String = "",
        guardrails: String = "",
        minimumWords: Int? = nil
    ) -> RuleEvalReport {
        let trimmed = response.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        let words = trimmed.split(whereSeparator: { $0.isWhitespace })
        var violations: [RuleViolation] = []

        // 1. Format & Voice Rules
        if trimmed.contains("—") || trimmed.contains("-- ") {
            violations.append(RuleViolation(rule: "noEmDashes", detail: "Output contains an em dash"))
        }

        for tag in ["[TYPE]", "[OPENER]", "[BEATS]", "[YOU]", "[WATCHOUT]"] where upperContains(trimmed, tag) {
            violations.append(RuleViolation(rule: "noMarkupTags", detail: "Output leaked internal tag \(tag)"))
        }

        for prefix in bannedMetaPrefixes where lower.hasPrefix(prefix) {
            violations.append(RuleViolation(rule: "noMetaOpeners", detail: "Started with robotic preamble: \(prefix)"))
        }

        for word in bannedBuzzwords {
            if lower.range(of: "\\b\(NSRegularExpression.escapedPattern(for: word))\\b", options: .regularExpression) != nil {
                violations.append(RuleViolation(rule: "noBuzzwords", detail: "Used banned buzzword: \(word)"))
            }
        }

        for jargon in bannedJargon where lower.contains(jargon) {
            violations.append(RuleViolation(rule: "noCorporateJargon", detail: "Used stiff jargon instead of plain voice: \(jargon)"))
        }

        let lines = trimmed.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if lines.contains(where: { line in
            line.hasPrefix("- ") || line.hasPrefix("* ") || line.hasPrefix("• ")
                || line.range(of: "^\\d+[\\.)]\\s", options: .regularExpression) != nil
        }) {
            violations.append(RuleViolation(rule: "conversationalProseOnly", detail: "Use natural spoken conversational sentences instead of bullet lists"))
        }

        // Grounding: numbers must come from the candidate context or the question
        if !groundingText.isEmpty {
            let unsupported = GroundingChecks.unsupportedNumbers(in: trimmed, groundingText: groundingText)
            if !unsupported.isEmpty {
                violations.append(RuleViolation(
                    rule: "unsupportedNumbers",
                    detail: "Numbers not in the candidate context, stated as fact: \(unsupported.joined(separator: ", "))"
                ))
            }
        }

        let guardrailHits = GroundingChecks.guardrailHits(in: trimmed, guardrails: guardrails)
        if !guardrailHits.isEmpty {
            violations.append(RuleViolation(
                rule: "guardrailViolation",
                detail: "Used phrases the candidate's guardrails ban: \(guardrailHits.joined(separator: ", "))"
            ))
        }

        let stiff = GroundingChecks.uncontractedPhrases(in: trimmed)
        if stiff.count > maxUncontractedPhrases {
            violations.append(RuleViolation(
                rule: "voiceContractions",
                detail: "Too stiff: \(stiff.count) uncontracted phrases (\(Set(stiff).sorted().joined(separator: ", "))); use I'd, I'm, we're, it's, don't"
            ))
        }

        // A cut-off answer ends mid-word or mid-clause instead of on a full sentence
        if let last = trimmed.last, !".!?\"'\u{201D}\u{2019})".contains(last) {
            violations.append(RuleViolation(rule: "unfinishedAnswer", detail: "Answer stops mid-sentence: \"...\(trimmed.suffix(40))\""))
        }

        let minWords = minimumWords ?? (isFollowUp ? 8 : 14)
        if words.count < minWords {
            violations.append(RuleViolation(rule: "wordBudgetMin", detail: "Too sparse (\(words.count) words)"))
        }
        let maxWords = isFollowUp ? 150 : 300
        if words.count > maxWords {
            violations.append(RuleViolation(rule: "wordBudgetMax", detail: "Too long for live reading (\(words.count) > \(maxWords) words)"))
        }

        // 2. Invisible PM Competency Best-Practice Rules
        if !isFollowUp {
            switch competency {
            case .behavioral:
                let hasFirstPerson = matchesAny(lower, ["\\bi\\b", "\\bi'd\\b", "\\bi've\\b", "\\bi'm\\b", "\\bmy\\b"])
                let hasOutcome = matchesAny(lower, ["%", "metric", "result", "impact", "lifted", "reduced", "shipped", "learned", "next time", "went live", "approved", "resolved", "agreed", "mvp", "taught"])
                if !hasFirstPerson {
                    violations.append(RuleViolation(rule: "behavioralFirstPerson", detail: "Behavioral answer lacks 'I' / 'my' personal ownership"))
                }
                if !hasOutcome {
                    violations.append(RuleViolation(rule: "behavioralOutcome", detail: "Behavioral answer lacks quantified outcome or reflection"))
                }

            case .productSense:
                let hasSegment = matchesAny(lower, ["user", "segment", "persona", "commuter", "student", "renter", "creator", "traveler", "buyer", "diner", "customer", "people", "patient"])
                let hasScopeOrTradeoff = matchesAny(lower, ["mvp", "v1", "tradeoff", "trade-off", "priorit", "metric", "measur", "risk", "scope", "goal", "drop-off", "drop off", "constraint", "validat", "limit"])
                if !hasSegment {
                    violations.append(RuleViolation(rule: "senseSegment", detail: "Product Sense missing explicit target user/segment"))
                }
                if !hasScopeOrTradeoff {
                    violations.append(RuleViolation(rule: "senseMVPTradeoff", detail: "Product Sense missing MVP/prioritization/metric/tradeoff"))
                }

            case .analytical:
                let hasStructure = matchesAny(lower, ["metric", "north star", "primary", "guardrail", "kpi", "rate", "sanity", "logging", "seasonality", "segment", "slice", "cohort", "funnel", "hypothesis", "experiment", "control", "treatment", "decompos", "break down", "platform", "region", "measur", "retention", "activation"])
                if !hasStructure {
                    violations.append(RuleViolation(rule: "analyticalStructure", detail: "Analytical answer missing a defined metric, triage, or test design"))
                }
                // Aced's metrics structure pairs the primary metric with a guardrail.
                let picksPrimaryMetric = matchesAny(lower, ["north star", "primary metric", "main metric", "top metric"])
                let hasGuardrail = matchesAny(lower, ["guardrail", "counter", "quality", "latency", "churn", "spam", "opt-out", "abuse", "tradeoff", "trade-off", "cannibal", "balance", "hurt trust"])
                if picksPrimaryMetric && !hasGuardrail {
                    violations.append(RuleViolation(rule: "kpiGuardrail", detail: "Metrics answer missing a guardrail/counter-metric"))
                }

            case .execution:
                let hasDecision = matchesAny(lower, ["tradeoff", "trade-off", "priorit", "option", "decide", "i'd pick", "i'd go with", "i'd choose", "effort", "impact", "risk", "constraint", "cost"])
                if !hasDecision {
                    violations.append(RuleViolation(rule: "executionTradeoff", detail: "Execution answer missing options, tradeoffs, or a clear call"))
                }

            case .estimation:
                let hasAssumptions = matchesAny(lower, ["assum", "let's say", "roughly", "about", "around", "per ", "times", "multiply", "divide", "estimate", "ballpark", "sanity"])
                if !hasAssumptions {
                    violations.append(RuleViolation(rule: "estimationStructure", detail: "Estimation answer missing stated assumptions or the math"))
                }

            case .productStrategy:
                let hasPosition = matchesAny(lower, ["recommend", "i'd", "should", "bet", "principle", "competitor", "landscape", "why now", "revenue", "business model", "money", "market", "moat", "wedge", "risk", "year"])
                if !hasPosition {
                    violations.append(RuleViolation(rule: "strategyPosition", detail: "Strategy answer missing a business anchor or a clear recommendation"))
                }

            case .technical:
                break

            case .generalPM:
                let hasConcrete = matchesAny(lower, ["\\bi\\b", "\\bi'm\\b", "\\bi'd\\b", "\\bi've\\b", "\\bmy\\b", "metric", "%", "shipped", "built", "user", "product"])
                if !hasConcrete {
                    violations.append(RuleViolation(rule: "generalSpecificity", detail: "Intro/Why PM answer lacks concrete proof"))
                }
            }
        }

        return RuleEvalReport(competency: competency, wordCount: words.count, violations: violations)
    }

    public static func repairPrompt(for originalResponse: String, report: RuleEvalReport) -> String {
        let issues = report.violations.map { "- \($0.rule): \($0.detail)" }.joined(separator: "\n")
        return """
        Your previous draft violated strict Poise teleprompter rules:
        \(issues)

        Your previous draft was \(report.wordCount) words. The rewrite MUST be between 150 and 220 words (60 to 120 for a follow-up); cut detail before going over.

        Rewrite the answer to strictly satisfy EVERY rule above:
        - About 150 to 220 words (60 to 120 for a follow-up) in 2 to 4 conversational paragraphs ready to speak word-for-word, explaining the context, reasoning, and tradeoffs; tell experience questions as a story in STAR order without naming the parts (NO bullet lists, NO numbered lists, NO label prefixes like 'Opener:' or 'Situation:', NO bracket tags, NO bold **, NO em dashes, NO AI buzzwords or corporate jargon).
        - Sound like a real, warm, plain-spoken person using 'I', natural contractions (I'd, I'm, we're, it's, don't), and simple everyday words, a little excited, never pushy.
        - Use ONLY facts and numbers from the candidate context below. Remove any number that isn't there, or frame it as an explicit assumption ("let's say", "I'd estimate"). Never invent a past event; if no real story fits, say so honestly and explain how I'd tackle it.
        - Satisfy all \(report.competency.displayName) best practices naturally.

        Previous draft to fix:
        \(originalResponse)
        """
    }

    private static func upperContains(_ text: String, _ token: String) -> Bool {
        text.uppercased().contains(token)
    }

    private static func matchesAny(_ text: String, _ patterns: [String]) -> Bool {
        patterns.contains { pattern in
            text.range(of: pattern, options: .regularExpression) != nil
        }
    }
}
