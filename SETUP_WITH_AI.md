# Set up Poise with an AI coding agent

**This file is written for the AI agent** (Claude Code, Codex, Antigravity, Cursor, Copilot, Gemini CLI, Windsurf, or similar). The user cloned this repo and asked you to set up, install or personalize Poise. Follow the three phases below in order.

Poise is a macOS menu-bar teleprompter for interviews. It listens to call audio and shows short answer cues built from the user's own resume and stories. Today it targets **Product Manager interviews only**. More roles (for example software engineering) are planned for later versions.

## Ground rules for you, the agent

- **Confirm with the user before starting each phase**, and summarize what you did at the end of each one.
- **Never ask for, accept, echo, log or write API keys.** The user types keys into the app's Settings window themselves. If the user pastes a key into the chat anyway, do not repeat it or write it anywhere; tell them to put it in Settings and consider rotating it.
- **Never read or edit `~/Library/Application Support/Poise/config.json`.** It holds the API keys.
- **Never invent facts, numbers, employers, dates or metrics** for the user's profile. Ask, or leave a visible placeholder such as `[add metric]`.
- Do not edit source files during setup. If something fails, report the exact command and error.
- Everything stays local. Do not upload the user's resume or profile anywhere.

---

## Phase A: Build and install

Ask: "Ready to build and install Poise into /Applications? This replaces any existing /Applications/Poise.app." Wait for yes.

1. **Check macOS version.** Run `sw_vers -productVersion`. Poise needs **macOS 15 or later** (`Package.swift` sets `.macOS(.v15)`; `Info.plist` sets `LSMinimumSystemVersion` 15.0). If lower, stop and tell the user.
2. **Check developer tools.** Run `xcode-select -p`. If it fails, tell the user to run `xcode-select --install` themselves (it opens a system installer dialog), then continue once it finishes. Also check `swift --version` works.
3. **Build and install.** From the repo root run:
   ```bash
   ./scripts/build_app.sh
   ```
   What the script does (read it if you want to confirm):
   - `swift build -c release` for the `Poise` product, then assembles `Poise.app`.
   - Signs it with the first `Apple Development: ...` identity in the keychain, or the identity in `POISE_SIGN_IDENTITY` if set. If none is found it signs **ad-hoc** and prints a warning.
   - Deletes any existing `/Applications/Poise.app` and moves the new one there.
4. **Tell the user about signing.** If the output says "using ad-hoc", explain: macOS ties privacy permissions to the signature, and an ad-hoc signature changes on every build, so **after each rebuild macOS will ask for Microphone / Screen & System Audio Recording permissions again** (or silently drop them). This is fine for normal use; it only matters if they rebuild often.
5. **Launch.** Run `open /Applications/Poise.app`. Poise has no Dock icon (`LSUIElement` is true); it appears as a waveform icon in the menu bar. An app built locally is normally not quarantined, so macOS usually opens it without a warning. If macOS blocks it, tell the user to open **System Settings > Privacy & Security** and click **Open Anyway** for Poise.
6. On first launch Poise creates `~/Library/Application Support/Poise/` with a placeholder `profile.json` (from `CandidateProfile.starterTemplate`), `profile.md`, and a default `config.json`.

Optional for developers: `./scripts/run_tests.sh` runs the test suite.

Confirm with the user that they see the menu-bar icon, then move on.

---

## Phase B: Personalize the profile (interview)

Ask: "Want me to interview you and fill in your resume, stories and target company? Or would you rather type them in the app?" If they prefer the app, point them to **menu bar icon > Edit My Resume, Stories & Company Info...** and skip to Phase C.

### B1. Interview the user

- Offer to read a resume file they point you to (PDF, DOCX, MD, TXT). Only read files they name.
- Ask, one topic at a time: name and one-line headline; target role; target company and what they know about it (products, monetization, recent launches); why PM; why this company; skills and tools; top 3-5 resume highlights with real numbers.
- Draft **3-5 STAR+L stories** with them (Situation, Task, Action, Result, Learning). Cover different themes: ownership, conflict, a failure, a data-driven decision, user empathy. For each, ask for the real result and metric. If they don't know a number, write `[add metric]` rather than guessing.
- Optionally 1-2 product projects (problem, persona, solution and tradeoffs, metrics).
- Ask for **guardrails**: things the cues must never claim (numbers they can't back up, confidential employers, visa or work-authorization wording, etc.).
- **Targeting:** today Poise only supports PM interviews. Put the user's PM title in `targetRole` (default in the template is `Associate Product Manager (APM) / Early-Career PM`). If they want a non-PM role, tell them it's not supported yet.

### B2. Show the draft and get approval

Show the full draft in readable form (not raw JSON) and ask the user to approve or correct it. Do not write anything until they say yes.

### B3. Write `profile.json`

File: `~/Library/Application Support/Poise/profile.json`. Schema (from `Sources/PoiseCore/Models/CandidateProfile.swift`):

| Key | Type | Notes |
|---|---|---|
| `fullName` | string | **required** |
| `headline` | string | **required** |
| `targetRole` | string | **required** |
| `targetCompany` | string | **required** |
| `companyBrief` | string | **required** |
| `whyPM` | string | **required** |
| `whyThisCompany` | string | **required** |
| `skillsAndTools` | string | **required**, comma-separated is fine |
| `resumeHighlights` | string | **required**, newline-separated `- ` bullets |
| `stories` | array of STARStory | optional, defaults to `[]` |
| `projects` | array of ProductProject | optional, defaults to `[]` |
| `guardrails` | string | optional, defaults to `""` |
| `additionalContext` | string | optional (education, strengths, work auth, voice, interests) |

**STARStory**: `id` (UUID string, e.g. from `uuidgen`), `title`, `themes` (array, see below), `situation`, `task`, `action`, `result`, `learning` (all strings), `keyMetrics` (array of strings). All keys are required.

**`themes` must use these exact strings** (the `StoryTheme` raw values):
`"Ownership"`, `"Conflict & Alignment"`, `"Failure & Learning"`, `"Data-Driven Decision"`, `"User Research & Empathy"`, `"Ambiguity / 0-to-1"`, `"Execution & Tradeoffs"`, `"Influence Without Authority"`.

**ProductProject**: `id` (UUID string), `name`, `role`, `problem`, `targetPersona`, `solutionAndTradeoffs`, `metricsAndImpact` (all strings, all required).

Do not start a story `title`, project `name` or `targetCompany` with `[`: Poise treats values starting with `[` as unfilled template placeholders and ranks or labels them lower.

Example skeleton (replace every value with the user's approved content):

```json
{
  "fullName": "Alex Example",
  "headline": "Early-career PM | CS grad, 2 PM internships",
  "targetRole": "Associate Product Manager (APM) / Early-Career PM",
  "targetCompany": "ExampleCo",
  "companyBrief": "- Mission: ...\n- Core products: ...\n- Monetization: ...",
  "whyPM": "...",
  "whyThisCompany": "...",
  "skillsAndTools": "SQL, A/B testing, Figma, PRDs",
  "resumeHighlights": "- PM Intern, ExampleCo: ... [add metric]\n- ...",
  "stories": [
    {
      "id": "6F1C2B9E-3D4A-4C1B-9E2F-0A1B2C3D4E5F",
      "title": "Shipping onboarding redesign under a deadline",
      "themes": ["Ownership", "Data-Driven Decision"],
      "situation": "...",
      "task": "...",
      "action": "...",
      "result": "... [add metric]",
      "learning": "...",
      "keyMetrics": ["[add metric]"]
    }
  ],
  "projects": [
    {
      "id": "0B7D9C21-5E8F-4A3B-8C6D-1E2F3A4B5C6D",
      "name": "Campus marketplace app",
      "role": "Product Lead",
      "problem": "...",
      "targetPersona": "...",
      "solutionAndTradeoffs": "...",
      "metricsAndImpact": "..."
    }
  ],
  "guardrails": "- Never state revenue numbers.\n- ...",
  "additionalContext": "..."
}
```

Steps, in this order:

1. **Quit Poise first**: `osascript -e 'quit app "Poise"'`. The app holds the profile in memory, and the profile editor saves that copy back to disk when it is closed or the user clicks **Save Profile**, which would overwrite your file.
2. **Back up** any existing file: `cp ~/Library/Application\ Support/Poise/profile.json ~/Library/Application\ Support/Poise/profile.backup-$(date +%Y%m%d-%H%M%S).json` (skip if it doesn't exist).
3. Write the new `profile.json` (UTF-8 JSON).
4. **Validate it parses**: `python3 -m json.tool ~/Library/Application\ Support/Poise/profile.json > /dev/null` (don't use `plutil -lint`; it rejects JSON). Valid JSON is not enough: also check all required keys are present, every `themes` value is in the list above and every `id` is a valid UUID.
5. **Relaunch**: `open /Applications/Poise.app`. Poise reads `profile.json` only at launch.
6. Ask the user to open **Edit My Resume, Stories & Company Info...** and confirm their data shows up. If they see the starter template placeholders instead, the file failed to decode (see Troubleshooting).

Notes:
- `profile.md` in the same folder is a readable copy the app regenerates from `profile.json` every time the profile is saved in the app. You don't need to write it; it refreshes the next time the profile is saved in the app (clicking **Save Profile** or closing the editor).
- The in-app editor (**menu bar icon > Edit My Resume, Stories & Company Info...**) is always an alternative to editing the file.

Confirm with the user, then move on.

---

## Phase C: AI provider, keys and permissions

Ask: "Ready to connect an AI provider and grant macOS permissions? You'll type any API keys into Poise yourself; I won't see them."

### C1. Pick an answer provider (Settings > AI Model)

Tell the user to open **menu bar icon > Settings, API Keys & Permissions...** and go to **AI Model**. Providers (from `LLMProvider` in `Sources/PoiseCore/Models/AppSettings.swift`):

| Provider (as shown in app) | Default model | Key |
|---|---|---|
| Google Gemini (default) | `gemini-3.5-flash-lite` | Gemini API key from Google AI Studio |
| OpenAI | `gpt-4o-mini` | OpenAI API key from the OpenAI platform dashboard |
| Anthropic Claude | `claude-3-5-haiku-latest` | Anthropic API key from the Anthropic Console |
| Groq (free tier, open models) | `openai/gpt-oss-120b` | Groq API key from the GroqCloud console |
| Local Server (llama-server / Ollama) | `local-model` | No key; default endpoint `http://127.0.0.1:8080/v1/chat/completions` |

The user pastes the key into the **API key** field. The **Status** pill shows **Ready** when a key is present (or for the local server). With no key, Poise still shows offline template cues ("No key: offline answers only"). Keys are saved only in `config.json` on this Mac with owner-only (0600) file permissions. The **Advanced** section has a custom endpoint and, for Gemini, an optional "Live Google Search" toggle that the app says needs a paid Gemini plan.

Point the user to each provider's own website to create a key and check pricing; don't guess prices or free-tier limits.

### C2. Pick transcription (Settings > Audio)

**Listen to**: Call + Mic (default), Call Only, or Mic Only (solo practice).

**Transcription > Engine** (from `STTProvider`):
- **Apple Speech (Built-in, Live)**: default, no key. Optional "On-device only" toggle.
- **Deepgram Nova-3**: needs a Deepgram key (from the Deepgram console).
- **Gemini Live**: uses the Gemini key.
- **Local whisper-cli (Offline)**: needs the `whisper-cli` binary (default path `/opt/homebrew/bin/whisper-cli`) and a whisper model `.bin` file path. There is no default model path; the user must set one.
- **OpenAI Whisper API**: uses the OpenAI key.
- **Groq Whisper API (Fast)**: uses the Groq key.

### C3. Grant permissions (Settings > Permissions)

The **Permissions** pane lists three items, each with **Allow…** (opens the right System Settings page) and a **Check Again** button:
- **Screen & System Audio Recording**: needed to hear the other people on the call.
- **Microphone**: needed to hear the user.
- **Speech Recognition**: needed for Apple Speech transcription.

All three live under **System Settings > Privacy & Security**. You cannot grant these for the user; walk them through it. macOS may require quitting and reopening Poise after granting Screen & System Audio Recording.

### C4. Test (Settings > Test)

In the **Test** tab, the user clicks **Behavioral Question** or **Analytical Question**. Each sends one mock question to the answer window (one AI request). They should see a cue that draws on their own stories, and can position the window under their webcam. **Rule check** runs one question per PM interview type and reports pass/fail.

### C5. Shortcuts

All global shortcuts use **Control + Option** (listed in README "Global Hotkeys" and Settings > Shortcuts). The key ones:
- `Control + Option + Space`: start / pause listening
- `Control + Option + Return`: answer now
- `Control + Option + H`: show / hide the answer window
- `Control + Option + Up / Down`: scroll the answer

Wrap up: summarize what's configured and what (if anything) the user still needs to do.

---

## Privacy

- All Poise data lives in `~/Library/Application Support/Poise/` on this Mac: `profile.json`, `profile.md`, `config.json` (settings and keys, 0600), and `sessions/` (only if history saving is on).
- **Meeting history is not saved by default** (`disableSessionHistory` defaults to true). It can be turned on in **Settings > HUD > History**.
- "Hide from screen sharing" is on by default (Settings > HUD).
- Audio is sent to whichever transcription and AI providers the user picks. Apple Speech with "On-device only", local whisper-cli, and a local LLM server keep everything on the Mac.

## Troubleshooting

- **Permissions keep resetting after rebuild**: the build was signed ad-hoc (see Phase A step 4). Re-grant in Settings > Permissions, or sign with a stable identity via `POISE_SIGN_IDENTITY`.
- **Profile shows the starter template after editing `profile.json`**: the file failed to decode, so the app fell back to the template in memory (the file on disk is left alone). Check: JSON is valid, all required keys are present, every `themes` value matches the list exactly, every `id` is a UUID. Fix, then quit and relaunch. Restore from your backup if needed.
- **Your profile changes vanished**: Poise was running while you wrote the file, and closing the profile editor saved its older copy over yours. Quit Poise first, then write again.
- **whisper-cli errors**: check the path (default `/opt/homebrew/bin/whisper-cli`) points to an executable and the model `.bin` path is set and exists.
- **"No key: offline answers only"**: the selected provider has no key in Settings > AI Model.
- **No sound from the call**: grant Screen & System Audio Recording, then quit and reopen Poise. Check Settings > Audio "Listen to" isn't set to Mic Only.
- **Build fails**: confirm macOS 15+, `xcode-select -p` works, and `swift --version` runs. Report the full error to the user.
