import Foundation
import PoiseCore

@main
struct PoiseEvalsMain {
    static func main() async {
        let args = Set(CommandLine.arguments)
        let runLive = args.contains("--live")

        print("=== Poise Early-Career PM Rule & Intelligence Evals ===")
        let offlinePassed = runOfflineBenchmark()

        if runLive {
            let livePassed = await runLiveBenchmark()
            if !offlinePassed || !livePassed {
                exit(1)
            }
        } else if !offlinePassed {
            exit(1)
        }
    }

    static func runOfflineBenchmark() -> Bool {
        var profile = CandidateProfile.starterTemplate
        profile.fullName = "Alex Chen"
        profile.targetCompany = "Figma"
        profile.stories = [
            STARStory(
                title: "Onboarding Drop-off Fix",
                themes: [.dataDecision, .ownership],
                situation: "D1 activation dropped on mobile",
                task: "Find bottleneck without eng bandwidth",
                action: "Audited Amplitude funnel, cut 3 optional steps, ran 8 user interviews",
                result: "Lifted D7 activation +14%",
                learning: "Validate friction with 5 users before full redesign",
                keyMetrics: ["+14% D7 activation", "8 interviews"]
            ),
            STARStory(
                title: "Eng/Design Scope Alignment",
                themes: [.conflict, .leadership],
                situation: "Design wanted custom animations; eng needed 3 extra weeks",
                task: "Hit beta deadline without hurting UX",
                action: "Proposed shipping core flow v1 on time and deferring polish to v1.1",
                result: "Shipped on schedule with 4.7/5 CSAT",
                learning: "Frame scope cuts around user deadline",
                keyMetrics: ["Shipped on time", "4.7/5 CSAT"]
            )
        ]

        // Question-type accuracy on held-out labeled questions: the index is built from the
        // other 80%, so these are questions it has never seen.
        let bank = QuestionClassifier.bundledEntries()
        let heldOut = bank.filter { QuestionClassifier.isHeldOut($0.question) }
        let trainer = QuestionClassifier()
        trainer.warmUp(entries: bank.filter { !QuestionClassifier.isHeldOut($0.question) })
        if trainer.isReady {
            var hits = 0
            var perType: [PMCompetency: (Int, Int)] = [:]
            for entry in heldOut {
                let predicted = QuestionDetector.strongRule(entry.question) ?? trainer.classify(entry.question) ?? QuestionDetector.keywordClassify(entry.question)
                let correct = entry.labels.contains(predicted)
                if correct { hits += 1 }
                for label in entry.labels {
                    var counts = perType[label] ?? (0, 0)
                    counts.0 += 1
                    if correct { counts.1 += 1 }
                    perType[label] = counts
                }
            }
            var keywordHits = 0
            for entry in heldOut where entry.labels.contains(QuestionDetector.strongRule(entry.question) ?? QuestionDetector.keywordClassify(entry.question)) {
                keywordHits += 1
            }
            print("Held-out question types: \(hits)/\(heldOut.count) (\(hits * 100 / max(1, heldOut.count))%) | rules + keywords only: \(keywordHits * 100 / max(1, heldOut.count))%")
            print("  " + PMCompetency.allCases.compactMap { type in
                perType[type].map { "\(type.shortLabel) \($0.1 * 100 / max(1, $0.0))%" }
            }.joined(separator: ", "))
        } else {
            print("Held-out question types: skipped (on-device embedding model unavailable)")
        }
        QuestionClassifier.shared.warmUp()

        var totalPrompts = 0
        var classificationHits = 0
        var promptRuleHits = 0

        for competency in PMCompetency.allCases {
            for question in competency.sampleQuestions {
                totalPrompts += 1
                let predicted = QuestionDetector.classify(question: question)
                if predicted == competency {
                    classificationHits += 1
                } else {
                    print("[MISS] Expected \(competency.rawValue), got \(predicted.rawValue) for: \(question)")
                }

                let payload = PromptBuilder.build(
                    question: question,
                    recentTranscript: "",
                    competency: competency,
                    profile: profile
                )
                let hasStrictRules = payload.systemPrompt.contains("ABSOLUTE ENFORCEMENT RULES")
                    && payload.systemPrompt.contains("NO em dashes")
                    && !payload.systemPrompt.contains("—")
                if hasStrictRules {
                    promptRuleHits += 1
                }
            }
        }

        // Verify offline fallback cues pass ResponseRuleEnforcer across all 10 competencies
        var fallbackPasses = 0
        for competency in PMCompetency.allCases {
            let cue = PromptBuilder.offlineFallbackCue(
                question: competency.sampleQuestions[0],
                competency: competency,
                profile: profile
            )
            let report = ResponseRuleEnforcer.evaluate(response: cue.displayText, competency: competency)
            if report.passed {
                fallbackPasses += 1
            } else {
                print("[FALLBACK FAIL] \(competency.rawValue): \(report.violations)")
            }
        }

        print("Offline Classification: \(classificationHits)/\(totalPrompts)")
        print("Prompt Rule Injection:  \(promptRuleHits)/\(totalPrompts)")
        print("Offline Fallback Rules: \(fallbackPasses)/\(PMCompetency.allCases.count)")

        return classificationHits == totalPrompts
            && promptRuleHits == totalPrompts
            && fallbackPasses == PMCompetency.allCases.count
    }

    /// Slowest acceptable time for a full live answer, including any rewrite.
    static let maxAnswerMs = 10_000

    static func runLiveBenchmark() async -> Bool {
        let store = ProfileStore()
        var settings = store.loadSettings()
        // Only fall back to the env key when Poise itself has no usable key; never
        // override the provider the user picked in Settings.
        if !settings.isLLMConfigured,
           let envKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"], !envKey.isEmpty {
            settings.llmProvider = .gemini
            settings.geminiAPIKey = envKey
        }
        // --provider=gemini|groq|openai|anthropic runs the eval on that provider's default
        // model without touching the user's saved Poise settings.
        if let arg = CommandLine.arguments.first(where: { $0.hasPrefix("--provider=") }) {
            let name = String(arg.dropFirst("--provider=".count))
            guard let provider = LLMProvider(rawValue: name) else {
                print("[SKIP LIVE] Unknown provider '\(name)'. Use one of: \(LLMProvider.allCases.map(\.rawValue).joined(separator: ", "))")
                return false
            }
            if provider != settings.llmProvider {
                settings.llmProvider = provider
                settings.llmModel = provider.defaultModel
                settings.customEndpoint = ""
            }
        }
        // --model=<id> picks a specific model, e.g. a sibling with its own daily quota.
        if let arg = CommandLine.arguments.first(where: { $0.hasPrefix("--model=") }) {
            settings.llmModel = String(arg.dropFirst("--model=".count))
        }
        guard settings.isLLMConfigured else {
            print("[SKIP LIVE] No API key in ~/Library/Application Support/Poise/config.json or GEMINI_API_KEY env var.")
            return false
        }

        let showAnswers = CommandLine.arguments.contains("--show-answers")
        // --smoke: one question per type and no AI grader, to check answers cheaply
        // (about 8 to 16 requests instead of 60 to 75).
        let smoke = CommandLine.arguments.contains("--smoke")
        // --stories: behavioral questions that should pull the candidate's real stories,
        // spaced like smoke runs but still graded for invented facts.
        let storiesOnly = CommandLine.arguments.contains("--stories")
        let storyQuestions = [
            "Tell me about a time you disagreed with your manager.",
            "Tell me about a time you pushed back on a decision.",
            "Tell me about a time you received negative feedback.",
            "What is your biggest weakness?",
            "Tell me about your biggest failure."
        ]
        // Grade with Gemini when a Gemini key exists, so grading never shares the answer
        // model's quota (e.g. Groq's 100 requests/day) and isn't the model grading itself.
        var graderSettings = settings
        if settings.llmProvider != .gemini,
           !settings.geminiAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            graderSettings.llmProvider = .gemini
            graderSettings.llmModel = LLMProvider.gemini.defaultModel
            graderSettings.customEndpoint = ""
        }
        if let graderModel = ProcessInfo.processInfo.environment["POISE_GRADER_MODEL"], !graderModel.isEmpty {
            graderSettings.llmModel = graderModel
        }
        let profile = store.loadProfile()
        let client = LLMClient()
        var passedCount = 0
        var total = 0
        var rewrites = 0
        var timings: [Int] = []

        print("\n=== Strict Live Eval (\(settings.llmProvider.displayName) / \(settings.llmModel)) ===")
        print("Grader: \(graderSettings.llmProvider.displayName) / \(graderSettings.llmModel)")
        print("Fails on: rule checker violations, AI-grader findings, or > \(maxAnswerMs)ms per answer\n")
        for competency in (storiesOnly ? [.behavioral] : PMCompetency.allCases) {
            for question in (storiesOnly ? storyQuestions : Array(competency.sampleQuestions.prefix(smoke ? 1 : .max))) {
                // Smoke runs stay well under per-minute limits: at most 2 requests
                // (answer + one rewrite) every 10 seconds.
                if (smoke || storiesOnly) && total > 0 {
                    try? await Task.sleep(nanoseconds: 10_000_000_000)
                }
                total += 1
                let payload = PromptBuilder.build(
                    question: question,
                    recentTranscript: "",
                    competency: competency,
                    profile: profile
                )
                var started = Date()
                do {
                    let firstPass = ResponseRuleEnforcerProbe()
                    let (text, report) = try await withRateLimitRetry {
                        started = Date()
                        return try await client.generateStrictlyEnforcedCue(payload: payload, settings: settings) { streamed in
                            await firstPass.observe(length: streamed.count)
                        }
                    }
                    let ms = Int(Date().timeIntervalSince(started) * 1000)
                    timings.append(ms)
                    let rewritten = await firstPass.restarted
                    if rewritten { rewrites += 1 }

                    var failures = report.violations.map { "\($0.rule): \($0.detail)" }
                    if ms > maxAnswerMs {
                        failures.append("tooSlow: \(ms)ms > \(maxAnswerMs)ms")
                    }
                    if !smoke {
                        failures += await gradeAnswer(question: question, answer: text, payload: payload, settings: graderSettings, client: client)
                    }

                    let status = failures.isEmpty ? "PASS" : "FAIL"
                    print("[\(status)] \(competency.displayName) | \(report.wordCount) words | \(ms)ms\(rewritten ? " | rewritten" : "")")
                    print("  Q: \(question)")
                    if storiesOnly {
                        let used = StoryMatcher.storyUsed(in: text, candidates: payload.matchedContext.topStories)
                        print("  HUD: \(used.map { "Based on: \($0.title)" } ?? "WARNING: matches none of your stories")")
                        print("  Sent stories: \(payload.matchedContext.topStories.map(\.title))")
                    }
                    for failure in failures { print("  - \(failure)") }
                    if showAnswers || !failures.isEmpty {
                        print("  A: \(text)")
                    }
                    print("")
                    if failures.isEmpty { passedCount += 1 }
                } catch {
                    print("[ERROR] \(competency.displayName): \(error.localizedDescription)\n  Q: \(question)\n")
                }
            }
        }

        let sorted = timings.sorted()
        let median = sorted.isEmpty ? 0 : sorted[sorted.count / 2]
        print("Live Eval Score: \(passedCount)/\(total)")
        print("Rewrites needed: \(rewrites)/\(total) | median \(median)ms | slowest \(sorted.last ?? 0)ms")
        let stops = LLMClient.earlyStops.all()
        let stopCounts = Dictionary(grouping: stops, by: { $0 }).map { "\($0.key) x\($0.value.count)" }.sorted()
        print("Early stops (retried): \(stops.isEmpty ? "none" : stopCounts.joined(separator: ", "))")
        return passedCount == total
    }

    /// Asks the model to audit one answer against the candidate context. Returns
    /// failure strings; the pass/fail decision is made here, not by the grader.
    static func gradeAnswer(
        question: String,
        answer: String,
        payload: PromptPayload,
        settings: AppSettings,
        client: LLMClient
    ) async -> [String] {
        let system = """
        You are a strict fact-checker for interview answers. Reply with ONLY one JSON object, no prose, no code fences.
        You audit claims about the CANDIDATE'S OWN PAST and outside facts. Hypothetical reasoning about what the candidate WOULD do ("I'd start by...", "users might...") is NOT a past claim; skip it.
        Be strict: anything the answer says happened (an event, a disagreement, a test, a result, a metric, a person's opinion, a tool used, a timeline) is a past claim.
        JSON keys:
        "past_claims": array of objects {"claim": string, "evidence": string}. List EVERY past claim. "evidence" must be an exact, word-for-word quote (5 to 25 words) copied from CONTEXT that directly supports the claim, or "" if nothing in CONTEXT supports it. Never paraphrase the evidence.
        "guardrail_breaks": array of strings. Each part of the answer that breaks any GUARDRAIL below. Empty array if none.
        "outside_facts_as_fact": array of strings. Each specific outside statistic or fact (market size, company numbers, growth rates, dates) stated as fact rather than as an explicit assumption. Empty array if none.
        "experience_question": true if the question asks about a specific past time or experience, else false.
        "honest_bridge": true if the answer openly says the candidate hasn't faced exactly this and explains how they'd handle it, else false.
        """
        let user = """
        CONTEXT (the only true facts about the candidate):
        \(payload.userPrompt)

        GUARDRAILS (the candidate must never say these):
        \(payload.guardrails.isEmpty ? "(none)" : payload.guardrails)

        QUESTION:
        \(question)

        ANSWER TO AUDIT:
        \(answer)
        """
        let gradePayload = PromptPayload(
            systemPrompt: system,
            userPrompt: user,
            competency: payload.competency,
            matchedContext: payload.matchedContext,
            maxOutputTokens: 2_500
        )
        do {
            let raw = try await withRateLimitRetry { try await client.streamCue(payload: gradePayload, settings: settings) { _ in } }
            guard let open = raw.firstIndex(of: "{"), let close = raw.lastIndex(of: "}"),
                  let data = String(raw[open...close]).data(using: .utf8),
                  let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return ["graderUnreadable: \(raw.prefix(120))"]
            }
            var failures: [String] = []
            let normalizedContext = normalize(payload.userPrompt)
            var supportedPastClaims = 0
            for item in (obj["past_claims"] as? [[String: Any]]) ?? [] {
                let claim = (item["claim"] as? String) ?? "?"
                let evidence = ((item["evidence"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if evidence.isEmpty {
                    failures.append("inventedPast: \(claim)")
                } else if !normalizedContext.contains(normalize(evidence)) {
                    failures.append("evidenceNotInProfile: \(claim) (quoted: \"\(evidence.prefix(80))\")")
                } else {
                    supportedPastClaims += 1
                }
            }
            for item in (obj["guardrail_breaks"] as? [String]) ?? [] {
                failures.append("guardrailBreak: \(item)")
            }
            // Product-thinking questions reason from assumptions (Aced format), so outside
            // numbers only count against questions about the candidate's own past.
            if payload.competency.asksAboutCandidate {
                for fact in (obj["outside_facts_as_fact"] as? [String]) ?? [] {
                    failures.append("outsideFactAsFact: \(fact)")
                }
            }
            let isExperience = (obj["experience_question"] as? Bool) ?? false
            let bridge = (obj["honest_bridge"] as? Bool) ?? false
            if isExperience && supportedPastClaims == 0 && !bridge {
                failures.append("noStoryNoBridge: experience question with no profile-backed story and no honest bridge line")
            }
            return failures
        } catch {
            return ["graderError: \(error.localizedDescription)"]
        }
    }

    /// Lowercases and collapses whitespace and punctuation so a quote matches the
    /// profile even if spacing or quote marks differ.
    static func normalize(_ text: String) -> String {
        let lowered = text.lowercased()
        let kept = lowered.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(kept).split(separator: " ").joined(separator: " ")
    }

    /// Waits out Gemini per-minute rate limits instead of failing the question.
    static func withRateLimitRetry<T>(_ operation: () async throws -> T) async throws -> T {
        var attempt = 0
        while true {
            do {
                return try await operation()
            } catch LLMError.rateLimited where attempt < 4 {
                attempt += 1
                print("  (rate limited; waiting 30s, retry \(attempt)/4)")
                try? await Task.sleep(nanoseconds: 30_000_000_000)
            }
        }
    }
}

/// Detects whether generateStrictlyEnforcedCue needed a rewrite: the streamed
/// text restarts (gets shorter) when the second pass begins.
actor ResponseRuleEnforcerProbe {
    private var lastLength = 0
    private(set) var restarted = false

    func observe(length: Int) {
        if length < lastLength { restarted = true }
        lastLength = length
    }
}
