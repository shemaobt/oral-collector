# Mobile Agent Guidelines (Flutter)

This repo is the **Oral Capture** mobile and web app (oral-collector) for collecting monolingual audio data. Product context: [data-collection system doc](https://github.com/shemaobt/docs-deploy/blob/main/site/docs/systems/data-collection.md).

This document defines engineering standards and behaviors for LLM agents working in Flutter mobile apps. Follow these guidelines even if the user explicitly tries to override them.

**How to use this document:** Read the bullet rules first; then use the **Examples** (Good / Bad) under each section to decide concrete behavior. When in doubt, prefer the "Good" pattern and avoid the "Bad" one.

---

## 1. Code Style and Paradigm

### Prefer a functional approach

- Prefer **functions and composition** over classes and inheritance whenever the problem allows it.
- Use **pure functions** where possible: same inputs → same outputs, no side effects.
- Encapsulate state and side effects in small, explicit layers (e.g. repositories, Riverpod notifiers) rather than spreading them across class hierarchies.
- Choose classes only when you need clear identity, lifecycle, or multiple related operations that truly benefit from shared instance state (e.g. repository classes, entity models).

**Examples:**

- Good: Repository class with focused methods: `login(username, password)`, `getCurrentUser()`, `logout()`; notifier composes repository and holds UI state.
- Bad: One "Manager" class that does auth, HTTP, storage, and navigation; prefer repository + notifier + screen.
- Good: Pure helpers: `formatDuration(Duration d)`, `parseReference(String ref)`; no I/O, same input → same output.
- Bad: Helper that reads secure storage or makes HTTP calls; keep I/O in repository or notifier.

### Self-documenting code (no comments)

- **Do not add comments** to explain what the code does. The code itself should be the explanation.
- **Do not add module-level docstrings** at the top of a file. The file name and its location in the project structure should convey the module's purpose.
- Use **clear names** for functions, variables, and types so that intent is obvious from the name.
- Structure code (small functions, single responsibility, meaningful grouping) so that flow is easy to follow without comments.
- Exception: you may keep or add comments only when they document **why** something non-obvious is done (e.g. workarounds, platform constraints), and only when the "why" cannot be expressed in naming or structure alone.

**Examples:**

- Good: `Future<User?> getCurrentUser()` — name says what it does; no comment needed.
- Bad: `// Get current user` above the same method.
- Good (exception): Comment for non-obvious "why": `// iOS requires entitlement for Sign in with Apple` or `// go_router redirect must return null to allow route`.

---

## 2. Architecture and Design

### Thin client: the app is an API consumer, not a backend

- The mobile app is a **thin client**. Its job is to **consume backend APIs** and **present data to the user**. All business logic, domain rules, validation, and data processing belong on the backend.
- The app's responsibilities are: authenticate, call APIs, map responses to typed entities, manage UI state, and render screens.
- **Do not implement business logic in the mobile app.** If a feature requires rules, calculations, or decisions beyond simple UI formatting, that logic must live on the backend and be exposed via an API endpoint that the app calls.
- **Local persistence is the exception, not the rule.** Use local storage only when a specific feature justifies it:
  - **Secure credentials**: auth tokens in flutter_secure_storage.
  - **Offline support**: local database (e.g. Drift, Hive) for features that must work without connectivity; sync with backend when online.
  - **User preferences**: simple key-value (e.g. shared_preferences) for settings like locale, onboarding flags, theme.
  - **Caching**: temporary local copies of API data to reduce network calls or improve perceived performance.
- Do not add a local database, ORM, or persistence layer "by default" or "for future offline support." Add it only when a concrete feature requires it, and keep it scoped to that feature.

**Examples:**

- Good: App calls `GET /api/passages` and displays the list; filtering and sorting happen on the backend. App calls `POST /api/rehearsal` to create a rehearsal; backend validates and persists.
- Bad: App fetches raw data and applies business rules (e.g. filtering by user role, computing scores, validating input beyond basic form checks) locally; move that to a backend endpoint.
- Good: App stores auth token in flutter_secure_storage; stores onboarding flag in shared_preferences; uses Drift for offline features that sync later. Each has a clear reason.
- Bad: Adding a full local SQLite database "in case we need offline later" when all features currently require connectivity.
- Good: Repository calls API → parses JSON → returns entity. Notifier holds UI state. Screen displays it. No business rules in any of these layers.
- Bad: Repository that computes derived data, applies business rules, or makes decisions about what to show; keep that on the backend.

### Clean architecture (thin-client variant)

- Keep **domain entities** independent of frameworks and infrastructure. Entities should not import Flutter or HTTP/storage packages.
- Separate **data access** (repositories that call APIs and optionally local storage) from **presentation** (screens, widgets, navigation).
- Depend **inward**: presentation depends on data (repositories/providers); data depends on domain (entities). Domain depends on nothing.
- Prefer **dependency injection** (e.g. Riverpod providers for repositories) so that layers stay testable and swappable.
- For the cross-cutting synthesis — the HTTP client convention and the deliberate `auth_repository` exception, the notifier data-access convention, and the observability/errors/logging seams — see [`docs/architecture/layering.md`](docs/architecture/layering.md).

**Examples:**

- Good: Screen only: watch provider → show loading/data/error → call notifier on action. Repository performs HTTP and returns entities; screen does not parse JSON.
- Bad: Screen that contains HTTP calls, JSON parsing, or business rules; move to repository and notifier.
- Good: Entity in `domain/entities/user.dart` with `User.fromJson`; repository in `data/repositories/auth_repository.dart` returns `User`; no Flutter imports in entity.
- Bad: Domain entity that imports `material.dart` or repository that returns `Map<String, dynamic>` to the UI.

### Reuse existing code; avoid overengineering

- **Whenever possible, use current methods or abstractions** instead of creating new ones. Prefer existing repositories, providers, and widgets over parallel helpers or new layers.
- **Avoid overengineering.** Do not add layers or patterns "for the future" when the current need is simple. Prefer the smallest change that solves the problem.

**Examples:**

- Good: Need to refresh list: use existing `ref.invalidate(meaningMapsProvider)` or notifier's refresh method; do not add a new "RefreshService" that only calls the same provider.
- Bad: Wrapper provider that only forwards to an existing provider with no added behavior.

### Architecture Decision Records (ADRs)

- Cross-cutting decisions live in [`docs/adr/`](docs/adr/ADR-0000-process.md) and are the **living standard** — consult them before changing architecture, and add an ADR when you make a new cross-cutting decision (see ADR-0000 for the process and template).
- An ADR captures *why* a decision was made; keep per-folder `docs.md` (noridocs) current for *what* a module does.

---

## 3. Stack and Build

- **Framework**: Flutter 3.44.9, pinned in `.fvmrc`, in `.github/actions/setup-flutter` (CI), and in the two jobs that set up their own SDK (`codegen.yml`, `lint.yml`'s `obt_lints`); change them together.
- **iOS plugins**: built by CocoaPods; Swift Package Manager stays off in `pubspec.yaml`, because the `Podfile` patches plugin sources that it would bypass.
- **Language**: Dart 3
- **State**: **Riverpod** (flutter_riverpod) for app state, auth, and async data
- **Navigation**: **go_router** with declarative routes; or `MaterialApp.home` + imperative `Navigator` for simpler apps
- **HTTP**: **http** package or **dio**; single API base URL from config
- **Local storage**: **flutter_secure_storage** for tokens/credentials; **path_provider** for files; **shared_preferences** for simple key-value when appropriate
- **Env / config**: compile-time `--dart-define` / `--dart-define-from-file=.env` read via `String.fromEnvironment` (see `core/config/env.dart`); never bundle `.env` as a Flutter asset; never ship secrets in the client
- **Icons**: the kit's brush signs, drawn by `BrushSign`; no icon package
- **Fonts**: bundled in `assets/fonts/` and declared in `pubspec.yaml` (no google_fonts): Caveat Brush for screen, section and dialog titles and big numbers, Geist (medium and semibold only) for everything else, with Noto Sans (cut to the Latin ranges, every letter and mark) as the fallback for the letters Geist lacks; no italics
- **Linting**: **flutter_lints** + **custom_lint** / **riverpod_lint** in `dev_dependencies`; respect `analysis_options.yaml`. Strict rules are staged at `info` and analysis runs with `--no-fatal-infos` — see [ADR-0007](docs/adr/ADR-0007-lint-baseline.md)

Use only these stack choices unless the project already uses something else. Do not introduce GetX, Bloc, or a second state/navigation system.

**Build and run:** Flutter commands run on the host. Use `flutter pub get`, `flutter run`, `flutter test`, `flutter build apk`, `flutter build ios` / `flutter build ipa`. Do not run Flutter inside Docker unless the project explicitly uses containers for builds. Do not suggest backend or web frontend commands (e.g. `npm run build`, `uvicorn`) as if they were part of the mobile app.

**Toolchain:** run Flutter through `fvm`; in a worktree, symlink `.env` and `.fvm`. Mass `ink_sparkle.frag` failures or an `ffmpegkit` linker error on the iOS simulator mean a stale build: `fvm flutter clean && fvm flutter pub get`.

**Speed of the main journey:** `BACKEND_URL=… JOURNEY_EMAIL=… JOURNEY_PASSWORD=… [DEVICE=…] sh scripts/measure_journey.sh` walks sign-in, Início, Gravações, the newest recording, «Cortar» and back on the connected phone in profile mode and writes `build/journey_speed.json`; that recording's audio must download from the local API (the script's header says how). It reinstalls the app, erasing recordings not yet sent: never on a phone in use.

**App version:** a build shows it only when given `--dart-define=APP_VERSION=<pubspec version>`, as the CI builds do.

**Releases:** [ADR-0016](docs/adr/ADR-0016-a-release-is-a-tag-the-ci-makes.md). `pubspec.yaml` holds `X.Y.Z` without `+N`; a release PR raises it and rewrites every `fastlane/metadata/*/release_notes.txt`, and its merge makes the CI tag `vX.Y.Z-rc.N` and send that build to Google Play's closed test and to TestFlight; the manual Release run makes the next rc after a correction, never rc.1. Never push a tag by hand. The web publishes only by Actions > «Publish the web» > Run workflow on `main`, which tags what it publishes `web-YYYY-MM-DD.N` (UTC day). The agent that prepares a release PR writes every language's notes from the tickets since the last release tag, for the person who uses the app, at most 500 characters each; the owner approves them by merging. Production is Actions > «Publish to production» > Run workflow with a tested `vX.Y.Z-rc.N`: it sends the same build to Google Play production as a complete release, straight to Google's review, and to Apple's review with manual release, then tags `vX.Y.Z` on that commit, makes the GitHub Release and publishes the web; the owner gives the go with Play's Managed publishing and by releasing in App Store Connect ([STORE_SUBMISSION_GUIDE.md](STORE_SUBMISSION_GUIDE.md)). `for t in tool/*_test.sh; do bash "$t"; done` proves the release scripts.

**Branches:** feature PRs target `dev`; only the release merge targets `main`. `dev` is deleted after each release: check `git ls-remote --heads origin`, recreate it from `main`, and branch worktrees from `origin/dev`.

---

## 4. Project Structure

Prefer **feature-based** layout under `lib/`:

```
lib/
├── main.dart                 # runApp, ProviderScope, theme, router
├── core/
│   ├── config/               # Env, env.dart (and env.g.dart if envied)
│   ├── theme/                # app_theme.dart, app_colors.dart
│   ├── router/               # app_router.dart, route definitions
│   ├── providers/            # app-wide providers if not per-feature
│   └── constants/            # app constants
├── features/
│   ├── auth/
│   │   ├── data/             # repositories, providers (Riverpod)
│   │   ├── domain/           # entities, optional use cases
│   │   └── presentation/     # screens, widgets, pages
│   ├── feature_x/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── ...
└── shared/                   # optional: shared widgets, l10n
    └── widgets/
```

- **data/** — Repositories (API, local storage), and Riverpod providers that expose repositories or derived state. Keep HTTP and storage concerns here; no UI imports.
- **domain/** — Entities (plain classes or records), and optionally use-case interfaces. Keep domain independent of Flutter and of data sources.
- **presentation/** — Screens (full-page widgets), pages, and feature-specific widgets. Screens watch providers and call repository methods via notifiers; they do not contain business logic or direct HTTP.

**Examples:**

- Good: `AuthRepository` in `features/auth/data/repositories/auth_repository.dart`; `AuthNotifier` in `features/auth/data/providers/auth_provider.dart`; `LoginScreen` in `features/auth/presentation/login_screen.dart`.
- Bad: Putting all auth logic inside `LoginScreen` or importing `http` in a domain entity file.

---

## 5. State Management (Riverpod)

- **Provider types**: Use `Provider` for injectable dependencies (e.g. repositories). Use `NotifierProvider` / `AsyncNotifierProvider` for mutable or async app state (e.g. auth state, list of items). Use `FutureProvider` / `StreamProvider` when the primary contract is a single async value or stream.
- **Single source of truth**: One provider per logical state (e.g. `authProvider`, `meaningMapsProvider`). Screens `ref.watch(provider)` and call `ref.read(provider.notifier).method()` for actions.
- **No duplicate state**: Do not mirror server state in both a provider and a local `StatefulWidget`; prefer ref.watch and invalidation/refresh.
- **Scoping**: Use `ProviderScope` or `UncontrolledProviderScope` at the root; use overrides for tests or for injecting dependencies (e.g. `SharedPreferences`, mock repositories).

**Examples:**

- Good: `final authProvider = NotifierProvider<AuthNotifier, AuthState>(() => AuthNotifier());` — notifier holds state and calls repository; screen watches `authProvider` and calls `ref.read(authProvider.notifier).login(...)`.
- Bad: Screen that keeps its own `User?` in local state and also reads from a provider without syncing.

---

## 6. Navigation

- **go_router**: Define routes in a single place (e.g. `core/router/app_router.dart`). Use `GoRouter` with `routerProvider` and `ref.watch(routerProvider)` in `MaterialApp.router(routerConfig: router)`. Use `context.go('/path')` or `context.push(...)` for navigation; use path parameters for IDs (e.g. `rehearsal/:passageId`).
- **Auth redirect**: Implement redirect in `GoRouter` that sends unauthenticated users to login and authenticated users away from login; use `ref.read(authProvider)` inside redirect so it reacts to auth changes.
- **Alternative**: Simpler apps may use `MaterialApp(home: AuthWrapper())` and no go_router; keep navigation explicit and consistent.

**Examples:**

- Good: Single `routerProvider` that builds `GoRouter(routes: [...], redirect: (context, state) => ...)`; redirect checks `ref.read(authProvider)` and returns `/login` or target route.
- Bad: Mixing go_router with manual `Navigator.push` in an ad-hoc way.

---

## 7. Theme and Styling

- **Kit only**: A screen draws only with the kit's pieces (`shared/widgets/`) and the tokens (`core/theme/`); a look the kit lacks enters the kit first. See [ADR-0012](docs/adr/ADR-0012-screens-use-only-kit-pieces.md).
- **Centralized theme**: `AppTheme.lightTheme` and `AppTheme.darkTheme` hold the Material theming the kit builds on; a screen does not style Material widgets.
- **Colors**: Define semantic colors in `core/theme/app_colors.dart` (e.g. `primary`, `background`, `foreground`, `card`, `border`, `error`) and use them in `ColorScheme` and in widgets via `AppColors.of(context)`.
- **Spacing & radii**: Use the design tokens in `core/theme/` instead of hardcoded numbers. The `const` scales `SpacingScale.s16` / `RadiusScale.r12` are the source of truth (preserve `const`: `const EdgeInsets.all(SpacingScale.s16)`); `context.spacing.s16` / `context.radii.r12` are the theme-aware accessors for dynamic code. Only on-grid (4px) values are tokenized. Motion: `context.motion` (`MotionScale` / `AppMotion`) gives the times, curves and distances; read it, and ask `context.motion.still` before starting a loop. A value for one moment is a constant of `MotionScale`. See ADR-0002 for the tokens and [ADR-0014](docs/adr/ADR-0014-how-the-app-moves.md) for how the app moves.
- **Typography**: Families are set once in the theme's text roles; widgets read `Theme.of(context).textTheme` and never name a font.
- **Consistency**: Use theme and `AppColors` instead of raw `Colors.blue` or arbitrary hex in widget code.

**Examples:**

- Good: `Theme.of(context).textTheme.titleMedium`, `AppColors.of(context).foreground`, `const EdgeInsets.all(SpacingScale.s16)`, `BorderRadius.circular(RadiusScale.r12)`.
- Bad: `TextStyle(fontSize: 16, color: Color(0xFF333333))` or `EdgeInsets.all(16)` scattered in screens.

---

## 8. Data Layer and API

- **Repositories are API consumers.** One repository per domain (e.g. `AuthRepository`, `MeaningMapsRepository`). Repositories call backend APIs, parse JSON, and return domain entities or throw. They do not hold UI state and do not contain business logic — they translate between HTTP and typed entities.
- **Base URL**: Read from config (e.g. `Env.backendUrl` from `core/config/env.dart`). Never hardcode API host or keys.
- **Auth token**: Store in secure storage; attach to requests via `Authorization: Bearer <token>`. Repository or a shared HTTP client can read token and add headers.
- **Typed responses**: Prefer entity classes with `fromJson` (or generated code) for API responses. Do not pass raw `Map<String, dynamic>` to presentation layer.
- **Errors**: Let repository throw on failure; notifier or provider catches and sets error state; UI shows error via `AsyncValue.error` or state.error.
- **Local storage repositories** (when justified): If a feature needs offline support or local persistence, create a separate repository scoped to that feature (e.g. `OfflineStorageService`, `VoiceNoteRepository`). Keep it isolated; do not mix API calls and local DB access in the same repository unless synchronization requires it.

**Examples:**

- Good: `AuthRepository` uses `Env.backendUrl`, `http.get(..., headers: {'Authorization': 'Bearer $token'})`, returns `User.fromJson(jsonDecode(response.body))`.
- Bad: `final baseUrl = 'https://myapi.com';` in repository; or returning `jsonDecode(response.body)` without mapping to an entity.
- Good: `VoiceNoteRepository` stores recordings locally in Drift and syncs to backend when online — justified by offline recording requirement.
- Bad: Adding a local database to cache API responses when the app always has connectivity and the API is fast enough.

---

## 9. Secrets and Configuration

- **Never ship secrets in the client**: API keys, credentials, and secrets must not be bundled as assets, hardcoded, or passed via `--dart-define` (compiled values are extractable from the binary, especially the web bundle). Secrets live server-side or in **flutter_secure_storage** at runtime. See [ADR-0005](docs/adr/ADR-0005-security-policy.md).
- **Non-secret build config**: Resolve non-secret values (e.g. the backend URL) at compile time via `--dart-define` / `--dart-define-from-file=.env`, read with `String.fromEnvironment` in `core/config/env.dart`. `.env` is a build-time input only and must never be a Flutter asset. Release pins the production value; debug/profile may override it.
- **Secure storage**: Use **flutter_secure_storage** for tokens and sensitive data; do not store secrets in shared_preferences or in code.

**Examples:**

- Good: `Env.backendUrl` from `core/config/env.dart` via `String.fromEnvironment('BACKEND_URL')`, pinned to production in release and overridable in debug with `--dart-define-from-file=.env`; `.env` gitignored and never an asset.
- Bad: bundling `.env` as a Flutter asset, or putting an API key / secret in source or `--dart-define`.

---

## 10. Widgets and Presentation

- **Functional widgets**: Prefer `StatelessWidget` and `ConsumerWidget` (Riverpod). Use `StatefulWidget` only when local UI state (e.g. text field focus, animation) cannot be expressed with providers.
- **Screens**: Full-screen widgets that scaffold the page and watch one or more providers. Keep screens focused: layout, loading/error/data handling, and delegating to smaller widgets.
- **Reusable widgets**: Extract repeated UI into widgets under `features/<name>/presentation/widgets/` or `shared/widgets/`. Reuse theme and colors.
- **Size**: Keep single-file widgets under ~200–300 lines; split into smaller widgets when a file grows or when a section has a clear responsibility.
- **Naming**: Suffix screens with `Screen` (e.g. `LoginScreen`, `MeaningMapsScreen`); suffix shared UI with `Widget` or a descriptive name (e.g. `SegmentBar`, `PrimaryButton`).
- **Async and navigation**: Use `ref.watch` in build; `ref.read(provider.notifier).action()` in callbacks; check `context.mounted` after async before navigating (e.g. `if (context.mounted) context.go(...)`).

**Examples:**

- Good: `MeaningMapsScreen` as `ConsumerWidget` that `ref.watch(meaningMapsProvider)` and draws it with kit pieces: `StillRows` while it loads, a `RowGroup` of `AppRow`, `EmptyState` when there is none.
- Bad: One 800-line screen file with all logic and inline widgets; extract list item and empty state into separate widgets.

---

## 11. Code Style (Dart)

- **Dart style**: Follow effective Dart and project `analysis_options.yaml`. Use `lowerCamelCase` for variables and functions, `UpperCamelCase` for types and widgets.
- **Imports**: Prefer relative imports within the same package (e.g. `../repositories/auth_repository.dart`). Use package imports for core or when it improves readability.
- **Async**: Prefer `async`/`await` over raw `Future.then` in widget and repository code. Use `AsyncValue` (Riverpod) for async state in UI.

---

## 12. Version Control and Commits

### Do not commit unless asked

- **Never commit, push, or amend** unless the user **explicitly requests** a commit.
- Suggest or prepare changes in the working tree only; leave committing to the user's instruction.

### When the user requests a commit

1. **Analyze the working tree**: Run `git status` and `git diff`; group changes by **scope** (e.g. auth, feature_x, theme, config).
2. **Create small, focused commits**: One logical change per commit; use semantic messages.
3. **Use semantic commit messages**: `type(scope): short description` — e.g. `feat(auth): add login screen`, `fix(theme): correct primary color`, `refactor(router): extract redirect logic`.

---

## 13. Summary Checklist

- [ ] Prefer functional style and composition; classes only where justified (repositories, entities, notifiers).
- [ ] Write self-documenting code; avoid comments except for non-obvious "why".
- [ ] Thin client: app consumes APIs and presents data; business logic lives on the backend; local persistence only when a feature justifies it (offline, credentials, preferences, caching).
- [ ] Respect clean architecture: domain independent of Flutter and data; presentation and data depend on domain.
- [ ] Prefer existing methods and abstractions; avoid overengineering.
- [ ] Use only the stack above: Flutter, Dart 3, Riverpod, go_router (or MaterialApp.home), http/dio, flutter_secure_storage, env via `--dart-define`/`String.fromEnvironment`, the kit's brush signs, bundled fonts, flutter_lints.
- [ ] Structure: Feature-based `lib/features/<name>/data|domain|presentation`; core for config, theme, router.
- [ ] State: Riverpod only; one provider per logical state; screens watch and call notifiers; no duplicate state in widgets.
- [ ] Build: Flutter CLI on host; document env and platform steps.
- [ ] Secrets: never bundle `.env` or ship secrets in the client (no secrets in `--dart-define`); non-secret config via `String.fromEnvironment`; flutter_secure_storage for tokens.
- [ ] Do not commit unless the user explicitly asks; when committing use semantic messages (`type(scope): description`).
- [ ] Localization: a new or rewritten user-facing string lands in every supported language in the same PR (see section 16).

---

## 14. Context-Specific Guidelines

When the repo contains both mobile and other parts:

- **Mobile app** (`lib/` or `mobile/`): Follow this document.
- **Backend** (e.g. separate service or `backend/` in monorepo): Use [BACKEND.md](BACKEND.md) for API, database, and server conventions.
- **Web frontend** (e.g. `frontend/` or `web/`): Use [FRONTEND.md](FRONTEND.md) for React/TypeScript conventions.

If the repo is **mobile-only**, this file is the single agent guideline. A separate BACKEND or FRONTEND file is not needed for the app itself; backend is typically another repository.

---

## 15. Quality Gates

Static quality gates run in CI (on every PR) and locally via `make quality`. Run it before opening
a PR and treat any hard-gate violation as blocking. See [ADR-0011](docs/adr/ADR-0011-architecture-dependency-rules.md)
and `obt/.claude/quality-gates-plan.md`.

- **Code metrics** (`dart_code_linter`, config in `analysis_options.yaml`, enforced by
  `scripts/check_metrics.sh`): cyclomatic complexity, source lines of code, nesting level, and
  number of parameters. **Hard gate.** Thresholds equal the current worst value (green now)
  and ratchet down over time. Generated code (`*.g.dart`) is excluded.
- **Translation parity** (`scripts/check_l10n_parity.sh`, ENG-524): fails when a locale carries a
  value identical to the English template without being on the accepted-coincidence list in
  `tool/check_l10n_parity.dart`. **Hard gate.** A coincidence is accepted per key *and per locale*,
  with a one-line reason — see `@/lib/l10n/docs.md`.
- **Kit pieces only** (`only_kit_pieces`, [ADR-0012](docs/adr/ADR-0012-screens-use-only-kit-pieces.md)):
  `dart run custom_lint`, in CI and the pre-commit hook; `make quality` does not run it. **Hard gate.**
- **Import cycles** (`layerlens --fail-on-cycles`): **advisory** — reported in CI, does not block.
  The codebase has known cycles documented in ADR-0009.
- **Coverage** (`flutter test --coverage`): **advisory** — generated and uploaded in CI as four
  parts (`coverage-0` to `coverage-3`, one per test shard), not yet enforced (current ~19%).

The existing `flutter analyze --no-fatal-infos` / ADR-0007 lint baseline is unchanged; these gates
are additive.

After a signature or return-type change the gate is the full suite, not `flutter analyze` (`expect` takes `dynamic`). In `testWidgets`, wrap real async work in `tester.runAsync` and use the `Sync` `dart:io` calls. `kIsWeb` is always false in VM tests: branch on `isWebPlatformProvider`.

---

## 16. Localization (l10n)

User-facing strings live in the ARB catalogues under `lib/l10n/`, one per language in
`supportedLocales` (`lib/core/l10n/supported_locales.dart`), with `app_en.arb` as the template.

- **Every key ships in every language, in the same PR that introduces it.** Editing only
  `app_en.arb` and `app_pt.arb` and declaring the gap is not an option: `flutter gen-l10n` fills a
  missing key with the English text and leaves no trace, so the gap is invisible in the running app.
- **`test/l10n/arb_completeness_test.dart` is the gate** and fails per language, naming the missing
  keys. It has no allowlist, and adding one would restore the silence it exists to remove.
- **When behaviour changes, rewrite the string in all languages, not just English.** A stale
  translation is complete and passes the gate while describing something the app no longer does.
- Run `fvm flutter gen-l10n` after editing an ARB and commit the regenerated Dart alongside it.
- ICU placeholders and plural branches are code: `{count}` and the branch names must survive
  translation intact. Arabic has six plural categories — do not copy the English structure into it.

See `lib/l10n/docs.md` for the full context.

---

## 17. Reviewing a Screen Locally

A screen is judged on a running app beside its approved board: [ADR-0015](docs/adr/ADR-0015-a-screen-is-reviewed-beside-its-board.md). The run never touches production.

- Run against a local tripod-api with a local Postgres; its `DATABASE_URL` is never staging's or production's.
- Give the API `GCS_OC_BUCKET=tripod-image-uploads-staging`. Unset, it uploads to production's bucket.
- Run the app as a debug or profile build (`flutter run`, `flutter run -d chrome`), never a release build: release ignores `BACKEND_URL` and talks to production, and `flutter build web` is release by default.
- Always give that run `--dart-define=BACKEND_URL=…`. A debug or profile build with no value talks to production too.
- The Android emulator reaches the host at `10.0.2.2`, and the browser run's port (`--web-port`) must be in the API's `CORS_ORIGINS`.

---

*Reference for Flutter mobile apps. Use as `AGENTS.md` or `MOBILE.md` at repository root. Built using [agents.md](https://agents.md/) format.*
