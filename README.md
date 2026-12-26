# SKILLVERSE (v2.0.0 — Live & Dynamic)

> **Learn anything. Build everything. Become skilled.**

An Android learning platform built with **Flutter** that runs on **live, real-time public APIs with zero API key required**.

## Live Integrations (Zero API Key Needed)

| Feature | Live Source |
| --- | --- |
| **Universal Skill Workspaces** | **Wikipedia Search + REST Summary + Full Extracts** — search any topic to build sectioned lessons, flashcards & quizzes |
| **Live Developer Guides & Reader** | **Dev.to Public API** — fresh articles by tag (`#python`, `#ai`, `#javascript`, `#sql`, `#devops`, `#webdev`) with full in-app reading |
| **Real Code Execution Sandbox** | **Wandbox** — runs real **Python 3.15**, **Node.js 20**, **Java 22**, and **C++ 13** code directly from the app & CodeArena test harnesses |
| **Live Internet Quizzes** | **Open Trivia DB** — fresh randomized MCQs across Computer Science, Science & Nature, Mathematics, History & General Knowledge |
| **Free AI Personal Tutor** | **Pollinations AI** + automatic instant fallback to parallel **Wikipedia + Stack Overflow + DuckDuckGo + Dictionary** research with clickable source links |
| **Visual Code Explainer** | Interactive step-by-step execution playback + pure-Dart custom Python subset tracer |

*(Optional: power users can still add a personal Gemini or OpenAI key inside **Profile → Settings**; keys remain strictly on-device.)*

## Clean Real Progress
- Starts cleanly at **0 XP**, **0 completed lessons**, **0 solved problems**, and an optional first-launch personalization card — zero pre-filled fake stats or fake leaderboards.

## Download & Build APK
- **Prebuilt Release APKs:** See `releases/` (`SKILLVERSE-v2.0.0.apk`) or **GitHub Releases** (`v2.0.0`)
- **CI Build:** [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) runs `flutter analyze`, `flutter test`, builds release `android-arm64` APK, uploads artifact, and publishes to GitHub Releases on `v*` tags.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
```
