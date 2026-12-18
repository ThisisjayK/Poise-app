import Foundation

public enum QuestionDetector {
    private static let smallTalkPatterns: [String] = [
        "can you hear me",
        "can you see my screen",
        "how are you doing",
        "how's it going",
        "nice to meet you",
        "thanks for joining",
        "give me a second",
        "let me pull up",
        "sounds good",
        "okay great",
        "thank you",
        "good morning",
        "good afternoon"
    ]

    public static func shouldAutoTrigger(utterance: String) -> Bool {
        let cleaned = utterance
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let words = cleaned.split(whereSeparator: { $0.isWhitespace })
        guard words.count >= 2 else { return false }

        if smallTalkPatterns.contains(where: { cleaned.contains($0) && words.count < 11 }) {
            return false
        }

        if cleaned.contains("?") && words.count >= 2 { return true }

        let promptStarters = [
            "tell me about",
            "walk me through",
            "how would you",
            "how do you",
            "how did you",
            "design a",
            "design an",
            "imagine you",
            "suppose you",
            "what would you",
            "what is your",
            "what's your",
            "why did",
            "why do you",
            "why product",
            "why pm",
            "why us",
            "why this company",
            "why this industry",
            "when can you",
            "describe a",
            "give me an example",
            "estimate",
            "define the",
            "what metrics",
            "which metrics",
            "what kpis",
            "north star",
            "dropped by",
            "decreased by",
            "increased by",
            "should we",
            "what should",
            "who are the users",
            "user persona",
            "market size",
            "product vision"
        ]
        if words.count >= 3 && promptStarters.contains(where: { cleaned.contains($0) }) {
            return true
        }

        return words.count >= 12
    }

    public static func looksCompleteQuestion(_ utterance: String) -> Bool {
        let trimmed = utterance.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = trimmed.split(whereSeparator: { $0.isWhitespace })
        return trimmed.hasSuffix("?") && words.count >= 3
    }

    public static func classify(
        question: String,
        overrideSelection: PMRoundSelection = .auto
    ) -> PMCompetency {
        if let explicit = overrideSelection.competency {
            return explicit
        }

        if let ruled = strongRule(question) {
            return ruled
        }
        if let nearest = QuestionClassifier.shared.classify(question) {
            return nearest
        }
        return keywordClassify(question)
    }

    /// Phrasings that settle the type on their own, checked before similarity matching.
    /// Measured on 415 held-out questions from the labeled bank: rules + similarity = 73%,
    /// similarity alone = 71%, the old keyword table = 58%.
    public static func strongRule(_ question: String) -> PMCompetency? {
        let q = question.lowercased()
        let has: ([String]) -> Bool = { $0.contains(where: q.contains) }
        if has(["tell me about yourself", "walk me through your resume", "walk me through your background",
                "why product management", "why do you want to be a pm", "why pm?", "why this company", "why us?",
                "why do you want to work here", "why this industry", "work authorization", "visa sponsorship",
                "when can you start", "start date", "outside of work", "for fun", "hobbies"]) {
            return .generalPM
        }
        if has(["tell me about a time", "describe a time", "give me an example of a time", "tell me about a situation",
                "walk me through a time", "share an example of", "greatest weakness", "biggest weakness"]) {
            return .behavioral
        }
        if has(["estimate", "how many ", "size the market", "market size of", "back of the envelope", "how much revenue"])
            || q.range(of: #"\bsize (the|of the)?\s?[a-z ]{0,25}market"#, options: .regularExpression) != nil {
            return .estimation
        }
        if has(["build, buy", "build or buy", "buy, or partner", "build vs buy", "product vision", "year vision"]) {
            return .productStrategy
        }
        if has(["a/b test", "ab test", "experiment"]) {
            return .analytical
        }
        if has(["difference between", "explain how", "what is an api", "system design", "design the backend",
                "how does the internet", "explain to a", "to your grandmother", "to a five year old", "to a 5 year old",
                "url shortener", "tinyurl"]) {
            return .technical
        }
        return nil
    }

    /// Used until the similarity index is ready (first launch) or if the on-device
    /// embedding model isn't available.
    public static func keywordClassify(_ question: String) -> PMCompetency {
        let q = question.lowercased()
        var scores: [PMCompetency: Int] = [:]
        for c in PMCompetency.allCases { scores[c] = 0 }

        func boost(_ competency: PMCompetency, _ weight: Int, phrases: [String]) {
            for phrase in phrases where q.contains(phrase) {
                scores[competency, default: 0] += weight
            }
        }

        boost(.behavioral, 5, phrases: [
            "describe a project", "where you had to", "incomplete data",
            "disagreed with", "conflict", "mistake", "failed", "failure",
            "difficult stakeholder", "without authority", "challenging teammate",
            "pushed back", "tight deadline", "proud of", "most complex project"
        ])
        boost(.behavioral, 2, phrases: [
            "engineer", "designer", "stakeholder", "leadership", "owned",
            "handled", "resolved", "teamwork", "feedback", "you led"
        ])
        boost(.generalPM, 3, phrases: [
            "work authorization", "sponsorship", "notice period",
            "relocate", "salary", "compensation"
        ])
        boost(.analytical, 5, phrases: [
            "north star", "kpi", "success metrics", "guardrail", "counter metric",
            "define success", "measure success", "measure the success", "primary metric",
            "what metrics", "which metrics", "root cause", "dropped", "decreased", "declined",
            "spiked", "went down", "investigate", "diagnose", "event taxonomy", "instrument",
            "retention", "activation", "funnel", "cohort", "statistical significance"
        ])
        boost(.analytical, 2, phrases: [
            "metric", "okr", "goal", "conversion", "churn", "week over week", "week-over-week", "data"
        ])
        boost(.execution, 5, phrases: [
            "prioritize", "prioritise", "trade-off", "tradeoff", "trade off", "roadmap",
            "deadline", "launch is", "dependency", "separate app", "should we launch", "go/no-go",
            "resources", "one engineer", "scope"
        ])
        boost(.execution, 2, phrases: ["decide", "decision", "ship", "timeline"])
        boost(.productStrategy, 5, phrases: [
            "strategy", "enter the", "market entry", "compete with", "competitor", "competition",
            "build, buy", "build or buy", "buy, or partner", "acquire", "acquisition",
            "product vision", "3 year", "3-year", "5 year", "5-year", "five years", "three years",
            "long term", "long-term", "future of", "next 5 years", "10x", "go to market", "gtm",
            "pricing strategy", "monetiz", "business model", "moat"
        ])
        boost(.productStrategy, 2, phrases: ["market", "vision", "growth", "revenue", "pricing", "industry"])
        boost(.technical, 5, phrases: [
            "api", "database", "sql", "nosql", "latency", "server", "cloud", "machine learning",
            "llm", "model", "algorithm", "architecture", "scal", "cache", "backend", "frontend",
            "tinyurl", "url shortener", "how does", "how would you build"
        ])
        boost(.productSense, 5, phrases: [
            "design a", "design an", "how would you improve", "build a product",
            "build a feature", "new feature for", "improve ", "solve for", "mvp", "product for",
            "favorite product", "least favorite product"
        ])
        boost(.productSense, 2, phrases: [
            "experience", "feature", "pain point", "user", "persona", "onboarding flow"
        ])

        let best = scores.max { lhs, rhs in
            if lhs.value == rhs.value {
                return priorityIndex(lhs.key) > priorityIndex(rhs.key)
            }
            return lhs.value < rhs.value
        }

        if let best, best.value > 0 {
            return best.key
        }
        return .productSense
    }

    private static func priorityIndex(_ competency: PMCompetency) -> Int {
        switch competency {
        case .behavioral: return 0
        case .generalPM: return 1
        case .estimation: return 2
        case .analytical: return 3
        case .execution: return 4
        case .technical: return 5
        case .productStrategy: return 6
        case .productSense: return 7
        }
    }
}
