# Noridoc: Project Data Layer

Path: @/lib/features/project/data

### Overview

- Owns the side-effecting backends for projects: the HTTP repositories that
  list/create/update projects, languages, and members, plus the device-local
  cache that survives offline launches.
- Project persistence sits behind an injectable `ProjectCache` interface
  ([project_cache.dart](project_cache.dart)) so the cache-read and cache-write
  timing can be decoupled in tests; the real `SharedPreferences` singleton
  couples them, which made an ordering race untestable (ENG-80).
- `providers.dart` ([providers.dart](providers.dart)) wires the cache and both
  repositories as Riverpod `Provider`s consumed by the notifiers in the
  presentation layer.

### How it fits into the larger codebase

- Project data is one of the app's most widely-watched state sources. The
  presentation notifier
  ([/lib/features/project/presentation/notifiers/project_notifier.dart](../presentation/notifiers/project_notifier.dart))
  is the single source of truth (`projectNotifierProvider`) for the project
  list, available languages, and the user's **active project**. Screens across
  home, profile, and recording watch it because the active project scopes
  recording capture, file import, and the recordings list; this folder supplies
  the data that backs that state.
- `ProjectRepositoryImpl`
  ([repositories/project_repository_impl.dart](repositories/project_repository_impl.dart))
  and `StatsRepositoryImpl`
  ([repositories/stats_repository_impl.dart](repositories/stats_repository_impl.dart))
  implement the domain contracts
  ([/lib/features/project/domain/repositories](../domain/repositories)) and talk
  to the backend through the shared
  [/lib/core/network/authenticated_client.dart](../../../core/network/authenticated_client.dart).
  A 401 still surfaces as the `UnauthorizedException` the notifier hands to
  [/lib/core/auth/auth_notifier.dart](../../../core/auth/auth_notifier.dart) — via
  the decode helpers' `throwForResponse` on body-decoding methods, and via
  `guardResponse`
  ([/lib/core/network/api_error_handler.dart](../../../core/network/api_error_handler.dart))
  on the no-body/conservative methods (see "Core Implementation").
- Both the repository and the cache serialize via `Project.fromJson` /
  `toJson` and `Language.fromJson` / `toJson`
  ([/lib/features/project/domain/entities](../domain/entities)), so the
  on-device cache format is the server's JSON shape and stays in sync with the
  wire contract automatically.

### Core Implementation

- `ProjectCache` exposes `read()` (nullable) and `write(projects, languages)`.
  Unlike a single-list cache, both collections travel together in one
  `ProjectCacheSnapshot` value type, persisted under separate keys
  (`cached_projects` / `cached_languages`). `read()` keys off the projects blob:
  null when nothing is cached or the blob is corrupt, with an empty language
  list tolerated.
- `SharedPreferencesProjectCache` intentionally swallows any malformed-cache
  failure with a broad `catch` and returns null, so a corrupt cache degrades to
  an empty/offline state rather than throwing. The catch is broad rather than
  `on Exception` because the un-migrated `Project.fromJson` / `Language.fromJson`
  still force-cast, so a bad cached record raises a cast `Error`, not an
  `Exception` (ENG-148); it narrows once those factories adopt the safe-readers
  in [/lib/core/serialization](../../../core/serialization/docs.md).
- The repositories are thin request wrappers that fail loudly on unexpected
  status codes and map JSON into entities, but the failure path differs by method
  shape after ENG-153. **Body-decoding** reads/creates (`getProject`,
  `listProjects`/`listLanguages`/`listMembers`, create/update) go through
  `decodeObject` / `decodeList`
  ([/lib/core/network/response_decoder.dart](../../../core/network/response_decoder.dart)),
  which fold the status check into the decode: any non-2xx becomes a typed
  `AppException` and a malformed body a catchable `ParseException`, replacing the
  old bespoke `guardResponse` + `Exception('Failed to …')`. The list reads then
  wrap the decoded array in `parseList`
  ([/lib/core/serialization](../../../core/serialization/docs.md)), which
  **skips-and-logs** a malformed element instead of failing the page; single
  objects stay fail-fast on a wrong-shaped root. **No-body** mutations
  (`removeMember`, `inviteMember`) keep `guardResponse` plus the bespoke
  `Exception`. All differ from the cache above, which drops the whole snapshot
  on any bad record. The repositories do not cache; caching is the notifier's
  decision after a successful fetch.
- The mutation/stats surface is **typed at the repository boundary** (ENG-94):
  `updateProject`/`createProject` take a `ProjectUpdate`
  ([../domain/entities/project_update.dart](../domain/entities/project_update.dart))
  whose `toJson` builds the PATCH body, and `getProjectStats` returns a parsed
  `ProjectStats`
  ([../domain/entities/project_stats.dart](../domain/entities/project_stats.dart))
  instead of a raw `Map` and now routes non-200 through the decoder (no silent
  `{}`). `ProjectUpdate.toJson` encodes the partial-update distinction: a `null`
  field is omitted (left untouched) while a `clearDescription` flag emits an
  explicit `null` to clear it — the wire cannot otherwise tell "leave alone"
  from "clear". The PATCH answer has no language name, code or counts, so
  `ProjectNotifier.updateProject` takes only the name and the description
  from it. `ProjectStats.fromJson` reads its totals through the
  safe-readers
  ([/lib/core/serialization](../../../core/serialization/docs.md)) and its fields
  are nullable so a caller can fall back to the project's own counts. The two
  **review counters are the exception and read tolerantly**: both
  `review_flag_counts` and `recordings_with_review_flags` drop a wrong-typed
  value instead of throwing the `ParseException` the safe-readers would. They
  shipped after the rest of the endpoint and feed one counter on a screen whose
  fetch is already best-effort, so losing a counter costs a poorer screen while
  throwing costs the payload. The tolerance is only worth anything applied to
  both — one strict field would lose the payload regardless of the other.
- The notifier hydrates from `ProjectCache.read()` on build (fire-and-forget, so
  cached data appears before the network returns) and persists the enriched
  project list via `ProjectCache.write()` after a successful fetch. The
  router's guard on `/record` and `/import-file` awaits that hydration; a read
  that fails, with any error (browser storage throws ones that are not an
  `Exception`), is reported and answers as nothing saved.
- The saved projects and the active-project id belong to the person who last
  signed in. A sign-in or sign-up by someone else removes them and resets the
  notifier, and a fetch asked before that is dropped. Sign-out and an expired
  session leave them for the same person to come back to.

### Things to Know

- **The two review counters do not sum, and must never be added (ENG-374).**
  `GET /api/oc/projects/{id}/stats` sends `review_flag_counts` (how many
  recordings carry each flag code) beside `recordings_with_review_flags` (how
  many *distinct* recordings carry any flag). A recording with three open
  fields adds one to each of three codes but only one to the distinct count, so
  summing the map to answer "how many recordings need attention" over-reports —
  by a plausible amount, which is the kind nobody catches. Anything showing a
  recording count reads `recordings_with_review_flags` and nothing else; the
  project page's «sem ficha» is that count. A code's presence in the map means
  nothing, only its count does: the server seeds every known code at zero.
  ENG-377 is an open bug of exactly this shape elsewhere in the repo, so treat
  the trap as recurring rather than hypothetical.
- **Server-wins-after-fetch invariant.** Build kicks off cache hydration without
  awaiting it, so a slow `read()` can resolve after a fast `fetchProjects()` has
  already populated fresh server data. Hydration bails when the fetch has
  completed, checked via `lastFetched` on `ProjectState`
  ([/lib/features/project/presentation/notifiers/project_state.dart](../presentation/notifiers/project_state.dart)).
  The `ProjectCache` seam exists primarily to make this ordering testable.
- **Hydration guards twice.** Unlike the genre cache
  ([/lib/features/genre/data](../../genre/data)), project hydration performs an
  extra `await` (`_restoreActiveProject`, which reads/writes prefs) between the
  read and the `state =`. A second `lastFetched` re-check closes the window where
  a fetch completes during that gap, so a late hydration still cannot clobber
  authoritative server data.
- **The active-project id lives outside this cache.** The user's selected
  project (`active_project_id`) has its own lifecycle and is read/written
  directly in `SharedPreferences` by the notifier, deliberately kept out of
  `ProjectCache`. The cache carries only the project/language reference data.
- **`fetchProjects` joins a read already under way.** The app shell asks for the
  projects once the person is inside, and Home asks again on opening; the second
  call shares the first read instead of making another. Once a read ends, the
  next call hits the server again, so pull-to-refresh on multiple screens still
  refreshes. `lastFetched` serves exclusively the hydration guard.
- **`getProjectStats` now throws on non-200; "best-effort" lives at the call
  site, not the repository.** It previously returned an empty `Map` on any
  non-200, silently hiding the failure. It now routes non-200 through
  `throwForResponse` ([/lib/core/network](../../../core/network/docs.md)) like
  the other reads. The settings screen
  ([../presentation/project_settings_screen.dart](../presentation/project_settings_screen.dart))
  is the only caller and wraps the stats fetch in its own `try`/`catch`,
  falling back to the held project's counts (`GET /api/projects/{id}` carries
  none, nor a language name) so a stats failure no longer fails the whole screen
  load. The page writes the server's answer back into the held list and cache. Note this stats endpoint lives on
  `ProjectRepositoryImpl`, distinct from `StatsRepositoryImpl`.
- **Provider override is the supported injection point.** Tests and any
  alternate backend swap the cache by overriding `projectCacheProvider`; nothing
  else in the app constructs `SharedPreferencesProjectCache` directly.
- **A project is created with its key (ENG-3690).** `createProject` sends
  `client_key`, made when the creation sheet opens and kept until it closes, so
  «Criar» tapped again after an error is answered with the project the server
  already created (ENG-3662); two sheets make two keys. When that
  project differs from what the sheet holds (name, language or description
  changed after the error), the notifier sends the difference as an edit and
  only then says it was created; a failed edit keeps the sheet open, with the
  same key. After a timeout or a lost connection the notifier sends the same
  creation once more by itself, with the same key, whose answer is the person's
  own project; if that send gets no answer either, the sheet shows the failure
  and «Criar» again uses the same key. A refusal is not sent again. The web
  storyteller form compares and edits its storyteller the same way.

Created and maintained by Nori.
