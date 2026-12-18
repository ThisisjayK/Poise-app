# Poise (Personal Early-Career PM Interview Teleprompter)

A lightweight native macOS menu-bar teleprompter built for early-career Product Manager interviews. It sits quietly under your webcam, listens to call audio locally without joining meetings as a bot, doesn't save meeting transcripts by default (turn saving on in **Settings -> HUD**), and gives you fast scannable memory cues grounded in your own resume, STAR+L stories, projects, and PM frameworks.

## What It Covers
All 9 core PM competencies plus general intro rounds:
1. Behavioral (STAR+L, ownership without authority, Eng/Design alignment, mistakes)
2. Product Sense (Clarify -> Segment -> Pain -> Solutions -> MVP -> Metric/Tradeoff)
3. Analytics (Metric drop RCA, A/B experimentation, estimation)
4. Product Analytics (Event taxonomy, funnels, activation, cohort retention, stickiness)
5. Product KPIs (North Star Metric, L1 drivers, guardrail / counter-metrics)
6. User Research (Qual + quant method mix, unbiased discovery questions, synthesis)
7. User Persona (JTBD behavioral segmentation, triggers, workarounds, selection rationale)
8. Market Research (Why now, bottom-up TAM/SAM/SOM, substitutes, moat, GTM wedge)
9. Product Vision (3-5 year reality, pillars, flywheel, Year 1 wedge sequencing)
10. Intro & Why PM / Why Company

## Set Up With an AI Agent
Open this folder in Claude Code, Codex, Google Antigravity, Cursor or another coding agent and say "set up Poise". The agent follows [SETUP_WITH_AI.md](SETUP_WITH_AI.md): it builds and installs the app, interviews you to fill in your profile, and walks you through API keys and permissions. Requires macOS 15 or later.

## Build & Run
```bash
./scripts/build_app.sh
open /Applications/Poise.app
```

## Setup Checklist Before an Interview
1. Click the Poise waveform icon in the macOS menu bar -> **Edit My Resume, Stories & Company Info...** and replace the starter template placeholders with your real metrics, stories, projects, and target company notes.
2. Open **Settings, API Keys & Permissions...**:
   - Choose an LLM provider (Google Gemini, OpenAI, Anthropic Claude, or a local OpenAI-compatible server like `llama-server`).
   - Choose your transcription engine (Apple Speech built-in live recognition, local `whisper-cli`, OpenAI Whisper, or Groq Whisper).
   - Grant **Screen & System Audio Recording**, **Microphone**, and **Speech Recognition** permissions if capturing live call audio.
3. Use the **Test** tab to run a mock PM prompt and confirm your HUD position right under your webcam.

## Global Hotkeys
All shortcuts use `Control + Option` so they don't clash with other apps (VoiceOver uses the same keys when it's on).
- `Control + Option + Space`: Start / Pause listening
- `Control + Option + Return`: Generate cue now from latest transcript
- `Control + Option + D`: Generate follow-up / probe cue
- `Control + Option + H`: Show / Hide HUD instantly
- `Control + Option + M`: Cycle PM round mode
- `Control + Option + C`: Toggle Compact / Expanded HUD
- `Control + Option + Left / Right`: Slide HUD horizontally
- `Control + Option + Up / Down`: Scroll the answer up / down 2 lines
- `Control + Option + K`: Clear current transcript & cue session
