# CapitalsQuiz

A SwiftUI quiz app. Multiplatform (iOS 18.2+, macOS 15.2+, visionOS) — keep it compiling for macOS: avoid iOS-only modifiers (`navigationBarHidden`, `.navigationBarTrailing`, `.page` tab style, `UIColor`) or guard them with `#if !os(macOS)`, Swift 5, Xcode file-system-synchronized groups. Bundle id `com.example.CapitalsQuiz`.

## Layout

The repo root is the project root (git remote `dlevi326/CapitalsQuiz`, branch `main`). Scheme: `CapitalsQuiz`.

- `CapitalsQuiz.xcodeproj` — the project
- `CapitalsQuiz/` — app source (`Models/`, `Views/`, `ContentView.swift`, `CapitalsQuizApp.swift`)
- `CapitalsQuizTests/` — unit tests (Swift Testing)
- `CapitalsQuizUITests/` — UI tests (XCTest / XCUIApplication)

## Build / run / test

Use the **XcodeBuildMCP** tools, not raw `xcodebuild`. Set session defaults once (project `CapitalsQuiz.xcodeproj`, scheme `CapitalsQuiz`, an iOS simulator) so params don't need repeating. Prefer building+running to a simulator and screenshotting to verify UI changes — that's the primary verification path here, over writing tests.

## Architecture

MVVM with `@Observable` (Observation framework) managers held in `@State` by `ContentView` and passed to views as plain `let` properties. All managers are `@MainActor`.

- **`StatsManager`** — single source of truth, created once in `ContentView.init` and injected into every `QuizManager`. Persists to `UserDefaults` under `quizTypeStats_v2`; older `countryStats`/`continentStats`/etc. keys exist only for one-time migration — don't write to them.
- **`QuizManager`** — one instance **per `QuizType`** (three total), each sharing the same `StatsManager`. Owns `currentSession` + `showingResults`. Note: stats are committed only when a quiz completes naturally — `quitQuiz()` deliberately does **not** record stats.
- **`QuizSession`** — value type (`struct`) holding questions/answers; reassigned back to `currentSession` after mutation so observation sees the change.

### Screen state machine
`ContentView` is a `TabView`; each quiz tab uses `QuizTabWrapper`, which switches between `HomeView` → `QuizView` → `ResultView` based on `currentSession`/`showingResults`. A fourth tab is `StatsView`. Transitions are animated off those two published flags.

### Quiz content model
- Every mode quizzes on `QuizItem` (`id`, `prompt`, `answer`, `category`), a plain struct. Source models (`Country`) convert to it; managers, sessions, stats and views only ever see `QuizItem`. `id` keys saved per-item stats, so never change an existing mode's ids (countries use the country name).
- `QuizType` enum drives all per-mode config (tab icon/label, titles, emoji, question format) **and** gates availability via `isImplemented`. Only `.countryCapitals` is implemented; `.usStateCapitals` and `.countryFlags` render `ComingSoonView`. Each case also supplies its `items`, `categories` (picker order), `allCategoriesLabel`, `itemsLabel` and `categoryEmoji`. To ship a new mode, supply those and flip `isImplemented`.
- Question selection in `QuizManager.selectItems` is adaptive: ~50% weakest, ~30% never-asked, ~20% random, from that quiz type's `StatsManager` history.

### Styling
Centralize colors/gradients in `Theme` (`Theme.Colors.*`, `Theme.Gradients.*`) rather than hardcoding `Color(...)` in views.

## Conventions

- SwiftUI only (no UIKit). Use `#Preview` (not `PreviewProvider`), `.foregroundStyle()` (not `.foregroundColor`), SF Symbols for icons.
- Unit tests: **Swift Testing** (`import Testing`, `@Test`, `#expect`). UI tests: XCTest with `XCUIApplication`, `continueAfterFailure = false`.
- Swift concurrency (`async/await`); keep UI-touching code on `@MainActor`.
- New modes feed `QuizItem`s through `QuizType`; don't reintroduce mode-specific types (`Country`, `Continent`) into managers or views.
