# Noridoc: Recording Presentation Widgets

Path: @/lib/features/recording/presentation/widgets

### Overview

- Shared widgets used by the recording feature screens: dialogs (move
  category, classify, replace audio, edit details, leave-without-saving),
  sections of the
  detail screen (status, info grid, storyteller, quick actions,
  about, upload progress), the guided ficha-completion overlay/pill/sheet
  (`CompleteFichaOverlay`/`CompleteFichaPill`/`CompleteFichaSheet`, ENG-374),
  recording flow widgets
  (segment cards, waveforms, finalizing overlays, recording step), the list
  card, the wide window's table of recordings (`RecordingsTable`, on the
  kit's `AppTable`, with the row's one state mark), the pending-web-upload
  card, and the hero player + playback controls.
- These widgets are leaf consumers: they `ref.watch` notifiers and
  data-layer providers but do not own long-lived resources. Anything
  that must survive a widget rebuild (the active `AudioPlayer`, the
  capture pipeline) lives in notifiers under
  [../notifiers/](../notifiers/).
- Most widgets read theme via `AppColors.of(context)` and localized
  strings via `AppLocalizations.of(context)`.

### How it fits into the larger codebase

- Consumed by the recording feature screens at [../](../) — the detail
  screen, recordings list, recording flow, trim editor, and file import
  screens all compose widgets from this folder.
- Widgets that mutate recording state call into
  [../../data/repositories/](../../data/repositories/) via providers
  in [../../data/providers.dart](../../data/providers.dart) — they
  never write to Drift directly. The detail-screen action handlers
  (replace, classify, move, etc.) live on
  [../recording_detail_screen.dart](../recording_detail_screen.dart);
  the widgets surface user intent via callbacks.
- Audio playback widgets read the `AudioPlayer` by calling
  `recordingPlayerProvider(recordingId).notifier.audioPlayer()` — a
  method, not a field, because `riverpod_lint`'s
  `avoid_public_notifier_properties` (a blocking gate since ENG-158)
  bans public notifier fields/getters (see
  [../notifiers/docs.md](../notifiers/docs.md)). The widgets never
  construct an `AudioPlayer` themselves — that is the notifier's
  responsibility.
- Cross-feature widget reads include storyteller resolution from
  [/lib/features/storyteller/](../../../storyteller/) and project
  membership from
  [/lib/features/project/presentation/notifiers/](../../../project/presentation/notifiers/).

### Core Implementation

- `RecordingHeroPlayer` (the hero card at the top of the detail
  screen) is a `ConsumerWidget` that watches
  `recordingPlayerProvider(recording.id)` and dispatches to one of
  four sub-views: loading spinner, error label, "no audio available"
  text, or `RecordingPlayerControls`. It reads `MediaQuery` to pick a
  wide vs phone layout for its own chrome, but the underlying player
  is the same provider entry across both layouts — rotation does not
  recreate it.
- `RecordingPlayerControls` renders one bar: the play/pause disc, the
  `SeekWave` and a "position / duration" label that shrinks before the
  wave loses width. It reads the long-lived `AudioPlayer` via
  `notifier.audioPlayer()` and wires the wave's `onSeek` to
  `notifier.seek`; the disc calls `notifier.togglePlay`.
  The space-bar shortcut is provided by `PlaybackKeyHandler`, which
  is web-only.
- The taxonomy-edit dialogs (classify, move category, secondary
  classification) return a value object the detail screen consumes to
  call the server and mirror the change locally; the replace-audio
  dialog is the confirmation gate that fronts
  `_handleReplaceAudio` on the detail screen.
- Recording-flow widgets (the recording step, segment card, scrolling
  waveform, finalizing overlay, confirmation step) consume
  `recordingSessionNotifierProvider` and visualize the segmented
  recorder's progress; they call back into the notifier for transport
  actions. Reached from the bar's record disc, `RecordingStep` starts at once
  with the unclassified sentinels; classification is asked after the recording
  (ENG-3121).
  `ConfirmationStep` is the only widget that triggers persisting a
  freshly captured `local_recording` row, but it does not build the Drift
  companion itself: both its save paths (`_save` native, `_saveWebDirect`
  web-direct) construct a `LocalRecordingEntity` and pass it to
  `LocalRecordingRepository.saveRecording`, and the data layer maps that entity
  to the companion (ENG-192, ENG-201 — see
  [../../data/repositories/docs.md](../../data/repositories/docs.md)). It is
  reused by both the normal recording flow and crash recovery via
  [../recovery_confirm_screen.dart](../recovery_confirm_screen.dart).
- A description is mandatory to save (ENG-354). The rule lives in
  `isDescriptionSufficient` /
  [../../../../shared/utils/recording_description.dart](../../../../shared/utils/recording_description.dart)
  and is measured in extended grapheme clusters, so no writing system pays more
  for the same amount of text. Two widgets gate on it, and both call that one
  predicate rather than re-implementing the comparison:
  `ConfirmationStep._save` (the sole route into `_saveWebDirect`, so one guard
  covers the native and the web-direct paths alike) and
  `_EditRecordingDetailsSheetState._onSave`. Both surface the failure inline —
  `errorText` on the description field, cleared as the user types — and neither
  disables its Save button, matching how the sheet already treats a missing
  title. The widget gates are the only *save-time* enforcement: recordings saved
  before ENG-354 are grandfathered in the database, nothing migrates, and the
  Drift column stays nullable. They are not grandfathered on the wire — the API
  requires the description on create, so the sync engine pre-flights the same
  predicate and parks such a row in `uploadStatus='failed_description'` until the
  edit sheet fixes it (see [/lib/features/sync/docs.md](../../../sync/docs.md)).
- The file-import surfaces gate on the same predicate through
  [../file_import_validation.dart](../file_import_validation.dart):
  `isImportEntryValid` folds the description rule in beside genre / register /
  subcategory, and `descriptionErrorText` renders the one message both layouts
  show. `FileMetadataCard` (narrow) and the `FileMetadataEditor` data table
  (wide) each hang it off the description field's `errorText`, gated on the
  same `hasError` flag the classification fields already use — so the message
  appears when the user presses save. It then clears **while the user types**,
  matching the other two surfaces: neither description field has an `onChanged`
  in either layout, so `_FileImportScreenState` attaches a listener to each
  entry's `descriptionController` when the entry is created and rebuilds from
  there (`_onDescriptionChanged`). The rebuild is what re-evaluates
  `descriptionErrorText`; the row's `hasError` flag itself is only dropped once
  `_clearErrorIfResolved` finds the *whole* entry valid, exactly as the
  genre / subcategory / register / bulk handlers do — so a fixed description
  can clear its own message while the row stays flagged for a missing genre.
  `_onSavePressed` also clears every flag on its success branch, so nothing
  stays marked red through a save that was allowed to proceed. The wide
  table gained a description column with ENG-354; before that it had no
  description input at all, which would have left the gate unsatisfiable on a
  desktop-width screen.
- List-side widgets (filter line, filter sheet) consume
  `recordingsListNotifierProvider` and the genre/project notifiers; they emit
  user intent back to `recordings_list_screen.dart`.
- `ActiveFilterLine` (`active_filter_line.dart`) names the filters that are on,
  in the sheet's order and with «marcadas para limpeza» last; a tap opens
  «Filtrar», and «Limpar» turns every filter off and empties «Buscar»
  (ENG-3151).
- `RecordingsFilterSheet` (`filter_sheet.dart`) edits a draft and applies it
  in one `applyFilter`; its number is the notifier's `previewCount`, asked
  through `previewFilter` on each change.
- `CompleteFichaOverlay`/`CompleteFichaPill`/`CompleteFichaSheet`
  ([complete_ficha_overlay.dart](complete_ficha_overlay.dart) /
  [complete_ficha_pill.dart](complete_ficha_pill.dart) /
  [complete_ficha_sheet.dart](complete_ficha_sheet.dart), ENG-374) are the
  guided-completion widgets that replaced the detail screen's classify
  banner: a floating pill showing how many `PendencyKind`s
  ([../../domain/entities/review_pendency.dart](../../domain/entities/review_pendency.dart))
  a recording still owes, and the bottom-sheet checklist it opens. All three are
  presentational — they take the step list, the resolved set, and callbacks —
  and own no providers; the orchestration (opening the sheet, recomputing
  what is resolved, routing a tapped step to an editor) lives on
  [../recording_detail_screen.dart](../recording_detail_screen.dart), see
  [../docs.md](../docs.md). Two layout rules are load-bearing and easy to undo
  by accident. The overlay exists as a separate widget so the pill's placement
  can be tested without the screen (which cannot be pumped loaded), and it is
  where the safe-area offset, the wide-layout offset above the docked player
  strip, and the width constraint on the pill all live. The sheet scrolls its
  step list inside a `Flexible`/`SingleChildScrollView` and keeps the CTA
  outside it: at 2.0x the steps alone outgrow a phone screen, and a CTA that
  scrolled with them ended up below the bottom edge with nothing left to bring
  it back. Its subtitle counts the steps that are still *open*, not the length
  of the list, and disappears when that count reaches zero.
- `PendingWebUploadCard` (ENG-196) is the presentational, stateless card for
  one resumable web upload, rendered once per item by
  `PendingWebUploadsBanner` ([./pending_web_uploads_banner.dart](pending_web_uploads_banner.dart)).
  It takes a `LocalRecordingEntity` plus `hasStoredAudio` / `isResuming` flags
  and `onResume` / `onDiscard` callbacks; it owns no state and no providers.
  It was split out of the banner's inline per-item body precisely because
  the banner is gated on the platform and so never rendered under the CI
  widget tests — extracting the card let the card's layout be exercised
  directly on the VM while the banner kept the platform gate, the repository
  read, and the resume/discard orchestration. `hasStoredAudio` (ENG-427)
  picks between the two bodies: with the audio still in browser storage the
  card says the upload will carry on from where it stopped, and without it the
  card asks for the file again, because those are two different things to the
  person reading. Its actions sit in an `OverflowBar`, not a `Row`: at 2.0x on
  a 320dp phone the two labels do not fit side by side in most locales, and
  they stack instead of running off the card
  ([/test/features/recording/presentation/widgets/pending_web_upload_card_text_scale_test.dart](../../../../../test/features/recording/presentation/widgets/pending_web_upload_card_text_scale_test.dart)
  holds all eleven).
- `PendingWebUploadsBanner` is the stateful half: it reads the signed-in
  person's `web_uploading` rows through
  `LocalRecordingRepository.getPendingWebUploads` (another person's never
  show, ENG-3308), asks storage
  whether each row's audio is still there, and owns resume and discard. Since
  ENG-427 a resume takes one of two paths. When the row carries a storage
  address **and the bytes are still under it**, the banner reads them and
  uploads straight from them — the person presses Resume and nothing else is
  asked of them. Otherwise it opens the file chooser exactly as before. The
  discriminator is the address plus a live existence check, never the origin of
  the audio: a web import's bytes come from a browser `File` and die with the
  page, and rows written before ENG-427 carry an invented
  `web_import_<millis>_<serverId>` name that is not distinguishable from a real
  key by shape, so both fall out through the same "found nothing" branch. Not
  finding the bytes is an ordinary answer, not an error. Two details are
  load-bearing: the storage key is passed on as the `FileSource.storageKey`, so
  an upload cut short a second time still leaves a row that leads back to the
  bytes; and the size check stays on the chooser path only, since stored bytes
  are the original ones and there is nothing to compare them against. After a
  successful resume from stored bytes the bytes are deleted rather than left
  for the 24-hour sweep (ENG-426). The banner does not resume on its own at
  startup — resuming without asking for a *file* is not the same as resuming
  without asking for *permission*, and pushing a large recording up an
  expensive connection is not the app's call.
- `RecordingUploadBanners` (ENG-377) renders every banner that explains why a
  recording is not on the server — title conflict, description gap, spent
  retry budget, missing audio file, secondary-classification collision — in a
  fixed order, each configured from the shared `RecordingActionBanner`. Split
  out of `RecordingDetailScreen.build` for the same reason as
  `PendingWebUploadCard` above: the loaded detail screen cannot be pumped in a
  widget test, so the wiring was untestable while it lived there. It is
  presentational — a `LocalRecordingEntity`, a `canEdit` flag and four
  callbacks, no providers. `canEdit` disables the action but never hides the
  banner: a viewer who cannot fix the problem should still be told what it is.

### Things to Know

- **«Para salvar» is `ParaSalvarSheet` with one `ParaSalvarRow` per kept
  recording (ENG-3134).** Home's «Falta fazer» opens it. A row's disc plays the
  finished audio, else the segments in order, as one source. «Continuar
  gravando» shows only where it can work: on a phone, on a recording that was
  interrupted, never on one with finished audio (kept by «Depois»). It
  pushes `/record-flow`, like every other phone entry to the recording screen. «Descartar todas» asks first and deletes exactly the
  recordings the question counted.

- **The resume banner's tests run on the live binding, and that is not a
  stylistic choice (ENG-427).** `PendingWebUploadsBanner` waits on browser
  storage, which under test is `idb_shim`'s in-memory IndexedDB — the same
  complete implementation `WebFileStore`'s own tests use. On the default widget
  binding the whole test runs on a fake clock, and an IndexedDB transaction
  never completes there no matter how many frames are pumped, so
  [/test/features/recording/presentation/widgets/pending_web_uploads_banner_test.dart](../../../../../test/features/recording/presentation/widgets/pending_web_uploads_banner_test.dart)
  calls `LiveTestWidgetsFlutterBinding.ensureInitialized()`. The alternative was
  swapping the store for a map, which would have made the tests pass while
  proving nothing about the storage the feature actually runs on. Two
  consequences for anyone editing that file: nothing there may use
  `pumpAndSettle` — the resume button spins a `CircularProgressIndicator` that
  never settles, so the tests pump until a stated condition holds — and the
  banner reaches storage and the picker through providers
  (`fileExistsProvider`, `readFileBytesProvider`, `deleteFileProvider`,
  `audioFilePickerProvider`) and the platform gate through
  `isWebPlatformProvider`, all of which are overridden there. The chooser is the
  only stand-in in the file, and even it is asserted on by "was it opened",
  never by what it returned.
- **`FinalizingOverlay`'s error body is chosen by `FinalizationErrorKind`, and
  its button does not discard anything (ENG-408).** The screen used to render
  one hardcoded pair of strings for every failure, so a browser recording that
  produced no blob was told "we tried to recover the audio but no segments were
  available" — segments do not exist on web, and the recovery it promised
  cannot happen there. Pass `errorKind`; `_errorBody` maps each kind to copy
  that is true for it, and the missing-segments wording survives only under
  `noSegments`, where it is accurate. The action is labelled
  `recording_finalizationErrorBack`, not "Discard and return", because
  `dismissFinalizationError` only clears state — it deletes no audio, and on a
  `finalizationFailed` the recording is still in the unsaved list.
- **The hero player is not the owner of playback state.** The
  `AudioPlayer` lives in `RecordingPlayerNotifier` (an
  `AutoDisposeFamilyNotifier` keyed by recording id). The hero player
  watches that notifier's `RecordingPlayerState` for the loading /
  error / hasAudio fork. This split was introduced by ENG-69: when
  the player lived in a widget `State`, the detail screen's
  `LayoutBuilder` swap at the 700 dp threshold disposed it
  mid-playback on rotation. See [../notifiers/docs.md](../notifiers/docs.md)
  for the lifecycle contract.
- **The widgets in this folder do not call repositories directly.**
  Edits flow up through callbacks to the owning screen
  (`recording_detail_screen.dart` for the detail dialogs;
  `recordings_list_screen.dart` for the list filters), which performs
  the server call first and then mirrors locally via
  `LocalRecordingRepository`. This keeps the "online-first then mirror
  locally" invariant in one place — see
  [../docs.md](../docs.md) and
  [../../data/repositories/docs.md](../../data/repositories/docs.md).
- **The detail-screen sections do not decide who may edit.** The
  `canEdit` flag passed into `RecordingAboutSection`,
  `RecordingQuickActions`, and `RecordingStorytellerSection` only toggles
  control visibility; the actual role/ownership decision is the screen's
  `_canEditRecording` getter delegating to the policy in
  [../../domain/docs.md](../../domain/docs.md). A section showing its
  edit buttons therefore implies the screen already granted edit rights.
- **Cleaning-status presentation has one source of truth.**
  `RecordingStatusSection`'s cleaning row no longer maps the status String
  (none / needs_cleaning / cleaning / cleaned / failed) to its icon / color /
  label itself; it calls `CleaningStatusStyle.forStatus` from
  [/lib/shared/utils/cleaning_status_style.dart](/lib/shared/utils/cleaning_status_style.dart).
  The status section renders a neutral "not flagged" row for
  non-flagged (none / unknown) statuses. Colors come from the resolved
  `AppColorSet` (`needs_cleaning` → `accent`, `cleaning` → `info`,
  `cleaned` → `info`, `failed` → `error`), so it is theme-aware in dark
  mode. Three private cleaning-mapping helpers
  on the status section were deleted in favor of `CleaningStatusStyle`.
- **Waveform widgets are isolated from the player.**
  `scrolling_waveform.dart` and `trim_waveform.dart` consume the
  `WaveformExtractor` service from
  [../../data/services/](../../data/services/) for visualization; they
  do not share an `AudioPlayer` instance with the hero player.
- **`PlaybackKeyHandler` is web-only.** On non-web platforms it
  returns `child` as-is. The Focus + space-bar shortcut is meant to
  match desktop-browser audio player conventions; mobile does not get
  it.
- **"Returned from background" is detected by a real-background flag,
  not the previous lifecycle state.** `recording_step.dart` re-activates
  the capture audio session on resume (otherwise the mic comes back
  dead on Android 14+). The framework synthesizes intermediate states,
  so the return path is always `paused → hidden → inactive → resumed` —
  the state immediately before `resumed` is *always* `inactive`, never
  `paused`. The widget therefore latches a flag whenever it sees
  `hidden`/`paused` and only acts on the following `resumed` (and only
  while `isRecording`), calling
  `recordingSessionNotifierProvider.notifier.reactivateAudioSession()`
  and showing the "continued in background" banner for 3s. A bare
  `inactive` blip (e.g. opening iOS control center, which never reaches
  background) leaves the flag unset, so it neither re-activates nor
  shows the banner — this avoids the false positive a `previous ==
  inactive` check would produce.
- **This widget's resume path is distinct from OS-interruption
  recovery.** The foreground/background re-activation above is owned by
  the widget and the session notifier. Re-activation after an OS audio
  interruption (phone calls, another app grabbing audio) is a separate
  path inside
  [../../data/services/segmented_recorder.dart](../../data/services/segmented_recorder.dart),
  which subscribes to the platform `interruptionEventStream` and
  re-activates the session itself.
- **`ConfirmationStep._saveWebDirect` deletes the uploaded recording's bytes
  from browser storage once the upload succeeds (ENG-421).** On web the
  captured/imported audio bytes are read via `file_ops.readFileBytes` from
  the durable IndexedDB store in
  [/lib/core/platform/web_file_store.dart](../../../../core/platform/web_file_store.dart)
  (see [/lib/core/platform/docs.md](../../../../core/platform/docs.md)); once
  `DirectRecordingUploader.upload` returns a `serverId`, those bytes are
  redundant with the server's copy and `file_ops.deleteFile` removes them.
  The same key is handed to the uploader as the source's `storageKey`, which
  is what lets an upload cut short before that point record where its audio
  still is (ENG-427).
  This is a deliberate leak-prevention step, not cleanup of a bug: before the
  bytes were made durable the module-level map that held them died with the
  tab, capping the leak; persisting them (the ENG-421 fix) turned an
  already-small leak into an unbounded one that would grow with every saved
  recording and never be collected without this delete. The delete is wrapped
  in its own try/catch with `_log.warning` so a cleanup failure is never
  reported to the user as a failed upload — the upload already succeeded by
  that point. It runs after the local row is written, matching how the rest of
  the codebase deletes only once the database is consistent. The paths that do
  *not* end in a successful upload — a reload on this step, a closed tab, a
  failed upload — leave bytes behind with no handle at all; those are collected
  at the next startup by the 24-hour sweep in
  [/lib/features/recording/data/services/web_audio_sweeper.dart](../../data/services/web_audio_sweeper.dart)
  (ENG-426), described in
  [/lib/core/platform/docs.md](../../../../core/platform/docs.md). The cutoff is
  what keeps that sweep from taking the bytes of someone standing on this step
  right now — but a tab parked here for more than a day is past it.
- **`ConfirmationStep` cancels its own preview-player stream subscriptions
  on dispose (ENG-140 F16).** Its inline `AudioPlayer` preview subscribes to
  `playerStateStream` / `positionStream` / `durationStream`; those handles are
  stored and `cancel()`-ed in `dispose()` before `_player.dispose()`. just_audio
  0.9.42 does not close those streams when the player is disposed, so dropping
  the subscriptions is required to stop their `setState` callbacks from firing
  on an unmounted widget. (This widget owns a short-lived preview player only;
  the long-lived detail-screen player still lives in `RecordingPlayerNotifier`.)
- **The Quick Recording "ready" state is responsive to system text scale,
  not text-clamped (ENG-171).** `recording_step.dart`'s not-recording layout
  must survive a large OS font (`MediaQuery` `textScaler`) without overflowing
  or hiding controls — a user-reported regression where the fixed-size,
  non-wrapping layout broke under enlarged fonts. The stance is responsive
  layout, deliberately *not* a per-screen low text-scale clamp (a low clamp was
  rejected because it hurts low-vision users; only the app-wide *high* ceiling
  in [/lib/main.dart](/lib/main.dart) applies — see
  [/lib/core/theme/docs.md](/lib/core/theme/docs.md)). The mechanism is a few
  reflowing primitives instead of fixed sizes: both the
  fixed-size record-ring stack and the elapsed timer sit in a `FittedBox` that
  scales them down only when space is tight (base size unchanged at 1×). The
  "tap to record" hint is the last child *inside* the centered ready-content
  `Column` rather than a fixed sibling, so Column ordering guarantees it cannot
  overlap the record button under scale. The timer block is shared with the
  active-recording state, so its `FittedBox` benefits both. This is the first
  widget slice of the
  staged app-wide a11y program (ENG-177); regression is pinned by a widget test
  that pumps this state at 1.0×/1.3×/2.0× on a realistic phone viewport via the
  shared `pumpAtTextScale` / `expectNoOverflow` harness in
  [/test/support/text_scale.dart](/test/support/text_scale.dart).
- **The rest of the recording feature is text-scale resilient (ENG-179, Wave 2
  of ENG-177).** Continuing the ENG-171 stance (responsive layout, never a
  per-screen low clamp), the remaining widgets were audited at 1.0×/1.3×/2.0×
  with the shared `pumpAtTextScale` / `expectNoOverflow` harness. Only five
  needed code: `ConfirmationStep` wraps its whole body in a scroll-when-overflow
  shell (`LayoutBuilder` → `SingleChildScrollView` →
  `ConstrainedBox(minHeight: maxHeight)`) so the previously-fixed bottom section
  (title, storyteller picker, description, action buttons) scrolls instead of
  overflowing the column — `IntrinsicHeight` is deliberately avoided because the
  waveform's `LayoutBuilder` cannot report intrinsics; `ActionTile`
  (`recording_quick_actions.dart`) drops its fixed `height: 76` for a
  `ConstrainedBox(minHeight: 76)` + `Column(mainAxisSize: min)` so labels grow
  downward (width stays 80, parent `Wrap` reflows); the header `Row`s of
  `segment_taxonomy_sheet.dart` and `input_device_picker_sheet.dart` wrap their
  title `Text` in `Expanded` to kill a horizontal overflow at scale; and
  `recording_hero_player.dart`'s error box swaps its fixed `height: 64` for a
  `ConstrainedBox(minHeight: 64)` so a long localized error message (the worst
  case is the `fileNotFound` string, longer in pt than en) can grow a second
  line instead of clipping — pinned by tests at both error branches in en + pt.
  The audit intentionally left several targets unchanged after the harness
  proved them safe: the confirmation **waveform `Stack`** is pure graphics (no
  text → `TextScaler` cannot overflow it, so its fixed `height: 100` stays) and
  the `edit_recording_details_sheet.dart` save button does not overflow. Those
  keep a text-scale regression test but no production change.
- **What the confirmation form holds survives the death of the process
  (ENG-518, slice 1) — but leaving the screen still does not.** Title,
  description and storyteller used to live only in `_titleController`,
  `_descriptionController` and `_selectedStoryteller`, so a kill while the
  form was open cost the metadata even though the audio itself had been durable
  on both platforms since ENG-420 and ENG-421. The form was the last fragile
  link in that chain; the field report behind ENG-401 was *"when we tried to do
  the description outside, we lost 2 recordings because of it"*. Now every
  user-driven change schedules a 400 ms-debounced write through
  `ConfirmationDraftStore`
  ([../../data/services/confirmation_draft_store.dart](../../data/services/confirmation_draft_store.dart)),
  keyed by the signed-in person (captured on mount) and `widget.result.filePath`, and `_restoreDraft` reads it back on
  mount. Details that are load-bearing:
  - **The debounce never decides whether the text survives.** `dispose` and
    `didChangeAppLifecycleState(paused | detached)` both flush whatever is
    still queued, so the window is closed at the two moments the process can
    actually end.
  - **A late read never fights the person typing.** `_titleTouched` /
    `_descriptionTouched` are set from the fields' `onChanged` (user input
    only, never a programmatic assignment), and restoration skips any field
    they mark. Restored text lands via `TextEditingValue` with the caret
    collapsed *after* it, not at offset 0.
  - **The storyteller is stored as an id and adopted when the list arrives.**
    `_pendingStorytellerId` is resolved against
    `projectStorytellersNotifierProvider` — once at restore time and again
    from a `ref.listen` in `build`, because the fetch may still be in flight.
    A storyteller deleted between two openings simply never matches and the
    picker opens unselected; the save button stays disabled, which is the
    pre-existing behaviour for "no storyteller chosen".
  - **Cleanup runs on both outcomes.** `_closeDraft` clears the entry and
    latches `_draftClosed`, so the flush in `dispose` cannot resurrect a draft
    whose recording was just saved or discarded. It is called from the native
    save, from `_saveWebDirect`, and from the confirmed branch of `_discard`.
  - **Leaving the screen was slice 2, and it is now done** — see the entry
    below. `_closeDraft` is called from the *discard* branch of `_leave`, never
    from the keep-for-later branch: a parked recording keeps its draft, which
    is the whole point of the two slices being one feature.
  [../recovery_confirm_screen.dart](../recovery_confirm_screen.dart) needed
  **no change at all**: it already passes the same `RecordingResult`, so the
  same person and audio path key the same draft and a crash-recovered recording now opens
  filled in instead of always empty. Any code special to recovery would have
  been a sign the key was wrong.
- **Leaving the confirmation form no longer costs the recording (ENG-518,
  slice 2).** Back and tab-switch used to offer exactly two doors — stay, or
  discard, which deletes the audio. That is how the field team lost two
  recordings: they left to write the description in another app, and the only
  door available deleted the file. There is now a third door, and both exits
  share one dialog, [leave_recording_dialog.dart](leave_recording_dialog.dart):
  `showLeaveRecordingDialog(context, canKeepForLater: ...)` returns a
  `LeaveRecordingChoice?`, with null meaning "stayed". `ConfirmationStep._leave`
  (renamed from `_discard`, wired to both the `PopScope` and the discard button)
  and `_AppShellState._navigateToTab` are its two callers; the audio is deleted
  in one branch of each and nowhere else. Load-bearing details:
  - **The third door only appears when there is somewhere to park the audio.**
    `RecordingResult` now carries a nullable `sessionId`, threaded from
    `RecordingFinalizationService.finalize` (which already had the id) through
    `_stopNative`, and from `InterruptedSessionsNotifier._finishedAudio` on the
    recovery path. `_stopWeb` leaves it null, because the browser creates no
    session row at all — so the browser keeps exactly today's two-door dialog
    and today's copy, which still tells the truth there. Null is an answer, not
    a missing value; a characterization test pins that the browser case is
    never offered a door it cannot honour.
  - **Keeping touches neither the file nor the draft.** It calls
    `InterruptedSessionsNotifier.keepForLater(sessionId)` — see
    [../notifiers/docs.md](../notifiers/docs.md) — and then the host's
    `onKeepForLater`, a new required callback on `ConfirmationStep`. It is
    separate from `onDiscard` because the recovery screen's `onDiscard` deletes
    the session's segments: reusing it to *keep* a recording would delete it.
  - **The copy is a second pair of keys, not an edit of the old one.**
    `recording_leaveTitle`/`recording_leaveMessage` say the audio is kept;
    `recording_discardTitle`/`recording_discardMessage` still say it is about to
    be deleted, and are now the browser's. Rewriting the old pair would have
    made the browser dialog promise something the browser cannot do.
  - **Three buttons at 2.0x on 320dp.** `AlertDialog`'s `OverflowBar` stacks the
    actions on its own; `leave_recording_dialog_text_scale_test.dart` pins it by
    measuring each label's rect against the viewport, because an action bar that
    clips silently reports no overflow exception.
- **`ConfirmationStep` is parameterized for the recovery reuse (ENG-80).**
  Two optional params let the recovery screen host the same widget
  without duplicating the save logic: `onSaved` runs in place of the
  default `go('/home')` after the row is written (recovery uses it to
  mark the session recovered and route to `/recordings`), and
  `showReRecord` hides the "record again" button (recovery has no live
  segments to re-capture). Because the save row is created here, the
  recovery flow must reach this screen — routing straight to the list
  after finalize was the original ENG-80 data-loss bug. See
  [../notifiers/docs.md](../notifiers/docs.md) for the deferred-resolution
  invariant.

Created and maintained by Nori.
