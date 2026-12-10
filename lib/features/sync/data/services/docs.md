# Noridoc: Sync Data Services

Path: @/lib/features/sync/data/services

### Overview

- The mechanics of getting pending recordings off the device: the upload
  transport, the Android foreground service that keeps uploads alive while
  the app is minimized, the iOS Live Activity, and the coordinator that
  pauses uploads while a recording is in progress.
- The presentation layer ([/lib/features/sync/presentation/notifiers/sync_notifier.dart](../../presentation/notifiers/sync_notifier.dart))
  orchestrates these services and owns sync UI state; this folder owns the
  side effects (network, notifications, OS process lifecycle).
- Android keeps uploads running in the background via a foreground service;
  iOS relies on `background_downloader`. Both resume from the saved GCS
  offset on the next launch, so a swipe-away is safe.

### How it fits into the larger codebase

- Pending work comes from the recording feature: services here read
  `localRecordingRepositoryProvider`
  ([/lib/features/recording/data/repositories/local_recording_repository.dart](../../../recording/data/repositories/local_recording_repository.dart))
  to enumerate `getPendingUploadsOf` and to flip rows
  `uploading` / `uploaded` / `failed`. The actual queue walk lives in the
  `SyncEngine` ([/lib/features/sync/domain/repositories/sync_engine.dart](../../domain/repositories/sync_engine.dart)),
  which drains that list **in the order the repository returns it** —
  `createdAt ASC, id ASC` (FIFO by enqueue time, ENG-122). The engine adds no
  ordering of its own, so the upload order is whatever the repository query
  defines; see
  [/lib/features/recording/data/repositories/docs.md](../../../recording/data/repositories/docs.md).
  The engine does, however, apply its own **eligibility filter** over that
  list — it skips rows past the retry ceiling, rows inside their (jittered)
  backoff window, and rows already in `uploading` — so not every returned row
  is dispatched on a given pass; see
  [/lib/features/sync/docs.md](../../docs.md).
- `UploadForegroundService` shares the single Android foreground service
  with recording. It does not call the plugin directly for lifecycle; it
  goes through [/lib/core/platform/foreground_service_arbiter.dart](../../../../core/platform/foreground_service_arbiter.dart)
  as owner `upload`. The recording side is the other owner via
  [/lib/features/recording/data/services/recording_foreground_service.dart](../../../recording/data/services/recording_foreground_service.dart).
- `BackgroundUploadCoordinator` listens to the recording session state
  ([/lib/features/recording/presentation/notifiers/recording_session_notifier.dart](../../../recording/presentation/notifiers/recording_session_notifier.dart))
  and, when a recording starts, cancels in-flight downloads and releases the
  upload foreground service; when recording ends it resumes downloads and
  re-triggers `SyncNotifier.processQueue`.
- `providers.dart` ([../providers.dart](../providers.dart)) exposes
  `uploadForegroundServiceProvider`, `uploadDownloaderProvider`, and
  `syncEngineProvider` consumed by the notifier and coordinator.
- Diagnostics from the upload transport now flow through the app's logging facade
  (named `package:logging` loggers) rather than ad-hoc console prints; severe
  records reach the `ErrorReporter`. See
  [/lib/core/observability/docs.md](../../../../core/observability/docs.md).

### Core Implementation

- `unownedPendingClaimProvider` (ENG-3299) gives every pending item with no
  owner to whoever is signed in, at the app's opening and at each sign-in: a
  recording not on the server (`userId`), any recording session (`userId`), a
  storyteller not yet sent (`createdByUserId`) and a pending edit
  (`metadataEditedByUserId`). Each kind's `claimUnowned` writes only rows whose
  owner is `null`, so an owned item never changes hands, and a recording the
  server holds (`uploaded` / `verified`) keeps its author. Nobody signed in
  writes nothing. `main.dart` keeps it alive with `listenManual` and reports a
  failed claim.
- The same step then hands the signed-in person's `failed_exhausted`
  recordings back to the queue with a fresh retry budget (ENG-3301). Before
  ENG-3300 a pass with nobody, or somebody else, signed in parked pending
  recordings there, and the app stores no cause that tells those apart. It
  runs once per sign-in or opening, never per pass, so a recording that
  spends its budget again stays parked until the next sign-in. Refusals with
  a known cause (`failed_conflict`, `failed_refused_*`, `failed_description`)
  are left alone: resending would be refused the same way.
- `UploadForegroundService.start` calls `FlutterForegroundTask.init` before
  every start because recording and upload use different notification
  channels (`upload_foreground` vs `recording_foreground`); the active
  channel must be re-configured per start since the two features share one
  service. `start` maps to `arbiter.takeOver(owner: upload, ...)`, `stop`
  maps to `arbiter.release(owner: upload, ...)`, and `updateProgress` is
  guarded by `arbiter.isOwner(upload)` so progress text only writes to the
  notification while upload owns it. The l10n title resolver runs only after
  the Android platform guard.
- `UploadProgressVisualizer` pushes per-recording progress onto the
  foreground-service notification via `updateProgress` (Android) and onto
  the iOS Live Activity. Because `updateProgress` is owner-gated, a progress
  tick that lands after recording has taken over the service is silently
  dropped instead of overwriting the recording notification.
- `BackgroundUploadCoordinator._suspendForRecording` cancels downloads then
  calls `uploadForegroundService.stop()`. Since that stop is owner-aware via
  the arbiter, it is safe in any ordering relative to recording taking over:
  if recording already owns the service, the upload release no-ops rather
  than killing the recording notification.
- `SyncNotifier.processQueue` does nothing while a recording is in course or
  paused: a minimised recording can reach the list, whose refresh would
  otherwise take the recording's foreground service and then stop it
  (ENG-3123). The coordinator's resume runs the queue once recording ends.
- The transport itself (`resumable_upload_service.dart`,
  `upload_downloader.dart`) validates CRC32C and resumes from the saved GCS
  offset; the foreground service / Live Activity are lifecycle and UI
  concerns layered on top of it. The client-side CRC32C is computed **off the
  UI isolate** through the shared helper in
  [/lib/core/util/docs.md](../../../../core/util/docs.md) (a background isolate
  on native, a cooperative chunked yield on web) — for the path upload the
  whole file is read and hashed inside the isolate from its path, so multi-MB
  bytes are not copied across the boundary. This is the app's first
  background-isolate usage; see ADR-0004. (The legacy web resumable path is the
  exception — it still folds the CRC per upload chunk on the UI isolate,
  interleaved with the chunk uploads.) The CRC is still checked against the
  GCS `x-goog-hash` after the PUT, and the validate-scheme → PUT ordering is
  unchanged.
- The server returns the GCS target out-of-band (`upload_url` for single-PUT,
  `session_uri` for resumable), so the transport re-checks its scheme at the
  server→app boundary before any PUT, using the `isHttpsUrl` predicate from
  [/lib/core/config/url_policy.dart](../../../../core/config/url_policy.dart).
  This is the only place the presigned URL is scheme-validated — it never flows
  through `AuthenticatedClient.baseUrl`. See "Things to Know".

### Things to Know

- **One foreground service, two owners, two service ids.** The plugin allows
  a single foreground service; recording (`serviceId 1002`, `microphone`)
  and upload (`serviceId 1003`, `dataSync`) hand it back and forth through
  the arbiter. The native service is declared once with both types in
  [/android/app/src/main/AndroidManifest.xml](../../../../../android/app/src/main/AndroidManifest.xml).
- **`stopWithTask=true`.** A swipe-away ends the service while the queue is
  mid-upload; this is intentional because the queue resumes from the saved
  offset on next launch. Do not assume the notification implies an
  uninterruptible upload.
- **Notification lifetime is a reentrancy hazard at the caller.** The upload
  FGS is started/stopped around the engine call inside
  `SyncNotifier._runQueue`. `processQueue` holds a shared `_isProcessing`
  upload guard — also taken by `syncOne` — so the two upload entry points are
  mutually exclusive
  ([/lib/features/sync/presentation/notifiers/sync_notifier.dart](../../presentation/notifiers/sync_notifier.dart)).
  Without that guard a second concurrent `processQueue` (e.g. app resume →
  recordings-list refresh → `processQueue`) short-circuited on the engine's
  own guard but still ran its `finally`, stopping the foreground service
  while the first upload kept running — the notification vanished mid-upload.
  The same guard now also blocks a `syncOne` (e.g. reset-and-retry) from
  starting underneath an active queue, so the FGS is never stopped out from
  under an in-flight upload.

- **A non-https presigned URL fails closed, it does not crash the upload.**
  Both single-PUT paths reject the server's `upload_url` by returning
  `ResumableUploadResult(success: false)` (so the queue marks the row failed
  and retries later), and `_requestResumableSession` rejects a non-https
  `session_uri` by logging and returning `null`, which surfaces as a failed
  session to its callers. This is the transport half of the app-wide
  no-cleartext-PUT invariant whose policy and rationale live in
  [/lib/core/network/docs.md](../../../../core/network/docs.md); the
  config/contract half throws instead.

- **A transfer that lost the connection says so (ENG-3380).** The uploaders
  set `UploadResult.lostConnection` when no answer came back (socket, client
  or timeout error; `TaskConnectionException` on iOS), and the service
  carries it out as `ResumableUploadResult.failedForNetwork`; the engine then
  stores the stop cause `noNetwork`. A 403 from the app's server on the
  upload address or session throws `UploadAddressRefused` (stored as
  «the project refused», still retried); a 403 from the storage itself is a
  plain failed transfer. `_requestResumableSession` returns `null` only for a
  malformed answer and lets transport errors through, so the engine's
  `guard()` classifies them; the retry decision is the same either way.

- **A malformed upload-response body now also fails closed instead of crashing
  (ENG-153).** The transport reads the server's `upload_url` / `session_uri` /
  `content_type` through `decodeObject` + the `safe_read` leaf readers
  ([/lib/core/network/response_decoder.dart](../../../../core/network/response_decoder.dart),
  [/lib/core/serialization/safe_read.dart](../../../../core/serialization/safe_read.dart))
  rather than a raw `jsonDecode(...) as Map` / `as String`. A bad payload used to
  throw `TypeError` (an `Error`), which escaped the transport's `on Exception`
  arms and stranded the recording mid-upload; it now throws a catchable
  `ParseException`, so the existing `on Exception` handlers degrade gracefully
  (a failed `_requestResumableSession` returns `null`; the queue marks the row
  failed and retries). No catch block was changed — see the Error-vs-Exception
  invariant in [/lib/core/network/docs.md](../../../../core/network/docs.md).

Created and maintained by Nori.
