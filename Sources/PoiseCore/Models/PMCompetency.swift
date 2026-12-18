import Foundation

/// Question types follow Aced's PM interview categories (aced.io/courses/pm).
public enum PMCompetency: String, CaseIterable, Codable, Sendable, Identifiable {
    case behavioral
    case productSense
    case productStrategy
    case analytical
    case execution
    case estimation
    case technical
    case generalPM

    public var id: String { rawValue }

    /// Types from before the switch to Aced's categories, so saved sessions still load.
    static let legacyRawValues: [String: PMCompetency] = [
        "analytics": .analytical,
        "productAnalytics": .analytical,
        "productKPIs": .analytical,
        "userResearch": .productSense,
        "userPersona": .productSense,
        "marketResearch": .productStrategy,
        "productVision": .productStrategy
    ]

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        guard let value = PMCompetency(rawValue: raw) ?? PMCompetency.legacyRawValues[raw] else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown question type \(raw)"))
        }
        self = value
    }

    /// Only behavioral and intro questions are about the candidate's own past. Every other
    /// type is a product-thinking question answered with stated assumptions (Aced format),
    /// so outside numbers there are assumptions to reason with, not claims to fact-check.
    public var asksAboutCandidate: Bool {
        self == .behavioral || self == .generalPM
    }

    public var displayName: String {
        switch self {
        case .behavioral: return "Behavioral"
        case .productSense: return "Product Sense"
        case .productStrategy: return "Product Strategy"
        case .analytical: return "Analytical"
        case .execution: return "Execution"
        case .estimation: return "Estimation"
        case .technical: return "Technical"
        case .generalPM: return "Intro & Why PM"
        }
    }

    public var shortLabel: String {
        switch self {
        case .behavioral: return "Behavioral"
        case .productSense: return "Sense"
        case .productStrategy: return "Strategy"
        case .analytical: return "Analytical"
        case .execution: return "Execution"
        case .estimation: return "Estimate"
        case .technical: return "Technical"
        case .generalPM: return "Intro"
        }
    }


    /// Steps from Aced's lessons where they exist (behavioral, product sense, strategy,
    /// analytical). Execution, estimation and technical have no Aced lesson verified yet,
    /// so they use standard PM interview structures.
    public var frameworkSteps: [String] {
        switch self {
        case .behavioral:
            return [
                "Scope & Stakes (make the size of the problem clear)",
                "Named Stakeholders & Real Tension",
                "The Decision I Made + The Alternative I Rejected (50%)",
                "Outcome (what changed)",
                "Transferable Insight"
            ]
        case .productSense:
            return [
                "Clarify (state assumptions)",
                "Strategy: Mission Fit + North Star Metric",
                "Pick 1 User Type (pain, mission fit, willingness to pay)",
                "3 Pain Points -> Pick 1",
                "3 Distinct Solutions -> Pick 1 + Why",
                "MVP: Smallest Feature Set + What I Cut"
            ]
        case .productStrategy:
            return [
                "Clarify Horizon, Success & Constraints",
                "Anchor to Business Goals (how it makes money, stage)",
                "Map the Landscape + Why Now",
                "3 Guiding Principles That Rule Things Out",
                "Options Filtered to 3 or Fewer",
                "Recommend, Beat the Strongest Counter, Say What Would Change My Mind"
            ]
        case .analytical:
            return [
                "Pick the sub-type: metrics/success, root cause (a metric moved), or A/B test",
                "Metrics: Scope -> Product Context & Lifecycle -> Goals of Each Side -> 1 Precise Primary Metric -> 1 Guardrail",
                "Root Cause: Define the Problem -> Internal vs External Buckets -> Triage (external? sudden? one segment? did we ship?) -> Dig Into Likeliest Bucket -> Resolution Path",
                "A/B Test: Hypothesis -> Test Design -> Primary, Tracking & Guardrail Metrics -> Decision -> One Blind Spot"
            ]
        case .execution:
            return [
                "Clarify the Goal & Constraints",
                "Lay Out 2-3 Real Options",
                "Weigh Tradeoffs (user impact, business impact, effort, risk)",
                "Make the Call + Why",
                "How I'd Measure It + Guardrail"
            ]
        case .estimation:
            return [
                "Clarify What's Being Estimated (unit, place, timeframe)",
                "Pick an Approach (bottom-up or top-down) + Write the Equation",
                "State Round-Number Assumptions Per Piece",
                "Do the Math Out Loud",
                "Sanity Check Against Something Known"
            ]
        case .technical:
            return [
                "Clarify How Deep to Go",
                "Explain It Simply First (plain words or an analogy)",
                "How It Works: The Key Pieces",
                "Tradeoffs & Failure Modes",
                "The PM Angle: User Impact & What I'd Ask Engineering"
            ]
        case .generalPM:
            return [
                "Present -> Past -> Future Arc (60s)",
                "2 Concrete Product Moments",
                "Why PM (User + Data + Execution)",
                "Why This Company & Early-Career Fit"
            ]
        }
    }

    public var earlyCareerFocus: String {
        switch self {
        case .behavioral:
            return "Emphasize 'I' over 'we'. Early-career PMs stand out by showing ownership without formal authority, calm disagreement with engineers/designers, and honest reflection on mistakes."
        case .productSense:
            return "Pause to clarify constraints, narrow down to ONE specific user type early instead of solving for everyone, and state an explicit tradeoff in your MVP."
        case .productStrategy:
            return "Take a real position. Tie it to how the company makes money, reject alternatives with reasons, and keep the recommendation to about two sentences."
        case .analytical:
            return "Be systematic, not clever: define the metric precisely, pair it with a guardrail, and for a moved metric triage before guessing a cause."
        case .execution:
            return "Show judgment under constraints: name the options, weigh them out loud, commit to one, and say how you'd know it worked."
        case .estimation:
            return "Structure beats precision. Use round numbers, say every assumption out loud, and sanity-check the final number."
        case .technical:
            return "Explain clearly without pretending to be an engineer. Show you understand how it works, the tradeoffs, and why it matters to users."
        case .generalPM:
            return "Keep your intro tight (under 90 seconds) and connect your actual past projects directly to this company's product stage and users."
        }
    }

    public var commonPitfalls: [String] {
        switch self {
        case .behavioral:
            return [
                "Saying 'we decided' without naming your personal role",
                "Spending 70% of time on backstory and rushing the outcome",
                "Giving a humblebrag instead of a real failure and lesson"
            ]
        case .productSense:
            return [
                "Jumping straight into features in the first 30 seconds",
                "Trying to serve all user segments at once",
                "Listing 5 solutions without prioritizing an MVP or naming a risk"
            ]
        case .productStrategy:
            return [
                "A polished framework with no actual point of view",
                "More than three options on the final shortlist",
                "Ignoring how the company makes money"
            ]
        case .analytical:
            return [
                "Naming a category ('engagement') instead of a precisely defined metric",
                "Skipping the guardrail metric",
                "Jumping to one cause before checking external events, timing, and segments"
            ]
        case .execution:
            return [
                "Listing options without ever making a call",
                "Ignoring effort, risk, or the people affected",
                "No way to tell afterward whether the decision worked"
            ]
        case .estimation:
            return [
                "Jumping to a final number with no equation",
                "Hiding assumptions or using false precision",
                "Never checking whether the answer is plausible"
            ]
        case .technical:
            return [
                "Drowning the interviewer in jargon",
                "Claiming hands-on engineering experience you don't have",
                "Explaining the tech without connecting it to users"
            ]
        case .generalPM:
            return [
                "Reciting your resume chronologically for 4 minutes",
                "Generic praise ('I love your mission') with no product insight"
            ]
        }
    }

    public var sampleQuestions: [String] {
        switch self {
        case .behavioral:
            return [
                "Tell me about a time you disagreed with an engineer or designer and how you resolved it.",
                "Describe a project where you had to make a product decision with incomplete data.",
                "Tell me about a time something you shipped failed or missed expectations."
            ]
        case .productSense:
            return [
                "Design a product experience to help recent college grads manage moving to a new city.",
                "How would you improve Spotify for commuters?",
                "Design a feature for Google Maps to reduce restaurant wait-time frustration.",
                "What's your favorite product right now and one thing you'd change about it?"
            ]
        case .productStrategy:
            return [
                "Should Spotify enter the live concert ticketing market?",
                "Where should Figma's product strategy go next beyond design files?",
                "How would you evaluate whether to build, buy, or partner for an in-app payments workflow?",
                "Pitch a 3-year product vision for LinkedIn aimed at early-career job seekers."
            ]
        case .analytical:
            return [
                "Instagram Stories completions dropped 12% week-over-week. How do you investigate?",
                "An A/B test on a shorter onboarding flow increased activation by 4% but lowered D7 retention by 1.5%. What do you do?",
                "What North Star Metric and guardrail metrics would you set for Duolingo's streak feature?",
                "How would you define success for YouTube Shorts?"
            ]
        case .execution:
            return [
                "You have one engineer for a quarter and three feature requests from sales. How do you decide what to build?",
                "Your launch is in two weeks and a key dependency slips by a month. What do you do?"
            ]
        case .estimation:
            return [
                "Estimate the daily number of food delivery orders in Chicago.",
                "Size the US market for AI meeting note-takers for university students.",
                "How many Uber rides happen in New York City on a Friday night?"
            ]
        case .technical:
            return [
                "How would you explain cloud computing to your grandmother?",
                "What is the difference between a POST request and a GET request?",
                "How would you design a URL shortener like TinyURL?"
            ]
        case .generalPM:
            return [
                "Tell me about yourself and why you're pursuing early-career Product Management.",
                "Why this company, and what makes you a strong fit for this APM team?"
            ]
        }
    }
}

public enum PMRoundSelection: String, CaseIterable, Codable, Sendable, Identifiable {
    case auto
    case behavioral
    case productSense
    case productStrategy
    case analytical
    case execution
    case estimation
    case technical
    case generalPM

    public var id: String { rawValue }

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        if let value = PMRoundSelection(rawValue: raw) {
            self = value
        } else if let legacy = PMCompetency.legacyRawValues[raw], let value = PMRoundSelection(rawValue: legacy.rawValue) {
            self = value
        } else {
            self = .auto
        }
    }

    public var displayName: String {
        if self == .auto { return "Auto Detect" }
        return competency?.displayName ?? rawValue
    }

    public var shortLabel: String {
        if self == .auto { return "Auto" }
        return competency?.shortLabel ?? rawValue
    }

    public var competency: PMCompetency? {
        self == .auto ? nil : PMCompetency(rawValue: rawValue)
    }
}
