# Noridoc: Recording Presentation

Path: @/lib/features/recording/presentation

### Overview

- Holds the user-facing screens for the recording feature: the recordings
  list, the detail screen, the recording flow / quick recording, the trim
  editor, the file import flow, and the supporting notifiers and widgets.
- The detail screen is the central hub for editing a recording's metadata.
  As of ENG-194 it is a thin consumer: its load orchestration and mutations live
  in `RecordingDetailNotifier` (see [./notifiers/docs.md](notifiers/docs.md)),
  which is also the home of the ENG-64 fix — a server-only recording opened for
  edit must download the audio and persist the row without dropping any metadata
  field.
- All persistence happens through the recording data layer at
  [../data/](../data/). Screens never write directly to Drift; the feature's
  notifiers read through providers in
  [../data/providers.dart](../data/providers.dart) and call typed repository
  methods, and screens forward to the notifiers.

### How it fits into the larger codebase

- Screens are wired into navigation by the top-level router in
  [/lib/core/router/](../../../core/router/) (e.g. `/recording/:id`,
  `/recording/:id/trim`, the recording flow, the file-import screen). The
  `/recordings` route also reads an optional `reviewFlag` query parameter
  (ENG-381), resolved through
  [../domain/entities/review_pendency.dart](../domain/entities/review_pendency.dart)'s
  `pendencyKindForCode` so an unrecognized code opens the list unfiltered
  instead of forwarding a value the server would 422 on (see
  [../../project/data/docs.md](../../project/data/docs.md) for the counters).
  On the web from `AppShell.wideBreakpoint` (1024 px) `RecordingsListScreen`
  lays out «Buscar», «Tudo · Falta algo» and «Filtrar» on one line and the
  recordings as `RecordingsTable` (ENG-3172); under it, and on every phone or
  tablet, the phone list.
  `RecordingsListScreen` re-applies that parameter, and the genre and
  subcategory, from `didUpdateWidget`, not only from `initState`: the tab keeps
  its `State` alive across visits, so without it a filter from an earlier visit
  outlives the URL that named it. The genre and subcategory are also applied
  again on every arrival by a link (a `go`), so the same genre link opened
  twice filters both times, but never on a tab tap: a filter the person cleared
  or picked in the sheet is how they left the tab, and it wins. The guard compares the new widget against the old one rather than
  against the notifier — a filter the user picked from the sheet or a chip is
  not in the URL and must survive an unrelated rebuild (ENG-383).
  **The division of labour between the two callbacks is the whole rule: the URL
  wins when the route *changes*, and a filter chosen on this screen is sticky
  the rest of the time.** So `initState` applies the pendency only when the
  route names one, exactly as it already did for `genreId`/`subcategoryId`; a
  `State` built from scratch — leaving the screen and coming back — must not
  wipe what the sheet set, and clearing on a route change, including the change
  to null the tab bar makes, is `didUpdateWidget`'s job alone. The
  re-application also re-fetches, which is not incidental: the narrowing lives
  on the server, so a list that only cleared its state would keep the narrowed
  page on screen under a URL that names no filter. Both halves are pinned in
  [/test/features/recording/presentation/recordings_list_filter_reset_test.dart](../../../../test/features/recording/presentation/recordings_list_filter_reset_test.dart).
  `didUpdateWidget` follows the pendency, and re-applies a changed
  `initialGenreId` or `initialSubcategoryId` and refetches, since those
  filters live on the server too (ENG-3310).
- The detail screen is now a thin consumer of `RecordingDetailNotifier`
  (ENG-194), which owns the load orchestration, the metadata/audio mutations,
  and the `localRecordingStreamProvider` listen (see
  [./notifiers/docs.md](notifiers/docs.md)). The screen's former direct
  dependencies — the heal companion
  ([../data/recording_heal_companion.dart](../data/recording_heal_companion.dart)),
  `serverRecordingToLocal`
  ([../data/server_to_local_recording.dart](../data/server_to_local_recording.dart)),
  the repository writes
  ([../data/repositories/local_recording_repository.dart](../data/repositories/local_recording_repository.dart)),
  and `localRecordingStreamProvider`
  ([../data/providers.dart](../data/providers.dart)) — all moved into the
  notifier. The screen reads `ref.watch(recordingDetailProvider(id))` for state;
  the user-initiated delete is still delegated to
  `RecordingsListNotifier.deleteRecording` (see Core Implementation and
  [./notifiers/docs.md](notifiers/docs.md)).
- The trim editor at
  [./trim_editor_screen.dart](./trim_editor_screen.dart) is now a thin
  widget: its editing state and split/save orchestration live in
  `TrimEditorNotifier` (see [./notifiers/docs.md](notifiers/docs.md)),
  which writes split children through
  `LocalRecordingRepository.splitRecordingReplacingParent`, following the
  propagation contract documented in
  [/docs/recording-split-semantics.md](../../../../docs/recording-split-semantics.md).
  The screen keeps only the audio player, transport playback, and the
  waveform viewport.
- Cross-feature dependencies: storyteller resolution
  ([/lib/features/storyteller/](../../storyteller/)), member loading and
  roles
  ([/lib/features/project/](../../project/),
  [/lib/features/auth/data/providers/role_provider.dart](../../auth/data/providers/role_provider.dart)),
  sync state for online/offline gating
  ([/lib/features/sync/presentation/notifiers/sync_notifier.dart](../../sync/presentation/notifiers/sync_notifier.dart)),
  and audio playback via `just_audio` — wrapped by
  `RecordingPlayerNotifier` (see
  [./notifiers/docs.md](notifiers/docs.md)) so the underlying
  `AudioPlayer` survives widget rebuilds.

### Core Implementation

- `recording_detail_screen.dart` is a thin `ConsumerStatefulWidget`
  (ENG-194). `build` reads `ref.watch(recordingDetailProvider(id))`; `initState`
  kicks `_notifier.load`. Every write handler is the same shape: show the
  dialog / sheet / file picker / progress spinner, call a `RecordingDetailNotifier`
  method, then map the returned `RecordingMutationResult` (or thrown error /
  `bool`) to a localized snackbar. The load orchestration, the metadata/audio
  mutations, and the `localRecordingStreamProvider` listen all live in the
  notifier (see [./notifiers/docs.md](notifiers/docs.md)) — the screen no longer
  imports `drift`'s `Value`, `http`, `dart:io`, the heal companion, or
  `serverRecordingToLocal`.
- The page ends with `RecordingFileDetails` (description, then file details).
  The about, classification, storyteller, info grid and status sections are no
  longer drawn (they leave in ENG-3167): notes here about their rows, labels,
  retry or controls describe nothing on screen.
- What stays in the widget: the dialogs / bottom sheets, the snackbar mapping,
  the `file_picker` invocation, the share/export UI (`AudioExporter`),
  `_probeDuration` (it spins up a real `AudioPlayer` to read the picked file's
  duration), and `_ensureLocalFile`. `_ensureLocalFile` is now only the
  **confirmation-dialog + progress-spinner shell**: it asks the user
  (`recording_downloadAudio`), shows a blocking spinner, and delegates the
  actual GCS download + cache write to `_notifier.downloadAndCache` — the
  hand-built insert it used to do was the ENG-64 corruption site, and the inline
  `http.get` is now behind the `audioCacheDownloaderProvider` seam
  ([../data/services/audio_downloader.dart](../data/services/audio_downloader.dart)).
- The `_canEditRecording` getter and the per-action client-side authorization
  it gates are unchanged (see below); it now reads the recording off
  `ref.read(recordingDetailProvider(id)).recording` instead of a screen field.
- **Delete is the one action both screens delegate, not inline (ENG-120).**
  The list and detail screens each only show the confirm dialog, call
  `RecordingsListNotifier.deleteRecording(recording)` (which takes a
  `LocalRecordingEntity` as of ENG-197 — the list already holds entities, the
  detail screen converts its Drift row at the call site via
  `localRecordingToEntity`), and `switch` on the
  returned `DeleteRecordingResult` to pick the notice (`forbidden` →
  the permission message as a failed quick notice with the info sign, `failed` →
  generic failure, `ok` → no notice). The notifier owns the whole flow — remote
  delete, the local Drift row, the audio file, and optimistic state removal
  — so the screens no longer touch `recordingApiRepositoryProvider`,
  `localRecordingRepositoryProvider`, `kIsWeb`, or `ForbiddenException` for
  delete. On `ok` *only*, the detail screen then refreshes genre stats and
  pops / navigates to `/recordings`; the list screen does nothing more
  because the notifier already removed the item from state (no refetch). See
  [./notifiers/docs.md](notifiers/docs.md) for the hard-delete semantics
  and the web-orphan fix.
- `trim_editor_screen.dart` is notifier-backed (ENG-193). It
  `ref.watch`es `trimEditorProvider(recordingId)` for the editing state
  and delegates every mutation and the save to `TrimEditorNotifier`
  (see [./notifiers/docs.md](notifiers/docs.md)). The widget retains
  only the device-bound pieces: it plays through `trimPlayerProvider`,
  the cut's one `AudioPlayer` per recording, which every screen of the
  cut shares and which is freed when the editor is left; the transport
  playback/seek listeners; and the playhead. The wave's bars live in the
  editor state. «Dividir em partes» pushes «Onde divide?»
  (`divide_screen.dart`, `/recording/:id/trim/divide`), which shares the
  editor state and the player; its close disc pops back and «Cortar» then
  leaves as its own close does, keeping the history below. With a division
  made, «Dividir em partes» stays on «Cortar» even while a stretch is out.
  With a division that counts, «Continuar» pushes «As partes»
  (`parts_screen.dart`, `/recording/:id/trim/divide/parts`): one row per
  part with its times and its own classification or «Igual à gravação»,
  a part taken out marked «Tirada». «Salvar N partes» asks once, then
  `saveParts`; back does nothing while it saves, and after it Gravações
  replaces the whole stack, with the quick notice «Dividida em N
  gravações». On the phone «Cortar»'s «Salvar» never asks «Salvar
  alterações?»: with nothing taken out (only the volume) it saves at once.
  The load is split deliberately —
  the notifier resolves the recording *row* (web fetch + map, or local
  resolution with a 404-vs-error fallback), then the widget wires the
  player, runs the `fileExistsProvider` availability check, loads the
  waveform peaks (`waveformLoaderProvider`) or synthesizes bars, and
  finishes the load by calling the notifier's `completeLoad` /
  `setUnavailable` / `loadFailed`. On save, the notifier exports the
  segments (native) or calls the server (web), then branches on whether the
  edit made any cut points (ENG-402): a gain-only edit runs the
  [../data/services/recording_boost_persister.dart](../data/services/recording_boost_persister.dart)
  pipeline (points the same row at the re-encoded audio, archives the file it
  replaced, kicks the upload queue — the recording's identity and its
  server-side copy are both kept), while an actual split runs the
  [../data/services/recording_split_persister.dart](../data/services/recording_split_persister.dart)
  pipeline (which writes the children, archives the parent, deletes it
  locally and best-effort remotely, and kicks `SyncNotifier.processQueue`
  so the new children start uploading). Either way the notifier returns a
  `TrimSaveOutcome` the screen `switch`es on to show the snackbar and
  navigate. See
  [/docs/recording-split-semantics.md](../../../../docs/recording-split-semantics.md#what-counts-as-a-split)
  for why only the cut-points case counts as a split.
- The detail screen's audio playback is owned by
  `RecordingPlayerNotifier` at
  [./notifiers/recording_player_notifier.dart](notifiers/recording_player_notifier.dart).
  Once `RecordingDetailNotifier.load` resolves the row into state,
  `RecordingPlayerBar`
  ([./widgets/recording_player_bar.dart](widgets/recording_player_bar.dart))
  — handed that `recording` — calls
  `ref.read(recordingPlayerProvider(id).notifier).load(filePath, url)` and
  watches the provider to render the play controls / loading / error sub-views;
  the replace-audio and storyteller-change paths re-resolve the row (notifier
  `load`) which re-drives the bar. Path resolution (stored path → docs dir →
  `recordings/` subdir) is delegated to
  [../data/services/audio_path_resolver.dart](../data/services/audio_path_resolver.dart).
- `file_import_screen.dart` is the multi-file import flow: it picks /
  drops candidates, probes each via
  [../data/services/audio_probe.dart](../data/services/audio_probe.dart),
  and saves the batch. On the web it first collects each entry's ficha; on
  the phone it saves at once with no ficha (genre and subcategory
  `unclassified`, no description), so the sync's `failed_description`
  pre-flight keeps the files on the device until their ficha is complete,
  then announces «N áudios importados» with «Completar ficha». The per-batch save
  delegates to the pure
  [./import_save_runner.dart](import_save_runner.dart) seam, which walks
  the entries and invokes a per-entry callback. That callback branches on
  `kIsWeb`: web uploads bytes straight to the server through
  `DirectRecordingUploader.upload`; native copies the file into the docs
  `recordings/` dir, always compresses WAV→M4A via FFmpeg, then writes a
  row through `LocalRecordingRepository.insertRecording` and lets the sync
  queue pick it up. The native compress step deletes the copied WAV
  (`destPath`) only when `compressToM4a` returns `true`, which now means a
  verified non-empty m4a exists on disk — the ENG-140 F18 delete-on-success
  contract documented in
  [/lib/core/platform/docs.md](../../../core/platform/docs.md). The web path is only "no Drift row" for small
  (single-shot, <5 MB) files; a large web import goes resumable and
  `DirectRecordingUploader` inserts a temporary `web_<serverId>` shadow row
  (`uploadStatus='web_uploading'`) to carry resume state, deleting it on
  success — see
  [../data/services/direct_recording_uploader.dart](../data/services/direct_recording_uploader.dart).
  Pure-logic seams like this and
  [./trim_edit_decision.dart](trim_edit_decision.dart) exist because
  `kIsWeb` is always false under test, so the branch-selecting orchestration
  is extracted to a headless-testable function while the screen keeps only
  the platform calls.
- A refused file never stops the others: `rejectionSentences` in
  [./file_import_rejection.dart](file_import_rejection.dart) gives one sentence
  per kind (did not open, cannot play on the phone, above 2 GB), each shown as
  an `uncut` quick notice so the next one, and what entered, wait for it. The
  screen stays when nothing entered.
  A failed picker or, on the phone, a failed write offers «Tentar de novo»; the
  write retry skips what already entered.
- Import validation lives in the same kind of seam:
  [./file_import_validation.dart](file_import_validation.dart) holds
  `isImportEntryValid` (genre, register, subcategory-when-the-genre-has-one,
  and — since ENG-354 — a description that passes `isDescriptionSufficient`
  from
  [../../../shared/utils/recording_description.dart](../../../shared/utils/recording_description.dart)).
  `_onSavePressed` is the only route into `_save`, and it is **all-or-nothing**:
  if any entry fails, every failing entry is flagged, the first is scrolled
  into view, a snackbar reports how many files are short, and nothing is
  written. A batch is never partially imported over a validation failure — the
  entries stay on screen so the user can fix them and press save again. Import
  is the one screen where the description gate can reject several items at
  once, hence the per-entry inline error rather than a single banner.
- The `_canEditRecording` getter on the detail screen is the single
  client-side authorization chokepoint for the recording. It gates the
  "⋮" popup menu (split/trim, export, replace, move, classify, cleaning
  flag, delete), switches off the two buttons under the player
  (`RecordingEditButtons`, shown to everyone) and is passed as `canEdit:`
  into the section widgets (`RecordingAboutSection`,
  `RecordingStorytellerSection`), which hide their own controls when it
  is false. The getter is now a thin delegate to the pure policy
  `canEditRecording` in
  [../domain/recording_edit_policy.dart](../domain/recording_edit_policy.dart);
  it feeds the policy the current `User`, the boolean from
  `RoleNotifier.canManageProject(recording.projectId)`, and
  `recording.userId`. See [../domain/docs.md](../domain/docs.md) for the
  rule and its rationale.
- **Duplicate titles are handled at both ends of the save (ENG-71).** The
  backend deduplicates `POST /api/oc/recordings` by `(project_id, title)`, so
  before saving, `ConfirmationStep._save` asks the server whether the resolved
  title is already taken (`listRecordings(..., title:, limit: 1)` plus
  `isTitleTaken` from
  [../../../shared/utils/recording_title.dart](../../../shared/utils/recording_title.dart))
  and stops with a snackbar so the user can rename. **Only a typed name stops
  the save (ENG-3290).** A taken automatic name gets seconds as in the send
  queue (ENG-3289): two lookups, and on web three create calls. On web a
  finished copy of this same recording is a save that worked, not a clash, and
  the name the last press sent is looked up first. **That lookup is
  best-effort by contract**: offline, with no active project, or on any API
  failure it answers `false` and the save proceeds exactly as before — losing a
  recording to a flaky lookup would be far worse than a late 409. That includes
  a **30 s timeout** on the call, matching the upload paths' `_apiTimeout`: the
  save blocks on this answer and the shared HTTP client bounds only the connect
  phase, so a connected-but-silent server would otherwise hold the saving
  spinner up forever. The form keeps one recording instant across every
  press of the same recording (ENG-3288), so after a lost create answer the
  web uploader can recognise the server's copy as its own and continue in it. The web
  direct-upload path additionally catches the create call's name clash and,
  for a typed name, shows the same message. On native the create happens later in the
  sync engine, which parks the row in `uploadStatus='failed_conflict'`; the
  detail screen then renders a `RecordingActionBanner` whose action opens the
  edit-details sheet, and `RecordingDetailNotifier.saveDetails` requeues the
  row via `resetAndRetry` once the title actually changes. **If the new title is
  taken as well**, the `PATCH` 409s, `saveDetails` returns
  `RecordingMutationResult.titleConflict` and `_openEditDetails` shows
  `recording_duplicateTitleMessage` for the attempted name; nothing is written,
  so the row stays `failed_conflict` and the banner keeps offering another
  rename. The inline "already used" warning compares
  `resolveRecordingTitle(text)` — the string the save actually persists — so a
  trailing space cannot slip a duplicate past it. `RecordingStatusSection`
  gives `failed_conflict` its own label (`recording_statusNameConflict`)
  instead of the generic failure label, and
  `RecordingsListState`'s *pending* filter includes it so a conflicted
  recording stays visible and actionable.
- **A recording the create rule refuses for its description gets the same
  treatment (ENG-354).** The sync engine pre-flights `isDescriptionSufficient`
  before the create call and parks the row in
  `uploadStatus='failed_description'` without issuing the request, so a legacy
  recording (or a split child that inherited a short parent description) stops
  being a silent permanent failure. `_buildDescriptionGapBanner` renders a
  `RecordingActionBanner` with `recording_descriptionGapMessage` whose action
  opens the edit-details sheet — which validates with the same predicate — and
  `RecordingDetailNotifier.saveDetails` calls `resetAndRetry` after the
  description write so the row rejoins the queue. `RecordingStatusSection`
  gives it its own label (`recording_statusDescriptionTooShort`), and the
  *pending* filter includes it. The status section's plain retry affordance
  deliberately does **not**, since a bare retry would hit the same
  pre-flight.
- **The two terminal statuses from ENG-377 follow the same pattern, with
  different exits.** `failed_exhausted` (the upload spent its retry budget)
  and `failed_missing_file` (the audio is no longer on the device) leave
  `getPendingUploadsOf`, so the detail screen and the list are where the user
  meets them. The exhausted banner offers `detail_retry` wired to
  `resetAndRetry` — and unlike the two statuses above, `failed_exhausted` *is*
  included in the status section's plain retry affordance, because a retry is
  exactly what it is waiting for. Under its sentence it says the
  stored `uploadStopCause` (ENG-3380): «Faltou internet.» for `noNetwork`,
  «O projeto não deixou enviar.» for `projectRefused`, nothing for `other` or
  a row from before the cause was kept. The missing-file banner deliberately does
  not offer a retry: `_resolveFilePath` already looked in all three places the
  app puts a recording and the app hard-deletes, so another attempt finds the
  same nothing; the action is `common_delete`, gated on `canEdit` — the same
  gate `RecordingActionMenu` already puts on delete,
  so the screen answers "who may delete this" the same way in both places.
  Retry is gated nowhere, on the same screen, because requeueing an upload the
  device already owns is not an edit of the recording.
  The missing-file status gets its own label on `RecordingStatusSection`
  (`recording_statusFileMissing`), and both statuses are matched by the
  *pending* filter. All five banners
  (title conflict, description gap, the two ENG-377 additions, and secondary
  collision) live in `RecordingUploadBanners`
  ([./widgets/recording_upload_banners.dart](widgets/recording_upload_banners.dart)),
  one widget the screen drops into `build` — which keeps `build` under the
  source-lines metric gate as banners are added, and makes the set testable
  without mounting the whole screen.
- **The "what does this recording still owe" prompt is a guided flow, not a
  banner (ENG-374).** The detail screen no longer renders a classify banner.
  `Scaffold.body` is now a `Stack`: the base layer is the existing wide/phone
  `LayoutBuilder` split (unchanged), and the top layer is `CompleteFichaOverlay`
  ([./widgets/complete_ficha_overlay.dart](widgets/complete_ficha_overlay.dart)),
  which `Positioned`s the pill (`CompleteFichaPill`,
  [./widgets/complete_ficha_pill.dart](widgets/complete_ficha_pill.dart))
  outside every scrollable so it stays reachable regardless of scroll
  position. The overlay owns all three of the pill's placement rules, because
  each of them is about something else already occupying that corner of the
  screen: it adds `MediaQuery.paddingOf(context).bottom` to its offset (the
  `Scaffold` body runs under the home indicator, and the pill would otherwise
  reach into the system gesture area); it uses a much larger offset on the wide
  layout, where the docked player strip sits at the bottom edge and a pill
  landing on it would put an `InkWell` over the seek slider; and it constrains
  the pill with a `Padding` + `Flexible` pair, since `Positioned(left: 0,
  right: 0)` pins the `Row` but a `Row` still hands *unbounded* width to a
  non-flexible child, which is what let the count badge spill off-screen under
  a large font. The phone layout's bottom scroll reserve comes from the same
  place (`CompleteFichaOverlay.scrollReserve`, 96px plus the gesture inset) so
  the last card clears the pill. The pill is gated on `_canEditRecording` (a user who
  cannot edit never sees it, not even the count) and renders nothing when
  there is nothing open. Its count and the sheet it opens both come from
  `recordingPendencies(recording)`
  ([../domain/entities/review_pendency.dart](../domain/entities/review_pendency.dart)),
  the one function that turns the server's flags (once the recording has a
  `serverId`) or the local classification/description/storyteller fields
  (before that) into an ordered list of steps. Tapping the pill opens
  `CompleteFichaSheet`
  ([./widgets/complete_ficha_sheet.dart](widgets/complete_ficha_sheet.dart)) in
  a modal bottom sheet; `_onFichaStep` routes each step to the existing editor
  (`_classifyRecording`, `_openEditDetails`, or the new `_pickStoryteller`,
  which now owns opening `showStorytellerPickerSheet` directly — the section
  widget takes an `onEditStoryteller` callback instead of building its own
  picker call, so the sheet and the section's "assign"/"reassign" controls
  share one entry point). The step list itself is frozen at open time so the
  sheet's ordering never reshuffles under the user's finger; only which steps
  count as *resolved* is recomputed, by a `Consumer` that re-reads
  `recordingDetailProvider` and diffs against the frozen list on every
  rebuild — a step is crossed off only once it drops out of a fresh
  `recordingPendencies` read. Because that requires the entity to be rebuilt
  from the server, this works online (every successful edit reloads it) but
  **cannot complete a step while offline** — the edit call fails before the
  entity is ever refreshed.
- `notifiers/` holds the Riverpod notifiers for the recording list,
  recording flow, and detail-screen playback (see
  [./notifiers/docs.md](notifiers/docs.md)); `widgets/` holds the
  dialogs and section widgets shared by the detail and list screens
  (see [./widgets/docs.md](widgets/docs.md)).

### Things to Know

- **The list re-asks the server after a visit to the detail screen.**
  `recordings_list_screen.dart` awaits its `context.push('/recording/:id')` and
  fires `fetchRecordings()` when it returns. Under a pendency filter the list is
  the server's answer to a question the detail screen just changed — the server
  recomputes the review flags on every write — so without the refetch a
  recording the user has just corrected stays in the list of things still to
  correct. This predates ENG-381 and was untested until ENG-383; the regression
  test is
  [/test/features/recording/presentation/recordings_list_refetch_after_detail_test.dart](../../../../test/features/recording/presentation/recordings_list_refetch_after_detail_test.dart).
  Note the refetch is a fresh page one: pages the user pulled in with `loadMore`
  before opening the detail are dropped.
- **The recordings list and its leaf cards are end-to-end entity-typed
  (ENG-196).** `recordings_list_screen.dart` reads
  `RecordingsListState.recordings` as `List<LocalRecordingEntity>` and passes
  each entity straight into its row. ENG-196 deleted the
  temporary `_entityToCardRow` shim that ENG-197 used to re-hydrate a Drift row,
  and dropped the screen's orphaned `app_database.dart` import. The
  `isUnclassified` / `hasSecondary` reads resolve through the entity's
  classification extension (see [../domain/docs.md](../domain/docs.md)) instead
  of the row's. As of ENG-199/ENG-200 the **detail tree is migrated too**: the
  detail-screen section widgets (status / info-grid / player bar
  / classification section) type their `recording` as `LocalRecordingEntity`, the
  screen's own `_ensureLocalFile` / `_persistSecondary` / `_deleteRecording`
  paths deal in the entity (`_deleteRecording` no longer wraps with
  `localRecordingToEntity` — the state already holds the entity), and the screen
  imports the entity's classification extension
  ([../domain/entities/local_recording_entity_classification.dart](../domain/entities/local_recording_entity_classification.dart))
  rather than the row's. With this the recording feature's UI is entity-typed
  end to end except where the data layer still needs a row (the heal/server
  resolution inside `RecordingDetailNotifier.load`, the split child-companion
  build).
- **`/recordings?view=missing` opens the list in «Falta algo» (ENG-3204).**
  The route reads `view` into `initialMissing`; the older
  `?reviewFlag=<code>` links keep opening the same view. Any other value
  opens «Tudo».
- **«Falta algo» opens on a different empty state when the server could not
  answer (ENG-381, ENG-3146).** `recordings_list_screen.dart` computes
  `pendencyUnanswered` (the view is «Falta algo», it holds no row of its own,
  and the device is offline or the fetch failed) ahead of the ordinary "no
  recordings" branch and renders `_MissingUnanswered` instead. Without
  an answer the view still lists what the device holds for it (ADR-0004),
  ending on «Precisa de internet para ver o resto.» offline or «Não deu para
  ver o resto agora.» after a failed answer, unless the server's rows are
  on screen; the state shows
  only when that is nothing. Offline its button leads to «Tudo», a failed
  fetch gets a retry (ENG-3147). In this view each row's second line names
  what is missing (`whatIsMissing`) and carries no state unless the recording
  also needs the person. The condition reads the view's rows before the
  search, so a search emptying the list is never blamed on the connection. See
  [./notifiers/docs.md](notifiers/docs.md) for the notifier side (`setView`,
  `fetchFailed`).
- **Listener-driven re-renders (now in the notifier, ENG-194).** The
  recording shown is `RecordingDetailState.recording`, a `LocalRecordingEntity`
  (ENG-199/ENG-200), and `RecordingDetailNotifier.build` (native only)
  `ref.listen`s `localRecordingStreamProvider(id)`, which now carries
  `LocalRecordingEntity?`; a write that changes a content/operational field the
  entity carries patches the entity into `state`, which re-renders the watching
  screen. A write touching only the persistence-only columns the entity drops
  (`lastRetryAt`/`md5Hash`) is deduped upstream and never re-emits, so the screen
  no longer rebuilds on upload-bookkeeping churn (see
  [../data/repositories/docs.md](../data/repositories/docs.md)). The re-render
  hazard is otherwise identical: this is what makes the ENG-64 bug user-visible —
  a corrupt cache insert immediately blanks the description on screen even though
  the user did not edit anything, so cache writes still have to be exhaustive.
- **Heal runs at most once per online open.** The heal companion in the
  notifier's `load` is gated on the resolved row having a non-empty
  `serverId` *and* either missing its `gcsUrl` (while uploaded/verified) or
  missing its `userId`; rows that already have `gcsUrl` and `userId` are
  not heal-refreshed, which avoids redundant API calls. Inside the heal
  companion itself the corruption marker is `userId IS NULL`: only rows
  that lost userId to the original bug get user-content fields filled
  from the server. Healthy rows never get their description / storyteller
  / secondary classification touched — intentional clears survive.
- **Web vs native divergence.** On `kIsWeb`, the detail flow does not use
  Drift at all — `RecordingDetailNotifier.load` always fetches via the API and
  renders an in-memory `LocalRecording` from `serverRecordingToLocal`, the
  per-action local mirror writes are skipped, and the
  `localRecordingStreamProvider` listen is not registered. The
  `_ensureLocalFile` download path returns early on web. The trim editor for web
  routes to a dedicated `/trim` path that uses streamed audio.
- **Edit controls are role/ownership gated, not just login gated
  (ENG-142).** Every edit affordance on the detail screen flows through
  the one `_canEditRecording` getter, so a single policy decides
  visibility of the popup menu and all section edit buttons. The rule
  (in [../domain/docs.md](../domain/docs.md)) makes a recording editable
  only for platform admins, managers of *that* recording's project, and
  the recording's own creator; ordinary non-owner users no longer see
  those controls. This is a UX/authorization-surface fix, not a security
  boundary — the server remains the enforcement point and a matching
  server-side check is tracked separately (ENG-81). The getter still
  short-circuits to non-editable while `RecordingDetailState.recording` is null
  (before the row resolves).
- **Online-first, but only once the server already knows the recording — and
  since ENG-399, a distinction between "the server refused" and "the server
  was never reached".** Edits call the server first (now inside the
  notifier's mutations, ENG-194) when the recording's `uploadStatus` is one
  the server has already seen — `{'uploaded', 'verified'}` — or on web, where
  every recording is server-backed; a recording that is still
  `local`/`failed`/`uploading` has nothing to correct server-side yet, so the
  edit is written straight to Drift with no server call at all and rides
  along on the eventual upload — this is intentional, not a fallback, and the
  method returns `RecordingMutationResult.success`, not `savedLocallyOnly`:
  nothing is owed to a server that has never seen the row. The gate for
  deciding whether an edit is owed to the server is **not the same across the
  four metadata mutations, and that inconsistency is deliberate (ENG-399),
  not an oversight to unify**: `classify`/`saveSecondary` gate on
  `hasServerId`, `toggleCleaningStatus` on `uploadStatus` in
  `{'uploaded', 'verified'}` (or web), and `moveCategory` calls the server
  unconditionally. Unifying them would touch every one of those call sites'
  local-only semantics at once, for a benefit no bug report asked for.
  `uploadStatus` has no client-side enum
  (it is a loose `String` throughout this layer, tracked as `needs-api` in
  ENG-174), so every "does the server already know this recording" gate has
  to independently spell out both statuses; besides `toggleCleaningStatus`
  the idiom also guards `_needsGcsRefresh` and `replaceAudio` above. Before ENG-376,
  `toggleCleaningStatus` checked only for `'uploaded'`, so a `verified`
  recording — most of what is listed once sync has caught up — silently
  skipped the server call: the local row was written, `load()` re-read it,
  and the screen reported success while the server never learned of the
  edit.
  **When the call is made, ENG-399 classifies the result instead of
  collapsing every failure into `failed`.** All four mutations route the
  actual `updateRecording` call through the notifier's private
  `_pushMetadata`/`_refusal` pair
  ([./notifiers/docs.md](notifiers/docs.md)), which tells a refusal — the
  server was reached and said no — apart from not reaching it at all. A
  refusal is `updateRecording` throwing `ForbiddenException` (403) or
  returning a plain non-exceptional `success: false` (any other non-200
  status; `RecordingApiRepositoryImpl.updateRecording`, see
  [../data/repositories/docs.md](../data/repositories/docs.md), only throws
  on 401/403/409, so a 500 lands here); the local row is left untouched,
  exactly as before ENG-399. Everything else — the up-front offline check
  (`SyncNotifier.isOnline`, native only) failing, or *any* other thrown
  exception, including `UnauthorizedException` (401) and `ConflictException`
  (409) — is unreachable: the edit is mirrored to the local row anyway and
  the method returns `RecordingMutationResult.savedLocallyOnly`, and the
  screen shows a quick notice with the info sign (`recording_savedOnDeviceOnly`) telling the
  user the change is on this device and will be sent when the connection
  returns. Web has no local row, so an
  unreachable server there is treated the same as a refusal (`_pushMetadata`
  maps any thrown exception to `rejected` under `kIsWeb`), not a
  `savedLocallyOnly`.
  **A `savedLocallyOnly` edit resends itself as of ENG-403 — the user no
  longer has to repeat it online.** `getPendingUploadsOf` (the upload queue's
  source, see [../data/repositories/docs.md](../data/repositories/docs.md))
  only selects `uploadStatus` in `{'local', 'failed', 'uploading'}`, and none
  of the metadata mutations touch `uploadStatus`, so the edit was never going
  to ride the upload queue or its counters (`SyncState.pendingCount` still
  does not count it). What resends it instead is a second, narrower queue:
  the mutation that took the unreachable branch also marks the fields it
  wrote as owed (`_settleOutbox`, [./notifiers/docs.md](notifiers/docs.md)),
  and `SyncEngine` drains that queue on every pass, rebuilding the request by
  reading the current value back off the row rather than replaying a stored
  payload — see [/lib/features/sync/docs.md](../../sync/docs.md) for the
  drain and its error taxonomy. The `recording_savedOnDeviceOnly` notice
  was rewritten to match (ENG-403): it said the change stopped at this device
  and asked the user to **redo it online**, which is now wasted work, and says
  instead that it will be sent on its own when the connection comes back.
  ENG-403 edited only `app_en.arb` and `app_pt.arb`, and the other nine
  locales inlined the English source until ENG-410 gave the key a translation
  of its own in each of them; none is left holding the ENG-399 redo
  instruction.
  **ENG-405 gives the pending state a mark, on the list card and on the detail
  screen's status card.** `MetadataSyncStyle.forStatus`
  (`widgets/metadata_sync_mark.dart`) is the single mapping from
  `metadataSyncStatus` to a glyph, a colour token and a label, in the same
  shape `CleaningStatusStyle` uses, so the two surfaces cannot describe one row
  differently. It returns **null** for `synced` *and* for any token this build
  does not recognise — a row written by a newer build draws nothing rather than
  a guessed alarm the user could not act on. The card renders
  `RecordingMetadataSyncMark` (public, so a test can assert absence by type) as
  a row under the footer rather than a fourth chip inside it: the footer
  already rations width between the classification, the pendency chip and the
  duration. The detail screen renders a `StatusRow` directly under the upload
  row.
  Two states, deliberately not one: `pending` takes `colors.secondary` and a
  clock, because reconnecting is all it needs and alarm buys nothing; the three
  `failed_*` take `colors.error` and a glyph per cause (lock / copy /
  alertOctagon), because they never clear themselves. All four labels name the
  *edit*, never the upload — the two axes are independent and a `verified`
  recording can still owe one, so a mark reading "not sent" without a subject
  would be taken for the audio. The mark's text carries **no `maxLines`**,
  unlike every other line on the card: the cause and the way out live at the
  end of the sentence, and a two-line ceiling measurably truncated the
  refusals at 1.0x on a 320dp phone.
  **The mark is read off the database, not off what the list fetched.** The
  list shows the server's projection for every recording the server knows
  about, and `serverRecordingToLocal` reports `synced` by construction — which
  is every recording that can owe an edit, since the outbox requires a
  `serverId`. So `RecordingsListNotifier` follows
  `metadataOutboxProvider` (see [../data/docs.md](../data/docs.md)) and applies
  it both at server-conversion time and on every stream tick; that is also what
  makes the mark clear itself after a drain behind the Wi-Fi gate, where
  `lastSyncAt` — the list's usual refetch trigger — is deliberately not
  written. A broken outbox stream leaves the screen unmarked but is reported
  through `_reportUnexpected`, so the quiet is a decision and not a blind spot.
  One kind of edit still doesn't ride this queue: one made while the
  recording is still `local`/`failed`/`uploading` — that edit never needed a
  resend queue, since it rides the eventual create call instead. The
  storyteller assignment was the other exception until ENG-411 gave
  `setStoryteller` the same "unreachable" / "refused" distinction as the rest
  ([/lib/features/sync/docs.md](../../sync/docs.md)).
  **A 401 or a 409 landing in the generic catch and being classified as
  unreachable is a gap inherited from ENG-380, now with a wider reach.** A
  stale/expired session or a write the server refused for some other reason
  is not the same thing as being offline, but `_pushMetadata`'s `catch (_)`
  does not distinguish them. This already applied to `saveRecordingDescription`
  ([../data/use_cases/save_recording_description.dart](../data/use_cases/save_recording_description.dart)),
  whose own generic catch has the identical shape; `saveRecordingTitle`
  ([../data/use_cases/save_recording_title.dart](../data/use_cases/save_recording_title.dart))
  is the one exception — it special-cases `ConflictException` with its own
  `rethrow` so a duplicate-title 409 reaches `saveDetails` as
  `titleConflict` rather than a local-only save, but still swallows a 401
  the same generic way. ENG-399 did not introduce this shape; it extended it
  from those two ENG-380 use-cases to the four `_pushMetadata`-based
  mutations, none of which carry a title-conflict-style carve-out.
  The notifier hands the outcome back
  as a `RecordingMutationResult` and
  the widget surfaces errors through the shared `showErrorNotice` helper
  ([/lib/shared/widgets/error_notice.dart](../../../shared/widgets/error_notice.dart)),
  which is handed the **typed** caught exception so it localizes via the type
  switch (ENG-104; the throwing catch-sites no longer build a raw
  `ScaffoldMessenger`/`SnackBar` from an interpolated `e`). The share/export
  path is the odd one out: it does not throw but inspects a `Result.error`
  string, which previously got string-interpolated straight into a raw
  `SnackBar`. ENG-186 routed those `Result.error` branches through the same
  helper, which shows only the localized `recording_exportShareFailed` message.
  `AudioExporter`'s raw reason is technical/English and already logged; routing
  it through the friendly mapper would mis-fire import-oriented branches (a
  `file not found` reason becomes an import message), so it is intentionally not
  surfaced. See
  [/lib/core/errors/docs.md](../../../core/errors/docs.md) for the `template`
  contract. The delegated
  delete path is the exception: it does not throw but returns a
  `DeleteRecordingResult`, and a `forbidden` result is shown as a
  `QuickNoticeTone.failed` notice.
- **Before ENG-399, only two of the four metadata mutations had this offline
  fallback.** `toggleCleaningStatus`/`moveCategory`/`classify`/`saveSecondary`
  used to have no connectivity check and turn any exception from
  `updateRecording` — including a plain offline network error — into
  `RecordingMutationResult.failed` with no local write at all, throwing away
  the user's edit; that gap predated ENG-376 but only mattered for
  already-`uploaded` recordings, and started firing for most of what is
  listed once the server-call gate above also started covering `verified`.
  ENG-399 landed in two commits — `toggleCleaningStatus`/`moveCategory`
  first, then `classify`/`saveSecondary` (whose `savedLocallyOnly` handling
  in the screen had shipped in the first commit but was unreachable dead code
  until the second) — extracting the shared `_pushMetadata`/`_refusal`
  classification described above. The second commit also fixed
  `saveRecordingTitle`
  ([../data/use_cases/save_recording_title.dart](../data/use_cases/save_recording_title.dart))
  to agree with its sibling `saveRecordingDescription`
  ([../data/use_cases/save_recording_description.dart](../data/use_cases/save_recording_description.dart)):
  it used to return `SaveTitleResult.saved` when offline with a `serverId`,
  where `saveRecordingDescription` already returned `savedLocallyOnly` in the
  identical situation.
- **The "download for edit" UX dialog gating.** `_ensureLocalFile` first
  asks the user for confirmation (`recording_downloadAudio`) before
  pulling the bytes. If the user cancels, no write happens; if the
  download fails, the dialog dismisses and a localized error snackbar is
  shown.
- **Import batch save is idempotent on retry (ENG-80).** Two layers
  cooperate. First, the import screen tracks which entries have already been
  saved in a `_completedEntryIds` set that outlives a single save and is
  keyed by entry id; `runImportSave` skips any entry already in that set, so
  if one entry throws part-way through a batch, the already-uploaded entries
  stay in the list and a second tap of Save re-runs only the still-pending
  ones instead of re-uploading the completed ones. Removing an entry also
  drops it from the set. Second, re-attempting an entry that failed *after*
  its server metadata already exists is safe: the metadata create
  (`_createMetadata` in
  [../data/services/direct_recording_uploader.dart](../data/services/direct_recording_uploader.dart))
  is idempotent server-side and returns the same `serverId`, so no duplicate
  recording is created. The real ENG-80 defect was on the large web
  (resumable) path: that path persists a `web_<serverId>` shadow Drift row
  to carry resume state, and a retry that re-derived the same `serverId`
  re-wrote that row. The original code used a plain insert, which crashed
  with `UNIQUE constraint failed: local_recordings.id` and left the import
  unable to complete from the import screen. `_uploadResumable` now writes
  the shadow row with `LocalRecordingRepository.upsertRecording`, so the
  retry reconciles the existing row and the resumable service resumes from
  the persisted offset (`resumableSessionUri`/`uploadedBytes`) instead of
  crashing or re-uploading what already landed.
- **The trim editor's minimum-segment floor is time-based, not a fraction of
  the recording (ENG-66).** `kMinTrimSegment` (250 ms) and the derived
  `minSplitGapFraction(totalDuration)` in
  [./trim_edit_decision.dart](trim_edit_decision.dart) are the single source
  of the floor every split-creating and split-dragging gesture enforces.
  Before ENG-66 each of four call sites hardcoded the same `0.03` fraction
  directly, so the effective floor grew with the recording's length (~1 s on
  a 33 s file, ~5.4 s on a 3-minute one) instead of staying fixed. A gesture
  below the floor is still a silent no-op — ENG-66 moved where the floor sits,
  it did not add feedback when you hit it. `TrimWaveform` and
  `TrimWaveformPanel`
  ([./widgets/trim_waveform.dart](widgets/trim_waveform.dart),
  [./widgets/trim_waveform_panel.dart](widgets/trim_waveform_panel.dart))
  take a `totalDuration` parameter — fed from `TrimEditorState.totalDuration`
  in `trim_editor_screen.dart` — purely to convert the floor into fraction
  space at the point of use; the panel's existing `*Label` fields are
  pre-formatted strings and cannot serve this. The consumers are
  `TrimWaveform._addSplitAt`/`_moveSplit` (create/drag a marker). Dragging a handle guards against the floor varying with
  `totalDuration`: on a recording shorter than two floors there is no legal
  position at all, so the handle holds still instead of letting `clamp` throw
  on inverted bounds. `minSplitGapFraction` is deliberately uncapped for the
  same reason — a file too short to hold two minimum segments, or one whose
  duration is unknown, refuses every cut rather than quietly shrinking the
  floor below 250 ms. Two consequences worth knowing. First, per-segment
  taxonomy in `TrimEditorState` is keyed by segment midpoint and remapped by
  nearest midpoint when the segmentation changes; both were implicitly sized
  against the 3% floor, so the key gained decimal places and the remap
  tolerance became relative to the receiving segment's own width — otherwise
  neighbouring segments shared one override key, and a re-split carried an
  override a dozen segments away. Second, lowering the floor made short
  segments createable, which is also why the native export path
  ([../data/docs.md](../data/docs.md)) had to stop assuming every save
  without a gain change can stream-copy — see that doc's exporter bullet.
- **A second, untouched floor still blocks a short cut next to an existing
  marker.** The handle hit-test radius (`_handleRadius` 12 + `_handleHitSlop`
  24 = 36 logical px in `TrimWaveform._hitTestMarker`) is checked before a
  long-press is treated as "create a split" — a long-press inside that
  radius of an existing marker removes it instead of adding a new one. In
  pixels-per-second terms (width ÷ duration), half a second is under 2 px
  on a 3-minute recording, so the two handles would be visually stacked
  anyway; the wave has no zoom, so a short cut next to a marker is not
  reachable by finger. This floor was
  deliberately left alone by ENG-66: shrinking the hit-slop would make the
  long-press-to-remove gesture harder to land, trading one usability problem
  for another, and belongs to its own slice.
- **The trim loader distinguishes a failed load from a missing recording
  (ENG-140 F21).** Resolving a server-only recording (now in
  `TrimEditorNotifier.load` →
  [./notifiers/docs.md](notifiers/docs.md)) calls `apiRepo.getRecording`.
  A thrown error is not swallowed as "not found": only an HTTP 404
  (`isRecordingNotFound` in [./trim_load_error.dart](trim_load_error.dart))
  falls through to the not-found state; any other error
  (network/timeout/server) is stored as `loadError` on `TrimEditorState`,
  which the widget localizes via `friendlyErrorFor`. Because a failed
  load also leaves `recording` null, the screen's `build` checks the
  error state **before** the not-found state, so a real error is shown
  instead of a misleading "not found" screen.
- **Quick Recording is resilient to large system fonts via responsive
  layout (ENG-171).** The recording-flow "ready" state (in
  [./widgets/recording_step.dart](widgets/recording_step.dart)) reflows under a
  large OS `textScaler` rather than clamping it down — see
  [./widgets/docs.md](widgets/docs.md). The complementary app-wide *high*
  ceiling (2× max) lives at the `MaterialApp` builder; that invariant is owned
  by [/lib/core/theme/docs.md](/lib/core/theme/docs.md). This screen is the
  first slice of the staged app-wide a11y program (ENG-177).
- **The `AudioPlayer` lives outside the widget tree.** ENG-69 was the
  regression where it lived inside a `StatefulWidget` State and a layout swap
  on rotation disposed it mid-playback; the fix hoists it into
  `RecordingPlayerNotifier`.
- **The guided-completion flow is tested through its widgets, never through the
  screen (ENG-374).** `_onFichaStep`'s wiring to the real
  `_classifyRecording`/`_openEditDetails`/`_pickStoryteller` handlers stays
  unverified by any test. Everything geometric was pulled out into
  `CompleteFichaOverlay` precisely so it *could* be tested: its placement
  against a wide-layout player strip and against the home-indicator inset is
  covered in
  [/test/features/recording/presentation/widgets/complete_ficha_overlay_test.dart](../../../../test/features/recording/presentation/widgets/complete_ficha_overlay_test.dart),
  and both widgets are covered at 1.0x/1.5x/2.0x (en, fr, pt) in
  `complete_ficha_pill_text_scale_test.dart` and
  `complete_ficha_sheet_text_scale_test.dart`. Behaviour lives in
  [/test/features/recording/presentation/widgets/complete_ficha_test.dart](../../../../test/features/recording/presentation/widgets/complete_ficha_test.dart).
  The same constraint used to block any test of the conditional banners, which
  is why they were moved out of `build` into `RecordingUploadBanners`
  (ENG-377): the per-status wiring — which message, which action, whether the
  action is gated — is covered directly in
  [/test/features/recording/presentation/widgets/recording_upload_banners_test.dart](../../../../test/features/recording/presentation/widgets/recording_upload_banners_test.dart),
  and `RecordingActionBanner` itself keeps its own generic test
  ([/test/features/recording/presentation/widgets/recording_action_banner_test.dart](../../../../test/features/recording/presentation/widgets/recording_action_banner_test.dart)).
  Note what those tests can and cannot pin: a recording has one
  `uploadStatus`, so the four status banners are mutually exclusive and their
  relative order is unobservable. The only real ordering fact — an upload
  banner precedes the secondary-collision warning — is the one asserted.
- **Secondary-classification collision is prevented, not validated
  (ENG-72).** A secondary classification is invalid only when its whole
  `(register, genre, subcategory)` triple is identical to the primary
  triple — sharing the genre while differing in subcategory is a
  legitimate pair. The pickers therefore hide the one option that would
  complete an identical triple instead of letting the user build it and
  then complaining:
  [./widgets/secondary_classification_fields.dart](widgets/secondary_classification_fields.dart)
  for classify / move, and
  [./widgets/segment_taxonomy_sheet.dart](widgets/segment_taxonomy_sheet.dart)
  for per-segment overrides in the trim editor. There is no inline "same
  as primary" error and the segment sheet's save button is never
  disabled. Call sites must thread the **full** primary triple into the
  pickers — with only the genre id the hide-logic under-restricts and a
  colliding triple gets through, which is why those parameters are
  `required` even where they are nullable. The two surfaces that still
  warn both target **legacy rows** — the app can no longer create a
  colliding row, but the database can already hold one: the detail
  screen's red banner (`_hasSecondaryCollision`), resolved manually with
  "Clear secondary", and `TrimEditorScreen`, which refuses to open for
  such a row (the split is impossible for every segment, and the FFmpeg
  export runs before the persist would reject it). The picker itself
  resets a colliding field on **construction** as well as on a primary
  change, so opening it on a legacy row does not show a blank field that
  secretly still holds the old value. The predicate behind all of these is
  `secondaryEqualsPrimary(...)` in
  [../domain/entities/classification.dart](../domain/entities/classification.dart);
  see
  [/docs/recording-split-semantics.md](../../../../docs/recording-split-semantics.md).

Created and maintained by Nori.
