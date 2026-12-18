import Foundation
import Testing
@testable import PoiseCore

@Suite("PoiseCore PM Intelligence Tests")
struct PoiseCoreTests {
    @Test("QuestionDetector rules and keyword fallback cover all of Aced's question types")
    func testCompetencyClassification() {
        // The similarity index isn't built in unit tests, so this exercises rules + keywords.
        #expect(QuestionDetector.classify(question: "Tell me about a time you disagreed with an engineer on scope.") == .behavioral)
        #expect(QuestionDetector.classify(question: "Design a feature for Google Maps to reduce restaurant wait-time frustration.") == .productSense)
        #expect(QuestionDetector.classify(question: "Instagram Stories completions dropped 12% week over week. How do you investigate?") == .analytical)
        #expect(QuestionDetector.classify(question: "What North Star Metric and guardrail metrics would you choose for Duolingo?") == .analytical)
        #expect(QuestionDetector.classify(question: "We ran an A/B test on onboarding. How do you read the results?") == .analytical)
        #expect(QuestionDetector.classify(question: "You have one engineer and three feature requests. How do you prioritize?") == .execution)
        #expect(QuestionDetector.classify(question: "Estimate the number of piano tuners in Chicago.") == .estimation)
        #expect(QuestionDetector.classify(question: "Should Spotify enter the concert ticketing market, and what's the strategy?") == .productStrategy)
        #expect(QuestionDetector.classify(question: "What is the difference between a GET and a POST request?") == .technical)
        #expect(QuestionDetector.classify(question: "Tell me about yourself and why product management at this company.") == .generalPM)
    }

    @Test("Saved sessions with pre-Aced question types still decode")
    func testLegacyCompetencyDecoding() throws {
        let decoded = try JSONDecoder().decode([PMCompetency].self, from: Data(#"["productKPIs","userPersona","marketResearch","behavioral"]"#.utf8))
        #expect(decoded == [.analytical, .productSense, .productStrategy, .behavioral])
        let round = try JSONDecoder().decode(PMRoundSelection.self, from: Data(#""productVision""#.utf8))
        #expect(round == .productStrategy)
    }

    @Test("QuestionDetector filters small talk and triggers on genuine questions")
    func testAutoTriggerFiltering() {
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Can you hear me okay?") == false)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Nice to meet you thanks for joining") == false)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Yes") == false)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "How would you define success metrics for YouTube Shorts?") == true)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Tell me about a time you had to influence a team without authority") == true)
    }

    @Test("StoryMatcher prioritizes matching themes and keywords from candidate profile")
    func testStoryMatcher() {
        var profile = CandidateProfile.starterTemplate
        profile.stories = [
            STARStory(
                title: "Checkout Funnel Recovery",
                themes: [.dataDecision, .execution],
                situation: "Checkout dropoff spiked on mobile",
                task: "Find why activation fell",
                action: "Segmented Amplitude funnel by iOS version and removed 2 redundant form fields",
                result: "Lifted conversion by 11%",
                learning: "Always slice funnels by device first",
                keyMetrics: ["+11% checkout conversion"]
            ),
            STARStory(
                title: "Design Scope Pushback",
                themes: [.conflict, .leadership],
                situation: "Designer wanted full custom animations before beta",
                task: "Ship beta in 2 weeks",
                action: "Shared latency tradeoffs and aligned on a phased v2 polish sprint",
                result: "Shipped on time with 4.6/5 CSAT",
                learning: "Anchor disagreements in user deadlines",
                keyMetrics: ["Shipped on time", "4.6/5 CSAT"]
            )
        ]

        let conflictMatch = StoryMatcher.match(
            profile: profile,
            question: "Tell me about a time you resolved a disagreement with a designer.",
            competency: .behavioral
        )
        #expect(conflictMatch.topStories.first?.title == "Design Scope Pushback")

        let analyticsMatch = StoryMatcher.match(
            profile: profile,
            question: "How have you used Amplitude funnel data to fix a conversion drop?",
            competency: .analytical
        )
        #expect(analyticsMatch.topStories.first?.title == "Checkout Funnel Recovery")
    }

    @Test("CueParser parses streaming and completed teleprompter output cleanly")
    func testCueParser() {
        let raw = """
        [TYPE] Product KPIs · Duolingo
        [OPENER] I'd start from the daily learning habit before choosing one North Star metric.
        [BEATS]
        - Goal: Drive consistent habit formation without hurting lesson quality.
        - North Star: Weekly learners completing 3+ lessons.
        - Drivers: D1->D7 activation and streak recovery rate.
        - Guardrail: Monitor notification opt-out rate and shallow skim completions.
        [YOU] Tie to your Campus Habit App project where D14 retention jumped 9%.
        [WATCHOUT] Don't confuse raw DAU opens with actual learning value.
        """
        let cue = CueParser.parse(raw, question: "KPIs for Duolingo?", competency: .analytical, isStreaming: false)
        #expect(cue.competencyLabel == "Product KPIs · Duolingo")
        #expect(cue.opener.contains("daily learning habit"))
        #expect(cue.beats.count == 4)
        #expect(cue.beats[1] == "North Star: Weekly learners completing 3+ lessons.")
        #expect(cue.personalTieIn.contains("Campus Habit App"))
        #expect(cue.watchout.contains("raw DAU opens"))
    }

    @Test("LLMClient SSE parsers extract chunks for Gemini, OpenAI, and Anthropic")
    func testSSEParsers() {
        let geminiLine = #"data: {"candidates":[{"content":{"parts":[{"text":"Hello "}]}}]}"#
        #expect(LLMClient.extractStreamText(line: geminiLine, provider: .gemini) == "Hello ")

        let openAILine = #"data: {"choices":[{"delta":{"content":"North Star"}}]}"#
        #expect(LLMClient.extractStreamText(line: openAILine, provider: .openAI) == "North Star")

        let anthropicLine = #"data: {"type":"content_block_delta","delta":{"type":"text_delta","text":"Guardrail"}}"#
        #expect(LLMClient.extractStreamText(line: anthropicLine, provider: .anthropic) == "Guardrail")

        #expect(LLMClient.extractStreamText(line: "data: [DONE]", provider: .openAI) == nil)
    }

    @Test("ProfileStore persists and reloads profile and 0600 settings")
    func testProfileStorePersistence() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("poise-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = ProfileStore(baseDirectory: tempDir)
        var profile = CandidateProfile.starterTemplate
        profile.fullName = "Alex Rivera"
        profile.targetCompany = "Stripe"
        try store.saveProfile(profile)

        let loaded = store.loadProfile()
        #expect(loaded.fullName == "Alex Rivera")
        #expect(loaded.targetCompany == "Stripe")
        #expect(FileManager.default.fileExists(atPath: store.profileMarkdownURL.path))

        var settings = AppSettings()
        settings.llmProvider = .anthropic
        settings.anthropicAPIKey = "sk-ant-test-123"
        try store.saveSettings(settings)

        let loadedSettings = store.loadSettings()
        #expect(loadedSettings.llmProvider == .anthropic)
        #expect(loadedSettings.anthropicAPIKey == "sk-ant-test-123")
    }

    @Test("WAVEncoder creates valid RIFF WAVE header")
    func testWAVEncoder() {
        let wav = WAVEncoder.encodePCM16Mono(samples: [0, 1000, -1000, 0], sampleRate: 16_000)
        #expect(wav.count == 44 + 8)
        let header = String(data: wav.subdata(in: 0..<4), encoding: .ascii)
        let format = String(data: wav.subdata(in: 8..<12), encoding: .ascii)
        #expect(header == "RIFF")
        #expect(format == "WAVE")
    }

    @Test("PromptBuilder generates structured prompts and offline fallbacks for all 10 competencies")
    func testPromptBuilderAndOfflineFallbacks() {
        var profile = CandidateProfile.starterTemplate
        profile.fullName = "Jordan Lee"
        profile.targetCompany = "Figma"

        for competency in PMCompetency.allCases {
            #expect(!competency.frameworkSteps.isEmpty)
            #expect(!competency.sampleQuestions.isEmpty)

            let fallback = PromptBuilder.offlineFallbackCue(
                question: competency.sampleQuestions[0],
                competency: competency,
                profile: profile
            )
            #expect(!fallback.opener.isEmpty)
            #expect(!fallback.beats.isEmpty)
            #expect(!fallback.displayText.isEmpty)

            let payload = PromptBuilder.build(
                question: competency.sampleQuestions[0],
                recentTranscript: "",
                competency: competency,
                profile: profile
            )
            #expect(payload.systemPrompt.contains("Jordan Lee"))
            #expect(payload.userPrompt.uppercased().contains(competency.displayName.uppercased()))
            #expect(payload.userPrompt.contains("FRAMEWORK STEPS:"))
        }

        let followUpPayload = PromptBuilder.build(
            question: "Why choose that guardrail over latency?",
            recentTranscript: "",
            competency: .analytical,
            profile: profile,
            priorCue: TeleprompterCue(
                questionText: "Define KPIs for Figma Dev Mode",
                competency: .analytical,
                opener: "Start with weekly active handoffs.",
                beats: ["North Star: Weekly Dev Mode inspections", "Guardrail: Crash rate"]
            ),
            isFollowUp: true
        )
        #expect(followUpPayload.userPrompt.contains("INTERVIEWER FOLLOW-UP / PROBE:"))
        #expect(followUpPayload.userPrompt.contains("Define KPIs for Figma Dev Mode"))
    }

    @Test("SessionStore persists, lists newest-first, ignores corrupt JSON, exports MD, and deletes cleanly")
    func testSessionStoreLifecycleAndCorruptionResilience() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("poise-sessions-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = SessionStore(baseDirectory: tempDir)
        let t0 = Date(timeIntervalSince1970: 1_700_000_000)
        let older = MeetingSession(
            title: "PM Interview · Acme",
            targetCompany: "Acme",
            startedAt: t0,
            entries: [
                TranscriptEntry(speaker: "Interviewer", isInterviewer: true, text: "Walk me through a launch you led.", timestamp: t0.addingTimeInterval(15)),
                TranscriptEntry(speaker: "You", isInterviewer: false, text: "At my internship I led onboarding.", timestamp: t0.addingTimeInterval(35))
            ],
            cues: [
                SavedCueRecord(
                    timestamp: t0.addingTimeInterval(17),
                    questionText: "Walk me through a launch you led.",
                    competency: .behavioral,
                    opener: "Start with the stakes.",
                    beats: ["Owned onboarding scope", "Lifted D7 +14%"],
                    personalTieIn: "Onboarding story",
                    watchout: "Use I not we"
                )
            ]
        )
        let newer = MeetingSession(
            title: "PM Interview · Stripe",
            targetCompany: "Stripe",
            startedAt: t0.addingTimeInterval(3600),
            entries: [TranscriptEntry(speaker: "Interviewer", isInterviewer: true, text: "Define KPIs for Stripe Billing.", timestamp: t0.addingTimeInterval(3610))]
        )

        try store.save(older)
        try store.save(newer)

        // Inject a corrupted JSON file to verify resilience
        let corruptURL = store.sessionsDirectory.appendingPathComponent("corrupt_session.json")
        try "{not valid json".write(to: corruptURL, atomically: true, encoding: .utf8)

        let listed = store.listSessions()
        #expect(listed.count == 2)
        #expect(listed.first?.title == "PM Interview · Stripe")
        #expect(listed.last?.entries.count == 2)

        let md = try String(contentsOf: store.markdownURL(for: older), encoding: .utf8)
        #expect(md.contains("# PM Interview · Acme"))
        #expect(md.contains("[0:15] THEM:"))
        #expect(md.contains("[0:35] ME:"))
        #expect(md.contains("## Generated Cues"))

        try store.delete(older)
        #expect(store.listSessions().count == 1)
        #expect(!FileManager.default.fileExists(atPath: store.markdownURL(for: older).path))

        try store.deleteAll()
        #expect(store.listSessions().isEmpty)
        #expect(!FileManager.default.fileExists(atPath: store.markdownURL(for: newer).path))
    }

    @Test("TranscriptUtils cleans Whisper silence tokens, combines split questions, and filters acoustic echo")
    func testTranscriptUtilsEdgeCases() {
        #expect(TranscriptUtils.cleanWhisperNoise("[BLANK_AUDIO]   [Silence]  ") == "")
        #expect(TranscriptUtils.cleanWhisperNoise("(music) How would you measure success? [inaudible]") == "How would you measure success?")

        let combined = TranscriptUtils.combine(
            buffer: "Tell me about a time",
            partial: "you disagreed with an engineer"
        )
        #expect(combined == "Tell me about a time you disagreed with an engineer")
        #expect(TranscriptUtils.combine(buffer: "How would you", partial: "How would you measure churn?") == "How would you measure churn?")

        // Acoustic speaker-bleed echo check
        let interviewerLines = ["How would you define success metrics for YouTube Shorts?"]
        #expect(TranscriptUtils.isAcousticEcho(
            micUtterance: "How would you define success metrics for YouTube Shorts",
            recentInterviewerTexts: interviewerLines
        ) == true)
        #expect(TranscriptUtils.isAcousticEcho(
            micUtterance: "First I would clarify whether we care most about creator supply or viewer retention",
            recentInterviewerTexts: interviewerLines
        ) == false)
    }

    @Test("CueParser handles partial streams, numbered bullets, and untagged fallback prose")
    func testCueParserEdgeCases() {
        let partial = "[TYPE] Analytics\n[OPENER] Let's sanity check logging first."
        let parsedPartial = CueParser.parse(partial, question: "Drop?", competency: .analytical, isStreaming: true)
        #expect(parsedPartial.isStreaming == true)
        #expect(parsedPartial.opener == "Let's sanity check logging first.")
        #expect(parsedPartial.beats.isEmpty)

        let untagged = """
        Start by clarifying the user goal.
        1. Segment new vs returning riders.
        2) Check iOS vs Android conversion.
        • Inspect recent release flags.
        """
        let fallbackCue = CueParser.parse(untagged, question: "Drop?", competency: .analytical, isStreaming: false)
        #expect(fallbackCue.opener == "Start by clarifying the user goal.")
        #expect(fallbackCue.beats == [
            "Segment new vs returning riders.",
            "Check iOS vs Android conversion.",
            "Inspect recent release flags."
        ])
    }

    @Test("LLMClient retries transient 503 errors, handles 429 rate limits, and builds valid requests")
    func testLLMClientResilience() async throws {
        final class StubURLProtocol: URLProtocol, @unchecked Sendable {
            nonisolated(unsafe) static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                guard let handler = Self.handler else { return }
                do {
                    let (response, data) = try handler(request)
                    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                    client?.urlProtocol(self, didLoad: data)
                    client?.urlProtocolDidFinishLoading(self)
                } catch {
                    client?.urlProtocol(self, didFailWithError: error)
                }
            }
            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        let session = URLSession(configuration: config)
        let client = LLMClient(session: session)

        var settings = AppSettings()
        settings.llmProvider = .gemini
        settings.geminiAPIKey = "test-key"
        let payload = PromptBuilder.build(question: "Define KPIs", recentTranscript: "", competency: .analytical, profile: .starterTemplate)

        // 1. Test 503 transient failure followed by 200 SSE stream recovery
        nonisolated(unsafe) var attempts = 0
        StubURLProtocol.handler = { req in
            attempts += 1
            if attempts == 1 {
                let res = HTTPURLResponse(url: req.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!
                return (res, Data())
            }
            let res = HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let sse = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"[OPENER] Recovered cleanly\"}]},\"finishReason\":\"STOP\"}]}\n\n"
            return (res, Data(sse.utf8))
        }

        let recovered = try await client.streamCue(payload: payload, settings: settings) { _ in }
        #expect(attempts == 2)
        #expect(recovered == "Recovered cleanly")

        // 2. Test 429 rate limit surfaces clean LLMError.rateLimited
        StubURLProtocol.handler = { req in
            let res = HTTPURLResponse(url: req.url!, statusCode: 429, httpVersion: nil, headerFields: nil)!
            return (res, Data())
        }
        var caughtRateLimit = false
        do {
            _ = try await client.streamCue(payload: payload, settings: settings) { _ in }
        } catch LLMError.rateLimited {
            caughtRateLimit = true
        }
        #expect(caughtRateLimit == true)

        // 3. Test empty WAV edge case
        let emptyWAV = WAVEncoder.encodePCM16Mono(samples: [], sampleRate: 16_000)
        #expect(emptyWAV.count == 44)
    }

    @Test("All 4 LLM providers build valid requests, skip malformed SSE, and reject empty streams")
    func testAllLLMProvidersAndStreamEdgeCases() async throws {
        let client = LLMClient()
        let payload = PromptBuilder.build(
            question: "How would you improve Google Maps?",
            recentTranscript: "",
            competency: .productSense,
            profile: .starterTemplate
        )

        // Gemini
        var geminiSettings = AppSettings(llmProvider: .gemini, llmModel: "gemini-3.5-flash-lite", geminiAPIKey: "g-key")
        let geminiReq = try client.buildRequest(payload: payload, settings: geminiSettings)
        #expect(geminiReq.timeoutInterval == 18)
        #expect(geminiReq.value(forHTTPHeaderField: "x-goog-api-key") == "g-key")
        #expect(geminiReq.url?.absoluteString.contains("gemini-3.5-flash-lite:streamGenerateContent?alt=sse") == true)

        // OpenAI
        let openAISettings = AppSettings(llmProvider: .openAI, llmModel: "gpt-4o-mini", openAIAPIKey: "o-key")
        let openAIReq = try client.buildRequest(payload: payload, settings: openAISettings)
        #expect(openAIReq.value(forHTTPHeaderField: "Authorization") == "Bearer o-key")

        // Anthropic
        let anthropicSettings = AppSettings(llmProvider: .anthropic, llmModel: "claude-3-5-haiku-latest", anthropicAPIKey: "a-key")
        let anthropicReq = try client.buildRequest(payload: payload, settings: anthropicSettings)
        #expect(anthropicReq.value(forHTTPHeaderField: "x-api-key") == "a-key")
        #expect(anthropicReq.value(forHTTPHeaderField: "anthropic-version") == "2023-06-01")

        // Local OpenAI-compatible (no key required)
        let localSettings = AppSettings(llmProvider: .localOpenAI, llmModel: "llama3")
        #expect(localSettings.isLLMConfigured == true)
        let localReq = try client.buildRequest(payload: payload, settings: localSettings)
        #expect(localReq.url?.absoluteString == "http://127.0.0.1:8080/v1/chat/completions")

        // Missing key error
        geminiSettings.geminiAPIKey = "   "
        var threwMissing = false
        do {
            _ = try await client.streamCue(payload: payload, settings: geminiSettings) { _ in }
        } catch LLMError.missingAPIKey(.gemini) {
            threwMissing = true
        }
        #expect(threwMissing == true)

        // Malformed SSE lines are ignored without throwing
        #expect(LLMClient.extractStreamText(line: "data: {broken json", provider: .gemini) == nil)
        #expect(LLMClient.extractStreamText(line: ": keepalive", provider: .openAI) == nil)
    }

    @Test("SessionStore incremental auto-saves overwrite single session file and ProfileStore sets 0600")
    func testIncrementalSessionOverwriteAndPermissions() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("poise-edge-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let profileStore = ProfileStore(baseDirectory: tempDir)
        var settings = AppSettings()
        settings.geminiAPIKey = "secret-test-key"
        try profileStore.saveSettings(settings)

        let attrs = try FileManager.default.attributesOfItem(atPath: profileStore.settingsURL.path)
        let perms = attrs[.posixPermissions] as? Int
        #expect(perms == 0o600)

        let sessionStore = SessionStore(baseDirectory: tempDir)
        var session = MeetingSession(title: "PM Interview · Figma", targetCompany: "Figma")
        for i in 1...4 {
            session.entries.append(TranscriptEntry(speaker: "Interviewer", isInterviewer: true, text: "Question \(i)"))
            try sessionStore.save(session)
        }

        let files = try FileManager.default.contentsOfDirectory(atPath: sessionStore.sessionsDirectory.path)
        let jsonFiles = files.filter { $0.hasSuffix(".json") }
        let mdFiles = files.filter { $0.hasSuffix(".md") }
        #expect(jsonFiles.count == 1)
        #expect(mdFiles.count == 1)
        #expect(sessionStore.listSessions().first?.entries.count == 4)
    }

    @Test("Boundary edge cases: empty profile, clipped prompts, partial bullet streams, and Whisper errors")
    func testBoundaryEdgeCases() async throws {
        // 1. Empty profile doesn't crash StoryMatcher or PromptBuilder
        let emptyProfile = CandidateProfile(
            fullName: "Test User",
            headline: "",
            targetRole: "APM",
            targetCompany: "",
            companyBrief: String(repeating: "A", count: 5_000),
            whyPM: "",
            whyThisCompany: "",
            skillsAndTools: "",
            resumeHighlights: String(repeating: "B", count: 5_000),
            stories: [],
            projects: []
        )
        let matched = StoryMatcher.match(profile: emptyProfile, question: "Tell me about yourself", competency: .generalPM)
        #expect(matched.topStories.isEmpty)
        #expect(matched.topProjects.isEmpty)

        let payload = PromptBuilder.build(
            question: "Tell me about yourself",
            recentTranscript: "",
            competency: .generalPM,
            profile: emptyProfile
        )
        #expect(payload.userPrompt.count < 5_500) // 10K of input clipped: resume at 3,000, brief at 800

        let fallback = PromptBuilder.offlineFallbackCue(question: "Tell me about yourself", competency: .generalPM, profile: emptyProfile)
        #expect(fallback.opener.contains("this team"))

        // 2. Round override forces classification
        #expect(QuestionDetector.classify(question: "What metrics matter?", overrideSelection: .productStrategy) == .productStrategy)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "   ") == false)

        // 3. CueParser strips dangling partial bullet prefixes mid-stream and handles CRLF
        let crlf = "[type] Sense\r\n[opener] Clarify goal.\r\n[beats]\r\n- \r\n- Pick segment\r\n"
        let cue = CueParser.parse(crlf, question: "Design X", competency: .productSense, isStreaming: true)
        #expect(cue.competencyLabel == "Sense")
        #expect(cue.beats == ["Pick segment"])

        // 4. WhisperClient validates missing config/binary cleanly
        let whisper = WhisperClient()
        let emptySettings = AppSettings(whisperCLIPath: "/nonexistent/whisper-cli", whisperModelPath: "")
        var missingKeyErr = false
        do {
            _ = try await whisper.transcribeWAV(wavData: Data(), provider: .groqWhisper, settings: emptySettings)
        } catch WhisperError.missingAPIKey {
            missingKeyErr = true
        }
        #expect(missingKeyErr == true)

        var invalidBinErr = false
        do {
            _ = try await whisper.transcribeWAV(wavData: Data(), provider: .localWhisperCLI, settings: emptySettings)
        } catch WhisperError.invalidBinary {
            invalidBinErr = true
        }
        #expect(invalidBinErr == true)
    }

    @Test("ResponseRuleEnforcer catches rule violations, sanitizes output, and passes all 10 PM fallbacks")
    func testStrictRuleEnforcementAndEvalRubric() {
        let dirty = "[OPENER] Great question! **We** should leverage holistic synergy — and ship fast."
        let clean = ResponseRuleEnforcer.sanitizeForMinimalChat(dirty)
        #expect(!clean.contains("[OPENER]"))
        #expect(!clean.contains("Great question!"))
        #expect(!clean.contains("**"))
        #expect(!clean.contains("—"))

        // Bad KPI response (missing guardrail, uses buzzword + em dash + meta preamble)
        let badKPI = "Great question! We should leverage total signups as our North Star — nothing else matters."
        let badReport = ResponseRuleEnforcer.evaluate(response: badKPI, competency: .analytical)
        #expect(badReport.passed == false)
        let rules = Set(badReport.violations.map(\.rule))
        #expect(rules.contains("noMetaOpeners"))
        #expect(rules.contains("noBuzzwords"))
        #expect(rules.contains("noEmDashes"))
        #expect(rules.contains("kpiGuardrail"))

        // Good KPI response
        let goodKPI = "I'd pick weekly active learners completing 3+ lessons as our North Star metric. Pair that with D1-to-D7 activation and a strict guardrail on notification opt-out rate so engagement never hurts trust."
        let goodReport = ResponseRuleEnforcer.evaluate(response: goodKPI, competency: .analytical)
        #expect(goodReport.passed == true)

        // All 10 competencies offline fallback cues pass strict rules cleanly
        for comp in PMCompetency.allCases {
            let cue = PromptBuilder.offlineFallbackCue(question: comp.sampleQuestions[0], competency: comp, profile: .starterTemplate)
            let rep = ResponseRuleEnforcer.evaluate(response: cue.displayText, competency: comp)
            #expect(rep.passed == true)
        }
    }

    @Test("LLMClient generateStrictlyEnforcedCue auto-repairs when first draft breaks PM rules")
    func testStrictCueAutoRepairLoop() async throws {
        final class EvalStubProtocol: URLProtocol, @unchecked Sendable {
            nonisolated(unsafe) static var callCount = 0
            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
            override func startLoading() {
                Self.callCount += 1
                let reply: String
                if Self.callCount == 1 {
                    // Fails KPI rule (missing guardrail, includes buzzword)
                    reply = "Let's leverage total user signups for our North Star metric across the board."
                } else {
                    // Passes all strict rules
                    reply = "I'd set weekly completed rides as the North Star metric, because a finished ride is the moment both the rider and the driver actually get value, and it's much harder to game than signups or app opens. Underneath that, I'd track driver supply utilization as an input, since riders only stick around when a car shows up fast, and I'd watch how quickly new riders take their second trip. Then I'd pair it with a guardrail on cancellation rate, so we never grow rides by pushing drivers into trips they don't want. If cancellations creep up while rides grow, that tells me we're buying growth with trust, and I'd slow down and fix the matching first before pushing harder on volume."
                }
                let json = "{\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"\(reply)\"}]},\"finishReason\":\"STOP\"}]}"
                let sse = "data: \(json)\n\n"
                let res = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
                client?.urlProtocol(self, didReceive: res, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Data(sse.utf8))
                client?.urlProtocolDidFinishLoading(self)
            }
            override func stopLoading() {}
        }

        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [EvalStubProtocol.self]
        let client = LLMClient(session: URLSession(configuration: cfg))
        var settings = AppSettings(llmProvider: .gemini, geminiAPIKey: "test-key")
        settings.llmModel = "gemini-3.5-flash-lite"
        let payload = PromptBuilder.build(question: "What KPIs for Uber?", recentTranscript: "", competency: .analytical, profile: .starterTemplate)

        let (finalText, report) = try await client.generateStrictlyEnforcedCue(payload: payload, settings: settings) { _ in }
        #expect(EvalStubProtocol.callCount == 2)
        #expect(report.passed == true)
        #expect(finalText.contains("guardrail"))
    }

    @Test("GeminiLiveClient builds BidiGenerateContent URL, setup JSON, PCM frames, and parses inputTranscription")
    func testGeminiLiveProtocolHelpers() throws {
        let url = GeminiLiveClient.websocketURL(apiKey: "my-key")
        #expect(url?.absoluteString.contains("BidiGenerateContent") == true)
        #expect(url?.absoluteString.contains("key=my-key") == true)

        let setup = try #require(GeminiLiveClient.buildSetupPayload(customVocabulary: ["North Star", "JTBD"]))
        #expect(setup.contains("models/gemini-transcribe-live-1"))
        #expect(setup.contains("inputAudioTranscription"))
        #expect(setup.contains("North Star"))

        let audioJSON = try #require(GeminiLiveClient.buildAudioPayload(samples: [100, -100, 32767]))
        #expect(audioJSON.contains("audio/pcm;rate=16000"))

        let setupEvent = GeminiLiveClient.parseServerMessage(Data(#"{"setupComplete":{}}"#.utf8))
        #expect(setupEvent?.isSetupComplete == true)

        let transcriptData = Data(#"{"serverContent":{"turnComplete":true,"inputTranscription":{"text":"How would you measure retention?"}}}"#.utf8)
        let transcriptEvent = GeminiLiveClient.parseServerMessage(transcriptData)
        #expect(transcriptEvent?.transcriptDelta == "How would you measure retention?")
        #expect(transcriptEvent?.isInterim == false)
        #expect(transcriptEvent?.isTurnComplete == true)

        let interimData = Data(#"{"serverContent":{"interimInputTranscription":{"text":"How would you"}}}"#.utf8)
        let interimEvent = GeminiLiveClient.parseServerMessage(interimData)
        #expect(interimEvent?.transcriptDelta == "How would you")
        #expect(interimEvent?.isInterim == true)
        #expect(interimEvent?.isTurnComplete == false)

        let activityEndData = Data(#"{"serverContent":{},"voiceActivity":{"type":"ACTIVITY_END","audioOffset":"4.200s"}}"#.utf8)
        let activityEndEvent = GeminiLiveClient.parseServerMessage(activityEndData)
        #expect(activityEndEvent?.isTurnComplete == true)
    }

    @Test("CandidateProfile decodes legacy JSON, injects guardrails and extra context, and classifies personal questions")
    func testProfileGuardrailsAndPersonalQuestions() throws {
        let legacyJSON = """
        {
          "fullName": "Alex",
          "headline": "Entry-level Product Manager",
          "targetRole": "Entry-level Product Manager",
          "targetCompany": "Acme",
          "companyBrief": "Consumer tech platform",
          "whyPM": "Love turning ambiguous user pain into shipped products.",
          "whyThisCompany": "Strong company mission",
          "skillsAndTools": "SQL, Figma, Eval design",
          "resumeHighlights": "- PM Intern at Acme Corp",
          "stories": [],
          "projects": []
        }
        """
        var decoded = try JSONDecoder().decode(CandidateProfile.self, from: Data(legacyJSON.utf8))
        #expect(decoded.guardrails.isEmpty)
        #expect(decoded.additionalContext.isEmpty)

        decoded.guardrails = "Never say 50-user beta or name Project Falcon."
        decoded.additionalContext = "MS at State University; work authorization pending; runs and paints."
        let payload = PromptBuilder.build(
            question: "When can you start and do you need visa sponsorship?",
            recentTranscript: "",
            competency: QuestionDetector.classify(question: "When can you start and do you need visa sponsorship?"),
            profile: decoded
        )
        #expect(payload.competency == .generalPM)
        #expect(payload.systemPrompt.contains("NEVER-SAY GUARDRAILS"))
        #expect(payload.systemPrompt.contains("Never say 50-user beta"))
        #expect(payload.userPrompt.contains("work authorization pending"))
        #expect(decoded.toMarkdown().contains("## Never-Say Guardrails"))

        let contractionAnswer = "I'm a recent graduate whose work authorization is pending, so my exact start date depends on when it's approved, and I'm happy to share the details with your recruiting team."
        let evalReport = ResponseRuleEnforcer.evaluate(response: contractionAnswer, competency: .generalPM)
        #expect(evalReport.passed)
    }

    @Test("Cluely conversational voice rules, fast trigger detection, current date injection, and Gemini minimal thinking config")
    func testCluelyVoiceSpeedAndCurrentDate() throws {
        // Short genuine questions trigger automatically, while short small talk stays ignored
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Why PM?") == true)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Why this industry?") == true)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Why this company?") == true)
        #expect(QuestionDetector.looksCompleteQuestion("Tell me about Acme Corp?") == true)
        #expect(QuestionDetector.shouldAutoTrigger(utterance: "Sounds good") == false)

        // Outline bullet lists fail conversational formatting rule
        let bulletOutput = "- Pick one metric like weekly rides.\n- Pair it with cancellation rate as guardrail."
        let bulletReport = ResponseRuleEnforcer.evaluate(response: bulletOutput, competency: .analytical)
        #expect(bulletReport.violations.map(\.rule).contains("conversationalProseOnly"))

        // Current date appears in system prompt and Gemini 3 request includes minimal thinking config
        let payload = PromptBuilder.build(
            question: "Why this industry?",
            recentTranscript: "",
            competency: .generalPM,
            profile: .starterTemplate,
            currentDate: Date(timeIntervalSince1970: 1_797_564_000)
        )
        #expect(payload.systemPrompt.contains("TODAY'S DATE:"))
        #expect(payload.systemPrompt.contains("CLUELY CONVERSATIONAL FORMAT"))

        let client = LLMClient()
        let settings = AppSettings(llmProvider: .gemini, llmModel: "gemini-3.5-flash-lite", geminiAPIKey: "g-key")
        let req = try client.buildRequest(payload: payload, settings: settings)
        let bodyData = try #require(req.httpBody)
        let bodyObj = try #require(try JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        let genCfg = try #require(bodyObj["generationConfig"] as? [String: Any])
        let thinking = try #require(genCfg["thinkingConfig"] as? [String: Any])
        #expect(thinking["thinkingLevel"] as? String == "minimal")

        // A saved silence delay is kept as-is; a missing one defaults to 1.5s
        let legacyCfgData = Data(#"{"silenceTriggerSeconds": 1.6}"#.utf8)
        let decodedSettings = try JSONDecoder().decode(AppSettings.self, from: legacyCfgData)
        #expect(decodedSettings.silenceTriggerSeconds == 1.6)
        let emptyCfg = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        #expect(emptyCfg.silenceTriggerSeconds == 1.5)
        #expect(decodedSettings.useGeminiWebGrounding == false)
        #expect(decodedSettings.hideFromScreenSharing == true)
        #expect(decodedSettings.disableSessionHistory == true)

        // HUD visibility and history toggles round-trip cleanly
        var customHUD = AppSettings()
        customHUD.hideFromScreenSharing = false
        customHUD.disableSessionHistory = false
        let hudData = try JSONEncoder().encode(customHUD)
        let decodedHUD = try JSONDecoder().decode(AppSettings.self, from: hudData)
        #expect(decodedHUD.hideFromScreenSharing == false)
        #expect(decodedHUD.disableSessionHistory == false)
    }

    @Test("DeepgramClient builds Nova-3 WebSocket URL, PCM16 frames, and parses interim/final/UtteranceEnd JSON")
    func testDeepgramProtocolHelpers() throws {
        let req = try #require(DeepgramClient.websocketRequest(apiKey: "dg-secret", keyterms: ["Acme Corp", "North Star"]))
        #expect(req.value(forHTTPHeaderField: "Authorization") == "Token dg-secret")
        let urlStr = try #require(req.url?.absoluteString)
        #expect(urlStr.contains("model=nova-3"))
        #expect(urlStr.contains("encoding=linear16"))
        #expect(urlStr.contains("sample_rate=16000"))
        #expect(urlStr.contains("interim_results=true"))

        let pcm = DeepgramClient.pcm16Data(from: [0x0102, -1])
        #expect(pcm.count == 4)

        let interim = Data(#"{"type":"Results","is_final":false,"speech_final":false,"channel":{"alternatives":[{"transcript":"How would you"}]}}"#.utf8)
        let interimEv = DeepgramClient.parseServerMessage(interim)
        #expect(interimEv?.transcript == "How would you")
        #expect(interimEv?.isFinalSegment == false)

        let finalEv = DeepgramClient.parseServerMessage(Data(#"{"type":"Results","is_final":true,"speech_final":true,"channel":{"alternatives":[{"transcript":"measure retention?"}]}}"#.utf8))
        #expect(finalEv?.isFinalSegment == true)
        #expect(finalEv?.isSpeechEnd == true)

        let endEv = DeepgramClient.parseServerMessage(Data(#"{"type":"UtteranceEnd"}"#.utf8))
        #expect(endEv?.isUtteranceEnd == true)
    }

    @Test("GroundingChecks flag made-up numbers, guardrail phrases, and stiff phrasing")
    func testGroundingChecks() throws {
        let context = "CURRENT QUESTION TO ANSWER: Stories completions dropped 12% week-over-week. SAM sized at 200K+ stores ($50M+). Team of 6."

        // Outside stats stated as fact are flagged, even with "around"
        let madeUp = GroundingChecks.unsupportedNumbers(
            in: "Global ticket revenue sits around thirty billion dollars annually.", groundingText: context)
        #expect(madeUp == ["thirty billion"])
        #expect(!GroundingChecks.unsupportedNumbers(in: "That's about 40% of users.", groundingText: context).isEmpty)
        #expect(!GroundingChecks.unsupportedNumbers(in: "We ran 40 users through it.", groundingText: context).isEmpty)

        // Numbers from the context or question pass, and explicit assumptions pass
        #expect(GroundingChecks.unsupportedNumbers(in: "A 12% drop is big.", groundingText: context).isEmpty)
        #expect(GroundingChecks.unsupportedNumbers(in: "We sized it at 200K stores and $50M.", groundingText: context).isEmpty)
        #expect(GroundingChecks.unsupportedNumbers(in: "Let's say it's a $30 billion market.", groundingText: context).isEmpty)
        #expect(GroundingChecks.unsupportedNumbers(in: "I'd weigh two options over 5 years.", groundingText: context).isEmpty)
        // Compound number words read as one value
        #expect(GroundingChecks.unsupportedNumbers(in: "We sized it at over two hundred thousand stores.", groundingText: context).isEmpty)
        #expect(GroundingChecks.unsupportedNumbers(in: "That's twenty million people.", groundingText: context) == ["twenty million"])
        #expect(GroundingChecks.parseNumberWords("twenty-five") == 25)

        // A cut-off answer is flagged as unfinished
        let cut = ResponseRuleEnforcer.evaluate(response: "Looking out three to five years, job seekers shouldn't be spending", competency: .productStrategy)
        #expect(cut.violations.contains { $0.rule == "unfinishedAnswer" })

        // Guardrails: quoted bans and "NO Name" bans, but not the approved "(say ...)" wording
        let guardrails = """
        - NEVER say removed numbers: NO '15%' or 'under 3%', NO '40 users'.
        - NEVER name specific internal tools: NO Falcon, NO Orion in speech (say 'our internal tools').
        - ONLY allowed numbers: '200K+ stores', '$50M+'.
        """
        let banned = Set(GroundingChecks.bannedPhrases(fromGuardrails: guardrails))
        #expect(banned.isSuperset(of: ["15%", "under 3%", "40 users", "Falcon", "Orion"]))
        #expect(!banned.contains("our internal tools"))
        #expect(!banned.contains("200K+ stores"))
        #expect(GroundingChecks.guardrailHits(in: "We cut errors by 15% using Falcon.", guardrails: guardrails) == ["15%", "Falcon"])
        #expect(GroundingChecks.guardrailHits(in: "Growth hit 120% and we used our internal tools.", guardrails: guardrails).isEmpty)

        // Voice: three or more uncontracted phrases fails the enforcer
        let stiff = "I am excited. I would start with users. We are focused on it. It is simple."
        let report = ResponseRuleEnforcer.evaluate(response: stiff, competency: .generalPM, groundingText: context)
        #expect(report.violations.contains { $0.rule == "voiceContractions" })
        let natural = "I'm excited. I'd start with users, and that's where it's simple for my team."
        let okReport = ResponseRuleEnforcer.evaluate(response: natural, competency: .generalPM, groundingText: context)
        #expect(!okReport.violations.contains { $0.rule == "voiceContractions" })
    }

    @Test("Only behavioral and intro prompts carry personal stories; product questions are approach-only")
    func testStoriesOnlyForExperienceQuestions() throws {
        var profile = CandidateProfile.starterTemplate
        profile.stories = [STARStory(
            title: "Checkout Funnel Recovery", themes: [.dataDecision, .ownership],
            situation: "Checkout conversion fell", task: "Find the cause", action: "Audited the funnel",
            result: "Recovered conversion", learning: "Check logging first", keyMetrics: ["+9% conversion"]
        )]
        let analytics = PromptBuilder.build(question: "Checkout conversion dropped 10%. What do you do?",
                                            recentTranscript: "", competency: .analytical, profile: profile)
        #expect(!analytics.userPrompt.contains("CANDIDATE PERSONAL STORIES"))
        #expect(analytics.userPrompt.contains("PRODUCT-THINKING QUESTION"))

        let behavioral = PromptBuilder.build(question: "Tell me about a time you used data to decide.",
                                             recentTranscript: "", competency: .behavioral, profile: profile)
        #expect(behavioral.userPrompt.contains("CANDIDATE PERSONAL STORIES"))
        #expect(!behavioral.userPrompt.contains("PRODUCT-THINKING QUESTION"))

        // Prompt caching: the system prompt and the profile must be identical across question
        // types, so only the tail of the prompt changes between calls.
        #expect(analytics.systemPrompt == behavioral.systemPrompt)
        let staticPrefix = String(analytics.userPrompt.prefix(200))
        #expect(behavioral.userPrompt.hasPrefix(staticPrefix))
    }
}
