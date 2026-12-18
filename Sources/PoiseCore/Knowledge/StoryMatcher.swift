import Foundation

public struct MatchedPersonalContext: Sendable {
    public let topStories: [STARStory]
    public let topProjects: [ProductProject]

    public init(topStories: [STARStory], topProjects: [ProductProject]) {
        self.topStories = topStories
        self.topProjects = topProjects
    }
}

public enum StoryMatcher {
    public static func match(
        profile: CandidateProfile,
        question: String,
        competency: PMCompetency,
        maxStories: Int = 2,
        maxProjects: Int = 2
    ) -> MatchedPersonalContext {
        let tokens = tokenize(question)
        let preferredThemes = themes(for: competency, questionLower: question.lowercased())

        let rankedStories = profile.stories
            .map { story -> (STARStory, Int) in
                var score = 0
                for theme in story.themes where preferredThemes.contains(theme) {
                    score += 5
                }
                let haystack = [
                    story.title,
                    story.situation,
                    story.task,
                    story.action,
                    story.result,
                    story.learning,
                    story.keyMetrics.joined(separator: " ")
                ].joined(separator: " ").lowercased()

                for token in tokens where haystack.contains(token) {
                    score += 2
                }
                if !story.title.hasPrefix("[") {
                    score += 1
                }
                return (story, score)
            }
            .sorted { $0.1 > $1.1 }
            .prefix(maxStories)
            .map(\.0)

        let rankedProjects = profile.projects
            .map { project -> (ProductProject, Int) in
                var score = 0
                let haystack = [
                    project.name,
                    project.role,
                    project.problem,
                    project.targetPersona,
                    project.solutionAndTradeoffs,
                    project.metricsAndImpact
                ].joined(separator: " ").lowercased()

                for token in tokens where haystack.contains(token) {
                    score += 2
                }
                if competency == .productSense || competency == .analytical || competency == .execution {
                    score += 2
                }
                if !project.name.hasPrefix("[") {
                    score += 1
                }
                return (project, score)
            }
            .sorted { $0.1 > $1.1 }
            .prefix(maxProjects)
            .map(\.0)

        return MatchedPersonalContext(
            topStories: Array(rankedStories),
            topProjects: Array(rankedProjects)
        )
    }

    /// Which candidate story an answer actually retells, judged by how many of the story's
    /// distinctive words (5+ letters) show up in the answer. Returns nil when no story
    /// shares at least `minimumShared` of them, which usually means the answer drifted
    /// away from every real story.
    public static func storyUsed(in answer: String, candidates: [STARStory], minimumShared: Int = 6) -> STARStory? {
        let answerWords = Set(distinctiveWords(answer))
        let scored = candidates.map { story -> (STARStory, Int) in
            let storyText = [story.title, story.situation, story.task, story.action, story.result].joined(separator: " ")
            return (story, Set(distinctiveWords(storyText)).intersection(answerWords).count)
        }
        guard let best = scored.max(by: { $0.1 < $1.1 }), best.1 >= minimumShared else { return nil }
        return best.0
    }

    private static func distinctiveWords(_ text: String) -> [String] {
        let common: Set<String> = ["about", "after", "again", "because", "before", "being", "could", "every", "first",
                                   "their", "there", "these", "thing", "things", "think", "those", "where", "which",
                                   "while", "would", "really", "people", "users", "should", "still", "other"]
        return text.lowercased()
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { $0.count >= 5 && !common.contains($0) }
    }

    private static func themes(for competency: PMCompetency, questionLower: String) -> Set<StoryTheme> {
        var result: Set<StoryTheme> = []
        switch competency {
        case .behavioral:
            if questionLower.contains("conflict") || questionLower.contains("disagree") || questionLower.contains("push") {
                result.insert(.conflict)
                result.insert(.leadership)
            }
            if ["fail", "mistake", "wrong", "broke", "missed", "setback", "regret", "weakness", "struggle"].contains(where: questionLower.contains) {
                result.insert(.failure)
            }
            if questionLower.contains("data") || questionLower.contains("metric") {
                result.insert(.dataDecision)
            }
            if questionLower.contains("user") || questionLower.contains("customer") || questionLower.contains("research") || questionLower.contains("feedback") || questionLower.contains("critic") {
                result.insert(.userEmpathy)
            }
            if result.isEmpty {
                result = [.ownership, .ambiguity, .execution, .leadership]
            }
        case .analytical, .estimation:
            result = [.dataDecision, .execution]
        case .execution:
            result = [.execution, .ownership]
        case .technical:
            result = [.execution, .ambiguity]
        case .productSense, .productStrategy:
            result = [.ambiguity, .ownership, .userEmpathy]
        case .generalPM:
            result = [.ownership, .leadership, .userEmpathy]
        }
        return result
    }

    private static func tokenize(_ text: String) -> [String] {
        let stopWords: Set<String> = [
            "the", "and", "for", "that", "this", "with", "you", "your", "how",
            "would", "what", "why", "when", "where", "about", "tell", "time",
            "into", "from", "have", "were", "was", "are", "can", "could", "should"
        ]
        return text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count >= 4 && !stopWords.contains($0) }
    }
}
