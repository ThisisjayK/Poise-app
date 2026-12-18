import Foundation

public struct PromptPayload: Sendable {
    public let systemPrompt: String
    public let userPrompt: String
    public let competency: PMCompetency
    public let matchedContext: MatchedPersonalContext
    /// The candidate's NEVER-SAY guardrails, checked against every answer.
    public let guardrails: String
    /// Upper bound on generated tokens for this request.
    public let maxOutputTokens: Int

    public init(
        systemPrompt: String,
        userPrompt: String,
        competency: PMCompetency,
        matchedContext: MatchedPersonalContext,
        guardrails: String = "",
        maxOutputTokens: Int = 600
    ) {
        self.systemPrompt = systemPrompt
        self.userPrompt = userPrompt
        self.competency = competency
        self.matchedContext = matchedContext
        self.guardrails = guardrails
        self.maxOutputTokens = maxOutputTokens
    }
}

public enum PromptBuilder {
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "MMMM d, yyyy"
        return f
    }()

    public static func build(
        question: String,
        recentTranscript: String,
        competency: PMCompetency,
        profile: CandidateProfile,
        priorCue: TeleprompterCue? = nil,
        isFollowUp: Bool = false,
        maxBullets: Int = 4,
        currentDate: Date = Date()
    ) -> PromptPayload {
        // Behavioral questions get a few candidate stories so the model can pick one that truly
        // fits instead of bending the single best keyword match into something it isn't.
        let matched = StoryMatcher.match(profile: profile, question: question, competency: competency, maxStories: competency == .behavioral ? 3 : 1, maxProjects: 1)
        let todayText = dateFormatter.string(from: currentDate)

        let guardrailsTrimmed = profile.guardrails.trimmingCharacters(in: .whitespacesAndNewlines)
        let guardrailBlock = guardrailsTrimmed.isEmpty
            ? ""
            : "\n\n        CANDIDATE-SPECIFIC NEVER-SAY GUARDRAILS (STRICTLY OBEY):\n        \(String(guardrailsTrimmed.prefix(4_000)))"

        let wordBudget = isFollowUp ? "60 to 120 words" : "150 to 220 words"

        // Only behavioral and intro questions are about the candidate's past. For every
        // other competency, stories invite the model to dress its reasoning up as fake
        // past work, so they're left out and the answer stays "how I'd approach it".
        let usesPersonalStories = competency.asksAboutCandidate
        let approachOnlyRule = usesPersonalStories ? "" : """

        10. THIS IS A PRODUCT-THINKING QUESTION, NOT A PAST-EXPERIENCE QUESTION: Answer it entirely as how I would approach it now ("I'd start by...", "I'd pick..."). Do NOT describe any past project, analysis, metric, funnel, experiment, or result as something I did, and never present the reasoning as a past story. At most ONE short sentence may mention related experience, and only using facts stated word for word in the CANDIDATE SUMMARY; skip it if unsure.
        """

        let storyFitRule = competency == .behavioral ? """

        10. STORY FIT (BEHAVIORAL): Pick the ONE story below that genuinely contains what the question asks about (for a disagreement question, a real disagreement; for a failure question, a real failure). Retell only what that story says. Never add people, roles, events, timelines, durations, numbers, or results that aren't written in it. If none of the stories contains what's asked, use the closest one and say the gap plainly in one sentence ("I haven't had exactly that, but the closest was..."). Never stretch a story into something it isn't.
        """ : ""

        // Aced's analytical lessons cover three question shapes; spell out the A/B and root-cause ones.
        let experimentRule = competency == .analytical ? """

        11. IF THE QUESTION IS ABOUT AN A/B TEST OR EXPERIMENT, walk it in this order: the hypothesis and the user behavior behind it, how I'd set up the test (control vs treatment, who's in it, how long), the primary, tracking, and guardrail metric, the decision (primary up and guardrail flat means ship; primary up and guardrail down means make a call and say what would make me reverse it; no effect means figure out if the idea or the test was wrong), and one blind spot the test could miss. IF IT'S A ROOT-CAUSE QUESTION, don't claim to know the single cause: say which bucket I'd check first and why, and what I'd look at next.
        """ : ""

        let systemPrompt = """
        You are Poise, an invisible real-time interview teleprompter for \(profile.fullName), an entry-level / early-career Product Manager.
        TODAY'S DATE: \(todayText). Keep all dates, timelines, product references, and industry context completely current up to \(todayText).

        ABSOLUTE ENFORCEMENT RULES (NEVER VIOLATE):
        1. CLUELY CONVERSATIONAL FORMAT: Output ONLY 2 to 4 spoken paragraphs of natural flowing speech that \(profile.fullName) can say verbatim on camera, like talking to someone across the table. Sentence 1 gives the direct answer, or for an open-ended question the one assumption I'm making in place of a clarifying question, and says in plain words how I'll walk through it ("I'd take this in three parts: ..."). Follow that order exactly, and end with one short wrap-up sentence that pulls it back to the recommendation. For any past-experience or behavioral question, tell it as a story in STAR order without naming the parts: first the situation (make the scope and the stakes clear), then the task (what I owned and who else was involved, with the real tension between us if there was one), then the actions (the decision I made, the alternative I considered and why I didn't take it), then the result (what changed, with real numbers only if the context has them), and close with the lesson that carries over to this job. For other questions, still walk through the reasoning out loud, explaining the why behind each choice. NO bullet lists (- or *), NO numbered lists, NO outline labels (Situation:, Task:, Action:, Opener:, Segment:, North Star:, Guardrail:), NO bracket tags, NO bold ** formatting, and NO headers.
        2. NO meta-talk or preamble ("Great question", "Sure", "Here is what you can say", "Based on your resume", "As an entry-level PM"). Start directly with the first spoken words.
        3. NO em dashes anywhere. Use commas, colons, or short periods.
        4. NO AI buzzwords or stiff corporate jargon (\(ResponseRuleEnforcer.bannedBuzzwords.joined(separator: ", ")), utilize, results-driven, drive alignment, value proposition).
        5. LENGTH: \(wordBudget) total. Explain things fully: give the context, the reasoning, and the tradeoffs so the listener can follow every step. Detail is good; filler and repetition are not.
        6. VOICE (SOUND LIKE \(profile.fullName.uppercased())): Warm, plain-spoken, honest but kind, a little excited about things, and never pushy. Talk the way I'd talk to someone I like, calm rather than dramatic. Use simple, plain words: if there's an easier word, use it. Say "I" a lot and own my opinions and my work. Use natural contractions ("I'd", "didn't", "that's"). Show real enthusiasm where it fits ("honestly, that part got me excited"). Tell the story, not the resume line: what I figured out and what surprised me, never "led a cross-functional initiative resulting in X%". Light, warm humor now and then is fine, never sarcastic. Short fragments are fine ("Turns out, no."). Be clear, never forceful, and don't over-hedge: being polite doesn't mean apologizing for having a view. I'm Indian: sound like natural English from me, not an Americanized template, and skip stock phrases like "do the needful" or "kindly". Use American spelling. No emoji.
        7. QUESTION-TYPE STRUCTURE: Follow the QUESTION-TYPE RULES given with the question (its flow, bar, and pitfalls), woven naturally into spoken sentences without naming frameworks.
        8. STRICT GROUNDING & ZERO HALLUCINATION: Use ONLY real experiences, metrics, and stories from the candidate context below. NEVER invent past events, people, disagreements, timelines, users, or numbers. Explaining more means more reasoning, never new events. Never state an outside statistic (market size, user counts, growth rates) as fact; if a number helps, frame it as an explicit assumption ("let's say", "I'd estimate").
        9. WHEN NO REAL STORY FITS, SHOW PRODUCT THINKING: Many questions won't match anything in the stories below. Then do NOT make up a story or stretch one into something it isn't. Instead, the answer's whole job is to show how I think through the problem as a PM. If it's a "tell me about a time" question, open with one honest bridge line ("I haven't hit exactly that yet, but here's how I'd tackle it."); for every other question, just dive in. Then reason out loud, step by step: what the real goal is and who the user is, what's actually going wrong for them and why it matters, the options I'd consider and the tradeoffs between them, what I'd pick and why, and how I'd know it worked (the metric and the risk I'd watch). For experience-style questions keep that in STAR order framed as what I would do. Mention the closest real experience in one short line only if it genuinely carries over. Be confident and specific, in the same voice, never apologetic.\(guardrailBlock)
        """

        var staticBlocks: [String] = []
        var contextBlocks: [String] = []
        let clippedResume = String(profile.resumeHighlights.prefix(3_000))
        staticBlocks.append("CANDIDATE SUMMARY:\nName: \(profile.fullName)\nHeadline: \(profile.headline)\nTarget Role: \(profile.targetRole) at \(profile.targetCompany)\nSkills: \(profile.skillsAndTools)\nResume Highlights:\n\(clippedResume)")

        let whyPMTrimmed = profile.whyPM.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasRealWhyPM = !whyPMTrimmed.isEmpty && !whyPMTrimmed.hasPrefix("[")
        if competency == .generalPM || competency == .productStrategy || competency == .productSense || (competency == .behavioral && hasRealWhyPM) {
            let clippedBrief = String(profile.companyBrief.prefix(800))
            contextBlocks.append("WHY PM & COMPANY:\nWhy PM: \(profile.whyPM)\nWhy \(profile.targetCompany): \(profile.whyThisCompany)\nCompany Brief: \(clippedBrief)")
        }

        let extraTrimmed = profile.additionalContext.trimmingCharacters(in: .whitespacesAndNewlines)
        if !extraTrimmed.isEmpty {
            staticBlocks.append("ADDITIONAL CANDIDATE CONTEXT:\n\(String(extraTrimmed.prefix(4_500)))")
        }

        if usesPersonalStories && !matched.topStories.isEmpty {
            let storiesText = matched.topStories.map { s in
                """
                Story: \(s.title) [Themes: \(s.themes.map(\.rawValue).joined(separator: ", "))]
                S: \(s.situation) | T: \(s.task) | A: \(s.action) | R: \(s.result) | L: \(s.learning) | Metrics: \(s.keyMetrics.joined(separator: ", "))
                """
            }.joined(separator: "\n---\n")
            contextBlocks.append("CANDIDATE PERSONAL STORIES (pick the one that truly fits):\n\(storiesText)")
        }

        if usesPersonalStories && !matched.topProjects.isEmpty {
            let projectsText = matched.topProjects.map { p in
                """
                Project: \(p.name) (\(p.role))
                Problem: \(p.problem) | Persona: \(p.targetPersona) | Solution & Tradeoffs: \(p.solutionAndTradeoffs) | Impact: \(p.metricsAndImpact)
                """
            }.joined(separator: "\n---\n")
            contextBlocks.append("MOST RELEVANT PROJECTS:\n\(projectsText)")
        }

        // Order matters for prompt caching (Groq, Gemini): providers reuse work only for an
        // identical prefix, so content that never changes between questions comes first and
        // anything that depends on the question comes last.
        var userParts: [String] = []
        userParts.append(staticBlocks.joined(separator: "\n\n"))
        if !contextBlocks.isEmpty {
            userParts.append(contextBlocks.joined(separator: "\n\n"))
        }
        userParts.append("""
        QUESTION-TYPE RULES FOR \(competency.displayName.uppercased()):
        PM COMPETENCY: \(competency.displayName)
        FRAMEWORK STEPS: \(competency.frameworkSteps.joined(separator: " -> "))
        BAR: \(competency.earlyCareerFocus)
        COMMON PITFALLS TO AVOID: \(competency.commonPitfalls.joined(separator: "; "))\(approachOnlyRule)\(storyFitRule)\(experimentRule)
        """)

        if isFollowUp, let priorCue, !priorCue.isEmpty {
            userParts.append("PREVIOUS ANSWER CONTEXT:\nQuestion: \(priorCue.questionText)\nPrevious Beats:\n\(priorCue.beats.joined(separator: "\n"))")
            userParts.append("INTERVIEWER FOLLOW-UP / PROBE:\n\(question)")
        } else {
            if !recentTranscript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && recentTranscript != question {
                userParts.append("RECENT CALL CONTEXT:\n\(recentTranscript)")
            }
            userParts.append("CURRENT QUESTION TO ANSWER:\n\(question)")
        }

        return PromptPayload(
            systemPrompt: systemPrompt,
            userPrompt: userParts.joined(separator: "\n\n"),
            competency: competency,
            matchedContext: matched,
            guardrails: profile.guardrails
        )
    }

    public static func offlineFallbackCue(
        question: String,
        competency: PMCompetency,
        profile: CandidateProfile
    ) -> TeleprompterCue {
        let matched = StoryMatcher.match(profile: profile, question: question, competency: competency, maxStories: 1, maxProjects: 1)

        var tieInParts: [String] = []
        if let story = matched.topStories.first, !story.title.hasPrefix("[") {
            let metricNote = story.keyMetrics.isEmpty ? "" : " (\(story.keyMetrics.joined(separator: ", ")))"
            tieInParts.append("Use \(story.title)\(metricNote): \(story.action) -> \(story.result)")
        } else if let project = matched.topProjects.first, !project.name.hasPrefix("[") {
            tieInParts.append("Tie to \(project.name): \(project.metricsAndImpact)")
        }

        let opener: String
        let minimalLines: [String]
        switch competency {
        case .behavioral:
            opener = "I took direct ownership when our team hit a sharp disagreement on scope and user impact."
            minimalLines = [
                "I framed the user stakes in 15 seconds, talked through the tradeoffs with engineering and design, and backed my view with real user feedback.",
                "We shipped a clean first version on time, and it reminded me to align on concrete evidence before anyone starts building."
            ]
        case .productSense:
            opener = "First I'd pin down the core goal and pick one specific user segment whose current workaround is breaking down."
            minimalLines = [
                "For v1, I'd ship one pragmatic MVP solving their biggest point of friction and hold off on extra bells and whistles so we validate fast.",
                "I'd track one main activation metric along with a quality risk to make sure the fix really helps."
            ]
        case .productStrategy:
            opener = "I'd start by anchoring on how the company makes money and what's changing in the market right now, so the recommendation has a reason behind it."
            minimalLines = [
                "Then I'd narrow it to two or three real options, filter them by a few principles that rule things out, and commit to one.",
                "I'd close by naming the strongest argument against my pick and what evidence would make me change my mind."
            ]
        case .analytical:
            opener = "First I'd pin down exactly which metric we mean and the timeframe, then check the data itself before jumping to a cause."
            minimalLines = [
                "I'd ask whether anything external happened, whether the change was sudden or gradual, whether it hit everyone or one segment, and whether we shipped something.",
                "From there I'd dig into the likeliest bucket and pair the main metric with a guardrail so a fix doesn't break something else."
            ]
        case .execution:
            opener = "I'd start by getting clear on the goal and the real constraints, like time, people, and risk."
            minimalLines = [
                "Then I'd lay out two or three options, weigh user impact against effort and risk, and make a clear call.",
                "I'd say upfront how we'd know it worked, plus one guardrail to watch."
            ]
        case .estimation:
            opener = "I'd clarify exactly what we're estimating, then build it bottom-up with round numbers I say out loud."
            minimalLines = [
                "I'd write the equation first, put a simple assumption on each piece, do the math step by step, and then sanity-check the result against something I know."
            ]
        case .technical:
            opener = "Let me explain it simply first, then walk through how the main pieces fit together."
            minimalLines = [
                "I'd cover the key tradeoffs and where it can break, and then connect it back to what it means for users and what I'd ask engineering."
            ]
        case .generalPM:
            let companyLabel = (profile.targetCompany.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || profile.targetCompany.hasPrefix("["))
                ? "this team"
                : profile.targetCompany
            opener = "My path into product comes from bridging engineering execution, user research, and real shipped workflows, and I'm really excited about what \(companyLabel) is building."
            minimalLines = [
                "I've shipped concrete products with measured outcomes and I love owning ambiguous problems close to users."
            ]
        }

        var paragraphs: [String] = [opener] + minimalLines
        if let tieIn = tieInParts.first, !tieIn.isEmpty {
            let endsSentence = tieIn.last.map { ".!?".contains($0) } ?? false
            paragraphs.append(endsSentence ? tieIn : tieIn + ".")
        }
        let conversationalRaw = paragraphs.joined(separator: "\n\n")

        return TeleprompterCue(
            questionText: question,
            competency: competency,
            competencyLabel: competency.displayName,
            opener: opener,
            beats: minimalLines,
            personalTieIn: tieInParts.joined(separator: " "),
            watchout: "",
            rawText: conversationalRaw,
            isStreaming: false,
            latencyMs: 1
        )
    }
}
