import Foundation

public enum StoryTheme: String, CaseIterable, Codable, Sendable, Identifiable {
    case ownership = "Ownership"
    case conflict = "Conflict & Alignment"
    case failure = "Failure & Learning"
    case dataDecision = "Data-Driven Decision"
    case userEmpathy = "User Research & Empathy"
    case ambiguity = "Ambiguity / 0-to-1"
    case execution = "Execution & Tradeoffs"
    case leadership = "Influence Without Authority"

    public var id: String { rawValue }
}

public struct STARStory: Codable, Sendable, Identifiable, Equatable {
    public var id: UUID
    public var title: String
    public var themes: [StoryTheme]
    public var situation: String
    public var task: String
    public var action: String
    public var result: String
    public var learning: String
    public var keyMetrics: [String]

    public init(
        id: UUID = UUID(),
        title: String,
        themes: [StoryTheme],
        situation: String,
        task: String,
        action: String,
        result: String,
        learning: String,
        keyMetrics: [String] = []
    ) {
        self.id = id
        self.title = title
        self.themes = themes
        self.situation = situation
        self.task = task
        self.action = action
        self.result = result
        self.learning = learning
        self.keyMetrics = keyMetrics
    }
}

public struct ProductProject: Codable, Sendable, Identifiable, Equatable {
    public var id: UUID
    public var name: String
    public var role: String
    public var problem: String
    public var targetPersona: String
    public var solutionAndTradeoffs: String
    public var metricsAndImpact: String

    public init(
        id: UUID = UUID(),
        name: String,
        role: String,
        problem: String,
        targetPersona: String,
        solutionAndTradeoffs: String,
        metricsAndImpact: String
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.problem = problem
        self.targetPersona = targetPersona
        self.solutionAndTradeoffs = solutionAndTradeoffs
        self.metricsAndImpact = metricsAndImpact
    }
}

public struct CandidateProfile: Codable, Sendable, Equatable {
    public var fullName: String
    public var headline: String
    public var targetRole: String
    public var targetCompany: String
    public var companyBrief: String
    public var whyPM: String
    public var whyThisCompany: String
    public var skillsAndTools: String
    public var resumeHighlights: String
    public var stories: [STARStory]
    public var projects: [ProductProject]
    public var guardrails: String
    public var additionalContext: String

    public enum CodingKeys: String, CodingKey {
        case fullName
        case headline
        case targetRole
        case targetCompany
        case companyBrief
        case whyPM
        case whyThisCompany
        case skillsAndTools
        case resumeHighlights
        case stories
        case projects
        case guardrails
        case additionalContext
    }

    public init(
        fullName: String,
        headline: String,
        targetRole: String,
        targetCompany: String,
        companyBrief: String,
        whyPM: String,
        whyThisCompany: String,
        skillsAndTools: String,
        resumeHighlights: String,
        stories: [STARStory],
        projects: [ProductProject],
        guardrails: String = "",
        additionalContext: String = ""
    ) {
        self.fullName = fullName
        self.headline = headline
        self.targetRole = targetRole
        self.targetCompany = targetCompany
        self.companyBrief = companyBrief
        self.whyPM = whyPM
        self.whyThisCompany = whyThisCompany
        self.skillsAndTools = skillsAndTools
        self.resumeHighlights = resumeHighlights
        self.stories = stories
        self.projects = projects
        self.guardrails = guardrails
        self.additionalContext = additionalContext
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        fullName = try container.decode(String.self, forKey: .fullName)
        headline = try container.decode(String.self, forKey: .headline)
        targetRole = try container.decode(String.self, forKey: .targetRole)
        targetCompany = try container.decode(String.self, forKey: .targetCompany)
        companyBrief = try container.decode(String.self, forKey: .companyBrief)
        whyPM = try container.decode(String.self, forKey: .whyPM)
        whyThisCompany = try container.decode(String.self, forKey: .whyThisCompany)
        skillsAndTools = try container.decode(String.self, forKey: .skillsAndTools)
        resumeHighlights = try container.decode(String.self, forKey: .resumeHighlights)
        stories = try container.decodeIfPresent([STARStory].self, forKey: .stories) ?? []
        projects = try container.decodeIfPresent([ProductProject].self, forKey: .projects) ?? []
        guardrails = try container.decodeIfPresent(String.self, forKey: .guardrails) ?? ""
        additionalContext = try container.decodeIfPresent(String.self, forKey: .additionalContext) ?? ""
    }

    public static var starterTemplate: CandidateProfile {
        CandidateProfile(
            fullName: "[Your Name]",
            headline: "Early-Career PM | [Your Background, e.g., CS / Business / Product Intern]",
            targetRole: "Associate Product Manager (APM) / Early-Career PM",
            targetCompany: "[Target Company]",
            companyBrief: "[Paste 3-5 bullets on target company's mission, core product lines, monetization model, and recent launches.]",
            whyPM: "[2-3 sentences on the moment you realized you love connecting user pain, data, and engineering execution.]",
            whyThisCompany: "[2-3 sentences on a real product insight about the company and why their stage/problems excite you.]",
            skillsAndTools: "SQL, Amplitude / Mixpanel, A/B Testing, User Interviews, Figma, PRDs, Cohort & Funnel Analysis",
            resumeHighlights: """
            - [Role / Internship 1]: [1-line scope + top quantified outcome, e.g., Led onboarding redesign for X users, lifting D7 activation +14%]
            - [Role / Campus / Side Project 2]: [1-line scope + top quantified outcome]
            - [Education / Awards]: [Degree, graduation year, relevant honors or leadership]
            """,
            stories: [
                STARStory(
                    title: "[Story 1: Shipping Under Ambiguity / Ownership]",
                    themes: [.ownership, .ambiguity, .dataDecision],
                    situation: "[Context: team size, timeline, and why the problem mattered.]",
                    task: "[What you personally owned without having formal authority.]",
                    action: "[2-3 concrete actions you took: user interviews run, funnel drop-off found, scope cut to hit deadline.]",
                    result: "[Quantified impact: e.g., reduced drop-off by X%, shipped in Y weeks.]",
                    learning: "[What you would measure or communicate earlier next time.]",
                    keyMetrics: ["[+X% activation]", "[Y user interviews]"]
                ),
                STARStory(
                    title: "[Story 2: Resolving Eng/Design Conflict]",
                    themes: [.conflict, .leadership, .execution],
                    situation: "[Where engineering/design disagreed on scope or UX.]",
                    task: "[Align the team without delaying launch or hurting user value.]",
                    action: "[How you listened to both sides, brought user/analytics evidence, and proposed a phased tradeoff.]",
                    result: "[Launched v1 on time with agreed v2 follow-up; metric outcome.]",
                    learning: "[Lesson on framing tradeoffs around user goals instead of opinions.]",
                    keyMetrics: ["[Shipped on time]", "[0 P0 regressions]"]
                ),
                STARStory(
                    title: "[Story 3: Product Failure / Missed Metric]",
                    themes: [.failure, .userEmpathy],
                    situation: "[A feature or launch that underperformed.]",
                    task: "[Diagnose why and decide whether to iterate or sunset.]",
                    action: "[Reviewed funnel logs, talked to churned users, owned the miss transparently.]",
                    result: "[Rolled back/pivoted and recovered metric by X%.]",
                    learning: "[Why validating the core assumption via a lightweight test first matters.]",
                    keyMetrics: ["[Recovered X%]"]
                )
            ],
            projects: [
                ProductProject(
                    name: "[Capstone / Side Project / Internship Feature]",
                    role: "Product Lead / PM Intern",
                    problem: "[Specific user pain and how big the drop-off/friction was.]",
                    targetPersona: "[Exact behavioral persona + current workaround.]",
                    solutionAndTradeoffs: "[What you shipped for v1 and what you intentionally left out.]",
                    metricsAndImpact: "[North Star metric, guardrail metric, and measured result.]"
                )
            ]
        )
    }

    public func toMarkdown() -> String {
        var lines: [String] = []
        lines.append("# Candidate Profile: \(fullName)")
        lines.append("Headline: \(headline)")
        lines.append("Target Role: \(targetRole)")
        lines.append("Target Company: \(targetCompany)")
        lines.append("")
        lines.append("## Skills & Tools")
        lines.append(skillsAndTools)
        lines.append("")
        lines.append("## Why PM")
        lines.append(whyPM)
        lines.append("")
        lines.append("## Why \(targetCompany)")
        lines.append(whyThisCompany)
        lines.append("")
        lines.append("## Company Brief")
        lines.append(companyBrief)
        lines.append("")
        lines.append("## Resume Highlights")
        lines.append(resumeHighlights)
        lines.append("")
        lines.append("## STAR+L Story Bank")
        for story in stories {
            let themesText = story.themes.map(\.rawValue).joined(separator: ", ")
            let metricsText = story.keyMetrics.joined(separator: ", ")
            lines.append("### \(story.title)")
            lines.append("Themes: \(themesText)")
            if !metricsText.isEmpty { lines.append("Metrics: \(metricsText)") }
            lines.append("- Situation: \(story.situation)")
            lines.append("- Task: \(story.task)")
            lines.append("- Action: \(story.action)")
            lines.append("- Result: \(story.result)")
            lines.append("- Learning: \(story.learning)")
            lines.append("")
        }
        lines.append("## Product Projects")
        for project in projects {
            lines.append("### \(project.name) (\(project.role))")
            lines.append("- Problem: \(project.problem)")
            lines.append("- Persona: \(project.targetPersona)")
            lines.append("- Solution & Tradeoffs: \(project.solutionAndTradeoffs)")
            lines.append("- Metrics & Impact: \(project.metricsAndImpact)")
            lines.append("")
        }
        if !additionalContext.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            lines.append("## Additional Context")
            lines.append(additionalContext)
            lines.append("")
        }
        if !guardrails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            lines.append("## Never-Say Guardrails")
            lines.append(guardrails)
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}
