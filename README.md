# My Notes — AI-Powered Flutter Notes App

A modern, high-contrast **Notes** application built with **Flutter**, **Riverpod 3**, **Hive CE**, **Flutter Quill**, and **Firebase AI Logic**. Designed for both **mobile and tablet** viewports with an adaptive master-detail layout, monochrome Zinc Light / Obsidian Dark themes, and an interactive animated mascot.

---

## Features

- **Choreographed Launch Splash & Interactive Mascot**
  - Custom `CustomPainter` scalloped mascot that rises on launch, reacts with a two-line handwritten typewriter intro, and transitions seamlessly into [`PeekingMascot`](lib/notes/view/widgets/peeking_mascot.dart) above the search bar (with natural blinking, idle glance, search tracking, and tap bounce).
- **Adaptive Mobile & Tablet Workspace**
  - Single-pane masonry grid / list view on mobile; master-detail split-view (`width >= 760`) on tablet and desktop viewports.
- **Rich-Text Note Editor**
  - Powered by `flutter_quill` with a custom high-contrast formatting toolbar (bold, italic, underline, lists, checklists, code blocks, undo/redo) and note appearance customization.
- **Fast Search, Filtering & Organization**
  - Instant search with matching card highlights, category filter pills (`All`, `Personal`, `Work`, `Ideas`, `Study`, plus custom categories), sorting (`Newest first`, `Oldest first`, `Title A–Z`), pinning with a featured pinned spotlight card, and grid/list toggle.https://cdn.movin.design/media/mv-04513.mp4
- **AI Note Assistant (Firebase AI Logic)**
  - **Generate Notes** from a topic or prompt in four formats: *Structured*, *Bullet Points*, *Meeting Notes*, and *Study Guide*.
  - **Summarize Notes** in *Brief* or *Detailed* mode, powered by `gemini-3.5-flash-lite` and Firebase App Check integration.
- **Export & Share**
  - Export formatted notes to PDF (`pdf` + `open_file`) or share plain text (`share_plus`).
- **Offline-First Local Storage**
  - Persisted locally on-device using **Hive CE** (`hive_ce`).

---

## Architecture

The codebase follows a **Feature-First + Deep Layered Architecture**:

```text
lib/
├── core/
│   ├── config/        # App constants & breakpoints
│   ├── error/         # Typed exceptions & AsyncGuard
│   ├── services/      # PDF export & native share services
│   ├── theme/         # Zinc Light & Obsidian Dark themes, Plus Jakarta Sans typography
│   ├── utils/         # Responsive helpers, date formatting, Quill Delta parser, toasts
│   └── widgets/       # Shared dialogs & empty states
├── notes/
│   ├── model/         # NoteModel (HiveType) & NotesFilterState
│   ├── repository/    # Hive CRUD persistence
│   ├── controller/    # Riverpod @riverpod controllers & derived filter providers
│   └── view/          # SplashScreen, NotesHomeScreen, NoteEditorScreen & widgets
└── ai_assistant/
    ├── model/         # AI draft, format & summary length enums
    ├── repository/    # Firebase AI Logic wrapper & error mapping
    ├── controller/    # Riverpod controllers for generation & summarization
    └── view/          # AI Generate & Summarize bottom sheets
```

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter (`material_ui`, `google_fonts`) |
| State Management | Riverpod 3 (`flutter_riverpod`, `riverpod_annotation`) |
| Local Database | Hive CE (`hive_ce`, `hive_ce_flutter`) |
| Rich Text | `flutter_quill` |
| AI & Security | `firebase_core`, `firebase_ai`, `firebase_app_check` |
| PDF & Sharing | `pdf`, `open_file`, `share_plus`, `flutter_markdown_plus` |

---

## Getting Started

### 1. Prerequisites
- Flutter SDK (`Dart ^3.7.2`)
- A Firebase project configured with **Firebase AI Logic** and **Firebase App Check**

### 2. Install Dependencies & Generate Code
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 3. Configure Environment Variables
Copy `.env.example` to `.env` (already gitignored) and set your Firebase App Check debug token:
```bash
cp .env.example .env
```
```env
APP_CHECK_DEBUG_TOKEN=your-firebase-app-check-debug-token
```

### 4. Run Locally
```bash
flutter run --dart-define-from-file=.env
```

### 5. Build Release APK
**Production / store builds** (do **not** pass `APP_CHECK_DEBUG_TOKEN`, so Play Integrity / App Attest are used):
```bash
flutter build apk --release
```

> **Warning:** Never pass `APP_CHECK_DEBUG_TOKEN` in a production store release. Doing so switches Firebase App Check to the debug provider in release mode. Only use `--dart-define-from-file=.env` for local/sideloaded test builds:
> ```bash
> flutter build apk --release --dart-define-from-file=.env
> ```
The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

---

## Testing & Quality

```bash
flutter analyze
flutter test
```
