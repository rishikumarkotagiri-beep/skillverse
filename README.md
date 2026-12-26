# SKILLVERSE (v3.0.0)

> **Class 6–12 Syllabus · Visual Diagrams · Real LeetCode Clone · Multi-Account Auth · Free Live AI Tutor**

## What's New in v3.0.0

1. **Multi-Account Sign In / Sign Up & Saved User Data**
   - Full **Create Account**, **Sign In**, **Continue as Guest**, and **Sign Out / Switch Account** flow (`AuthService` + `AuthScreen`).
   - Salted **SHA-256** password hashing and isolated per-account storage saving your XP, streak, completed syllabus topics, LeetCode solved stats, submission history, bookmarks, and chat history permanently on-device.

2. **Complete Class-Wise (Class 6–12) & Subject-Wise Syllabus**
   - Browse **By Class** (**Class 6 → Class 12**, NCERT / CBSE aligned) or **By Subject** (**DSA**, **Python Mastery**, **SQL & Databases**, **AI, ML & GenAI**).
   - Every topic opens in a textbook-quality **Topic Reader** with full **Theory**, **Key Formulas / Syntax**, **Solved Example**, **Important Points**, **Exam / Interview Tips**, **Chapter Quiz**, and **Ask AI Tutor** handoff.

3. **Visual Concept Diagrams & Real Photos**
   - **16 custom-painted crisp vector diagrams** right inside lessons (*Newton’s 3rd Law*, *Ohm’s Law Circuit*, *Bohr Atomic Model*, *pH Scale*, *Photosynthesis*, *Cell Structure*, *Pythagoras*, *Trigonometry*, *Quadratic Parabola*, *Waves*, *Arrays*, *Linked Lists*, *Stack vs Queue*, *Binary Search Tree*, *Hash Table*, *Big-O Curves*, *SQL Pipeline*).
   - Optional **Real Photo** toggle loads live topic imagery directly from Wikipedia when online.

4. **Real LeetCode Clone (`LeetCode` Tab)**
   - Progress ring + **Easy / Medium / Hard** bars + Search by `#number`/title + Difficulty/Topic/Unsolved filters + **Random Pick**.
   - **17 classic LeetCode problems** (`#1 Two Sum`, `#9`, `#20`, `#53`, `#56`, `#70`, `#121`, `#125`, `#136`, `#146 LRU Cache`, `#206`, `#217`, `#226`, `#238`, `#242`, `#322`, `#704`).
   - **4-Tab Problem Workspace**: **Description** · **Code** (real **Wandbox** cloud execution — Python 3.15 / JS / Java / C++) · **Submissions** (saved per account!) · **Editorial** (vector diagram + hints + reference solution).
   - Includes a free-form **Playground** (4 real cloud languages) and the step-by-step **Visual Code Explainer**.

5. **Free Live AI Personal Tutor (Zero API Key Needed)**
   - Uses live **Pollinations AI** + automatic instant fallback to parallel **Wikipedia + Stack Overflow + DuckDuckGo + Dictionary** research with clickable source links.

## Build & Download APK
- **Direct APK:** `releases/SKILLVERSE-v3.0.0.apk` (or GitHub Release `v3.0.0`)
- **CI:** [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) runs `flutter analyze`, `flutter test`, builds release `android-arm64` APK, uploads artifact, and publishes releases on `v*` tags.
