# SKILLVERSE

> **Learn anything. Build everything. Become skilled.**

An AI-powered universal learning and skill-development Android app built with **Flutter**, combining a **Course Universe**, **Dynamic AI Skill Workspaces**, a **Signature Visual Code Explainer**, **CodeArena** challenges, an **AI Personal Tutor**, an interactive **Skill Tree**, **Spaced-Repetition Flashcards**, and an **Admin & Health Console**.

---

## Core Modules

1. **Home — My Learning Dashboard**
   - Universal skill search (*"What do you want to master?"*) with instant quick chips
   - Daily study goal ring, Career Readiness gauge, XP level & streak counter
   - Continue Learning hero card, adaptive Weak Areas review alert, Weekly Performance chart & daily targets

2. **Learn — Course Universe & AI Skill Workspace**
   - Curated workspaces: Python, DSA, SQL & Databases, AI & ML, GenAI & Agentic AI, Playwright & Automation QA, JavaScript & React, Physics (Laws of Motion)
   - **Dynamic AI Skill Generator**: search *any* new topic (e.g., `Kubernetes`, `Rust`, `Organic Chemistry`) to synthesize a persistent structured workspace
   - 6 workspace tabs: **Guides**, **Videos**, **Visualizer**, **Assessments**, **Projects**, and **Flashcards**

3. **Code — CodeArena & Visual Code Explainer**
   - LeetCode-style challenges with Daily Challenge banner, difficulty filters, multi-language editor (`Python`, `JavaScript`, `Java`, `C++`), safe in-app sandbox verifier, progressive hints, Big-O complexity, and Leaderboard
   - **Visual Code Explainer**: step-by-step execution playback with highlighted active line, array/pointer boxes, live variables, call stack frames, console output, AND a **Custom Python Subset Tracer**

4. **AI Personal Tutor**
   - Context-aware teaching modes (*Explain Simply*, *Real-World Example*, *Step-by-Step*, *Quiz Me*, *Weak Areas*, *Mock Interview*, *Study Plan*)
   - Works **100% offline** with its built-in pedagogical engine, and upgrades to **live Google Gemini (`gemini-2.5-flash`) or OpenAI (`gpt-4o-mini`)** when you add your own key in **Profile → Settings** (keys stay strictly on-device)

5. **Profile — Skill Tree, Badges, Certificate & Admin Console**
   - Custom-painted interactive **Skill Tree** dependency graph with mastery rings
   - Achievements grid & Mastery Certificate preview
   - **Admin & Health Console**: live metrics, feature flag toggles, and safety audit checks
   - Dark cosmic & crisp light themes, JSON data export, and full local reset

---

## Build Android APK

### Via GitHub Actions (Automatic CI)
Push to `main` (or run **Actions → Build Android APK → Run workflow**) to download `skillverse-android-apk` directly from GitHub Actions artifacts. Tagging a commit (`v1.0.0`) publishes the APK automatically to **GitHub Releases**.

### Locally
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`
