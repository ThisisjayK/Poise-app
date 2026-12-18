# Poise: notes for AI coding agents

When the user asks to set up, install or personalize Poise, follow [SETUP_WITH_AI.md](SETUP_WITH_AI.md). For any other request, work normally; that guide does not apply.

Repo basics:
- Native macOS 15+ menu-bar app, Swift Package (`Package.swift`). Targets: `PoiseCore` (models, prompts, services), `Poise` app (`Sources/PoiseApp`), `PoiseEvals`.
- Build and install to /Applications: `./scripts/build_app.sh`
- Run tests: `./scripts/run_tests.sh`
- User data lives outside the repo in `~/Library/Application Support/Poise/`. Never read or print `config.json` there; it holds API keys.
