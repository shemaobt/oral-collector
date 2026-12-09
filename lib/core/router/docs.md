# Noridoc: Core Router

Path: @/lib/core/router

### Overview

- The app's single `GoRouter` instance and its route table. Everything a user
  navigates to — auth screens, the tabbed shell, and the top-level screens
  reached by pushing off a tab — is declared in
  [./app_router.dart](app_router.dart).
- Owns two `redirect` concerns that run before any route builds: the
  authenticated-vs-auth-screen gate, and a deep-link scheme redirect used by
  the iOS Live Activity.
- Does not own navigation *state* itself — it reacts to
  [../auth/auth_notifier.dart](../auth/auth_notifier.dart) via
  `refreshListenable` and to the project notifier via per-route `redirect`
  callbacks that read Riverpod directly.

### How it fits into the larger codebase

- `routerProvider` is read once, at the top of the widget tree, to build
  `MaterialApp.router`. Every screen under `lib/features/*/presentation`
  reaches the router only through `context.go` / `context.push` /
  `GoRouterState.of(context)`, never by holding a `Navigator` reference
  directly.
- On the web the browser tab is titled by `ScreenTitle` from the top page's
  location, never by a screen's own build, because the shell keeps hidden tabs
  mounted. A screen named after its content hands that name to `PageName`.
- The auth gate reads `authNotifierProvider.isAuthenticated`
  ([../auth/docs.md](../auth/docs.md)) through `_RouterNotifier`, a
  `ChangeNotifier` that forwards `ref.listen` into `refreshListenable`. This is
  why login/logout redirect immediately: clearing `currentUser` fires
  `notifyListeners()`, which makes `GoRouter` re-run `redirect` on the current
  location without a route change of its own. The router's first redirect
  only runs after `lib/main.dart` awaits the startup gate
  (`appStartupProvider`, [../startup/docs.md](../startup/docs.md)), so it
  never sees a transient logged-out flash while `restoreSession` is still
  running.
- An address opened while signed out travels to the sign-in as
  `/login?from=…` and opens after it (ENG-2812). Only a path inside the app is
  honoured. A session that ends while the app is open carries no address: the
  next sign-in goes Home. An address opened again while signed out, in a
  freshly loaded app (reload then Back, another tab), is an opened address
  like any other and opens after the sign-in.
- While a recording is in course or paused, the import and trim addresses
  wait (ENG-3124): the redirect keeps the person where they were and shows
  «Você está gravando. Termine antes.» with «Voltar» to the recording. A
  redirect cannot cancel a `push` in go_router 14 (it pushes a copy of the
  current screen), so every in-app tap that opens them refuses first too.
  From another tab it lands on the list or the recording, not there.
- `AppShell` ([../../shared/widgets/docs.md](../../shared/widgets/docs.md))
  wraps a `StatefulShellRoute`: each tab is a branch with its own
  Navigator, kept alive while another tab shows. Its container is `TabFade`,
  not go_router's `IndexedStack`: a tab change fades the tab that leaves out,
  then the one that arrives in (a cut under less motion). A tab that is not in
  use is out of reach, as in go_router's own container, and the arriving tab
  takes taps only once it starts to show. A tab tap is `goBranch`: it
  returns to the branch's last screen, or to its first when the tab is already
  in use. On a device the Record tab is the exception: it pushes `/record`
  outside the shell; on the web it is `goBranch`, and the shell hides the bar
  on `/record`, and while a `PinnedFoot` screen is shown. Below 1024 px the
  web hides it on every page that is not Início, Gravar or Gravações, as the
  phone does, without moving a route (ENG-3615). On the web a take
  starts only from the person's tap: the shell's record action asks for it, and
  `/record` reached any other way (reload, address, sign-in, browser Back or
  Forward) waits ready (ENG-2813). On a phone the screen starts at once.
- **A tab's screen outlives its visit, so it refreshes on return.** The shell
  counts the entries into each tab (`TabVisits`), whether by a tap or by a `go`
  that lands in another tab (a save goes to `/home`). Home, Recordings
  and Profile refresh when that count rises past the one they were
  built at, so a first visit fetches once. The shell also counts the entries
  that were not a tab tap (arrivals): a screen whose address carries a filter
  (Recordings' genre) applies it only on an arrival. Record is the exception: its pages
  are keyed by that count and by their address, so every entry starts a fresh
  flow, as it did when every tab change built a new page.
- Several routes gate on `projectNotifierProvider.activeProject` in their own
  `redirect` (record, recovery-confirm, import-file):
  reading Riverpod state directly inside a `GoRoute.redirect`, rather than
  threading a guard widget, is how this router expresses "you need an active
  project to be here."
  `/recovery-confirm` also sends Home when nothing is pending, in the redirect
  and not from its screen: a page left in the Record branch must never navigate.
- On the phone `/profile` is an inner screen like the others: top-level, over
  Home, with a back disc and no bar; its doors open it with `openScreen`, never
  `context.go`, or it would have nothing to go back to. On the web it stays in
  its tab's branch, beside the menu.
- A page's door to Recordings goes to the tab and remembers the pages to go
  back through (`recordingsBackToProvider`, outermost first). The system back
  rebuilds them over Home, so a storyteller's page still closes to the list.
- The storyteller form closes to the list, or to the project's page when its
  address says it was opened from there (`?from=project`).
- On the phone `/admin` is an inner screen too, opened from Profile's row.
  The route has no redirect: `AdminDashboardScreen` itself sends anyone who is
  not a platform admin to `/profile`.

### Core Implementation

- **Deep-link scheme redirect runs first.** If the incoming URI scheme
  matches `RecordingConfig.liveActivityUrlScheme`, the redirect returns the
  router's *current* location (or `/home` if none) instead of following the
  scheme as a path — the Live Activity's deep link exists only to bring the
  app to the foreground, not to navigate anywhere, so this redirect is a
  no-op with a fallback.
- **No route defines its own transition.** Routes use `builder:`, so each page
  asks the theme's `pageTransitionsTheme` (see
  [/lib/core/theme/docs.md](/lib/core/theme/docs.md)); a route edited to carry
  its own would bypass the per-platform map.
- **Every route is declared exactly once conceptually, but appears twice in
  the file.** `/recording/:id`, `/recording/:id/trim`,
  `/import-file`, `/project/:id/settings`, `/project/:id/hours`, the storyteller routes, and
  `/admin` are each declared under `if (!isWeb)` **outside** the
  shell, and again under `if (isWeb)` **inside** a branch, where `isWeb` is
  `isWebPlatformProvider` (so a test can run the web table). So is `/record`,
  the only address that records.
  Only one branch compiles into the running app for a given platform — this
  is not dead code, it is two different Navigator placements for the same
  path, chosen by `kIsWeb` at route-table construction time:

  | Platform | Where `/recording/:id` (and siblings) live | Navigator |
  | --- | --- | --- |
  | Device (`!kIsWeb`) | top-level `GoRoute`, sibling of the shell | root `Navigator`, one level above the shell |
  | Web (`kIsWeb`) | `GoRoute` inside its tab's branch | that branch's `Navigator` |

  This split is deliberate and intentionally not unified as part of any single
  ticket — flattening it would change which `Navigator` these screens push
  onto, and that Navigator placement is exactly what governs system-back
  behaviour (below). A reader who edits one branch without checking `kIsWeb`
  will silently change behaviour on only one platform.
- **The shell's routes are one list per tab** (home, record, recordings,
  and on the web profile and admin), one branch each, in the order of
  `ShellTab` and of the tabs. A web-only route sits in the list of the tab it
  belongs to, under `isWeb`. There is no list of projects (ENG-3103): the
  project's page and its storytellers open from Home's «Trocar projeto», so
  on the web they sit in Home's list. The project's page falls back to
  `/home`, its storytellers and its hours to the project's page.
- Routes that need an active project (`/record`, `/recovery-confirm`,
  `/import-file`): no active project, back to `/home`. `/record` and
  `/import-file` first wait for the saved project to be read, so a refresh
  stays put (ENG-2813); `/recovery-confirm` does not wait. The web `/record`
  lets a recording in progress through without one (ENG-3108).
- **On the web a screen opens with `go`, so its address is its own.**
  `openScreen` (`go` on the web, `push` on a phone) and `popOrGo` (pop when
  something can, else `go` to the parent) live in `navigation.dart`; a back
  button that only calls `Navigator.pop` is dead after a refresh or a `go`.
- **The storyteller picker's «new storyteller» row stays a `push`.** It only
  shows inside a task in progress (the recording's save step, the
  classification field), whose take lives in the flow screen's state; a `go`
  would drop it. The form opened that way keeps the address of the screen under
  it. From the phone sheet it pushes `/new-storyteller/:projectId`, a route
  outside the shell, so the form lands over every open sheet.

### Things to Know

- **System back on a device pops the root Navigator, and the root falls
  through to leaving the app.** Because `/recording/:id` and its siblings are
  top-level routes outside the shell on a device, pushing one of them
  (e.g. from `recordings_list_screen.dart`'s `context.push('/recording/${id}')`)
  stacks on the root `Navigator`. A system back there pops that route
  normally. At the root of the stack — nothing left to pop — a system back
  falls through to `SystemNavigator.pop`, which leaves the app; this is
  standard `WidgetsApp`/`Navigator` behavior, not something this router
  overrides. [../../../test/core/router/system_back_test.dart](../../../test/core/router/system_back_test.dart)
  pins both outcomes by driving the router through the actual platform
  channels rather than tapping an AppBar back arrow — see
  [../../../test/support/system_back.dart](../../../test/support/system_back.dart)
  for why the arrow is not an equivalent test (it calls `Navigator.maybePop`
  directly and would stay green even if the channel path were broken).
- **Predictive back is the path a real device takes, not the legacy
  `popRoute` channel.** `android/app/build.gradle.kts` builds against
  `flutter.targetSdkVersion`, which resolves to Android API 36 with the
  Flutter version this repo pins; since Android 15 (API 35), predictive back
  is enabled by default for apps targeting that level, and
  `android/app/src/main/AndroidManifest.xml` has no
  `android:enableOnBackInvokedCallback` override to opt out. A device
  therefore drives the `flutter/backgesture` channel (`startBackGesture` /
  `commitBackGesture`), and only falls back to the legacy `flutter/navigation`
  `popRoute` when the framework declines the gesture. Both channels were
  measured, in a widget test, to produce the same pop/leave outcome for this
  router's route table; `system_back_test.dart` covers both.
- **A reproduce-first investigation (ENG-68) did not reproduce the reported
  "back closes the app from a recording's detail screen" defect off-device.**
  The tests above are a regression guard for the behavior as measured in a
  widget test, not evidence that the defect was fixed — nothing in this
  router or in `AndroidManifest.xml`/`build.gradle.kts` changed to address it.
  If the defect resurfaces, it is real device/OS behavior not captured by a
  widget test's platform-channel simulation, and needs on-device
  reproduction.
- **A counted `pump(duration)` loop is not a substitute for `pumpAndSettle`
  when asserting a route was popped.** A route removed by a system back stays
  mounted through several fixed-duration pumps and only unmounts once the
  widget tree settles; a test that pumps a fixed number of times can read a
  route as still present when it has, in fact, already been told to leave.

Created and maintained by Nori.
