# Noridoc: Home Notifiers

Path: @/lib/features/home/presentation/notifiers

### Overview

- `HomeNotifier` (`home_notifier.dart`) owns the
  two numbers on its stats card: the recordings total and the
  unclassified count. `HomeState` (`home_state.dart`) is its immutable state.
- The home total is deliberately built as **two non-overlapping addends** —
  what the server already has, plus what only this device has — after an
  earlier formula that summed two overlapping local sets produced a
  different total on every device holding the identical recording list
  (ENG-355). That invariant is the reason this notifier exists as a
  standalone class rather than inline `Stats` math in the screen.

- «Gêneros» is the sum of its rows (ENG-3614). `HomeState.unsentSecondsByGenre`
  (`getLocalOnlySecondsByGenre`, grouped by `genreId`, same predicate as the
  device addend) is added to each genre's server hours, and «Não classificado»
  is the last row when above zero. A recording with a genre and no register
  belongs to its genre here, as on the server. Hours under a genre the project
  no longer lists are in the total and in no row.

- `HomeState.incompleteCount` feeds «Falta fazer»'s row «sem ficha completa»:
  the device's rows not yet on the server that are unclassified or carry a
  review flag (`countLocalNeedingDetails`, each row once), plus the server's
  *distinct* `ProjectStats.recordingsWithReviewFlags`. The two cannot overlap
  for the same reason as the total: one side is rows the server lacks, the
  other rows it has. The server part arrives through `projectStatsProvider`;
  with no answer yet (or offline) it reads 0 and the notifier recomputes when
  it lands.
- `HomeState.notSentIds` feeds the row «não enviou»: the device's rows of the
  project whose sending stopped for good (`getStoppedUploadIds`: the terminal
  `failed_*` statuses and the refusals; `failed`, still queued, does not
  count). Device-only, so it reads at once offline and stays empty on web.
- `HomeState.notFinishedCount` feeds the web's row «não terminou de enviar»:
  the length of `stoppedWebSendsProvider`, the same list as «Precisa de
  você» on Gravações, followed live. It stays 0 off the web.
- Every device-side number above counts only the signed-in person's rows
  (`userId`); what the server holds counts for everyone. The notifier
  reloads when the signed-in person changes, and reads 0 with nobody signed in.
- `latestRecordingsProvider` feeds «Últimas gravações»: the device's rows at
  once, the server's page merged on top, per project (ADR-0004). Another
  person's unsent rows never show (`entityShownTo`, ENG-3308).

### How it fits into the larger codebase

- Reads the active project from
  [/lib/features/project/presentation/notifiers/project_notifier.dart](../../../project/presentation/notifiers/project_notifier.dart)
  and server-side genre aggregates from
  [/lib/features/project/presentation/notifiers/stats_notifier.dart](../../../project/presentation/notifiers/stats_notifier.dart)
  (`genreStats`, keyed by genre id, `kUnclassifiedGenreId` for the
  unclassified bucket).
- Reads the device-only addend from
  [/lib/features/recording/data/repositories/local_recording_repository.dart](../../../recording/data/repositories/local_recording_repository.dart)'s
  `getLocalOnlyStats` and `getLocalUnclassifiedStats`, via
  [/lib/features/recording/data/providers.dart](../../../recording/data/providers.dart).
- Consumed by
  [../home_screen.dart](../home_screen.dart), which drives *when* the
  notifier recomputes (see Core Implementation); the notifier itself listens
  to the sync round, the active project and the signed-in person.
- `getLocalOnlyStats`'s `uploadStatus NOT IN ('uploaded', 'verified')`
  predicate is the same status vocabulary the sync feature owns; see
  [/lib/features/sync/docs.md](../../../sync/docs.md) for what each
  `uploadStatus` value means and why some terminal statuses (`failed_conflict`,
  `failed_description`, `failed_exhausted`, `failed_missing_file`) are
  included here on purpose.

### Core Implementation

- `refreshAll()` reloads both addends from Drift on a device. On the web
  (`isWebPlatformProvider`) it counts only the sendings begun and skips the
  other repository calls: the local addends stay `0`, so on web the total is
  purely the server's genre stats. Then it recomputes. It runs on pull-
  to-refresh and whenever the active project id changes
  ([../home_screen.dart](../home_screen.dart)).
- `computeTotals()` recomputes from the notifier's cached local fields plus
  whatever `statsNotifierProvider.genreStats` currently holds, **without**
  re-querying Drift. The screen calls it on every `genreStats` change
  (`ref.listen(statsNotifierProvider.select((s) => s.genreStats), ...)`), so
  a server-side stats refresh updates the card without a local re-query, and
  a local-only change (a new local recording, an upload finishing) requires
  `refreshAll()` to pick up the new device-only count.
- The formula: `totalRecordings = getLocalOnlyStats(projectId, userId).count + Σ
  genreStats[*].recordingCount`, `totalDuration` mirrors it on
  `durationSeconds`. `unclassifiedCount` is computed separately —
  `getLocalUnclassifiedStats(projectId, userId).count + genreStats[kUnclassifiedGenreId].recordingCount`
  — and is not part of the total formula; it powers a distinct badge that can
  overlap with the device-only addend (an unclassified local recording is
  counted in both numbers, which is correct — they answer different
  questions).

### Things to Know

- **The device addend must be a single query whose predicate partitions the
  local rows with no overlap (ENG-355).** The prior formula
  added the upload queue's length to `getLocalUnclassifiedStats().count`: a `local`,
  unclassified recording matched both queries and was counted twice, while a
  *classified* recording parked in a terminal `failed_*` state matched
  neither and vanished from the total. Both queries were legitimate on their
  own — `getPendingUploadsOf` answers "what's queued", `getLocalUnclassifiedStats`
  answers "what's unclassified" — but neither answers "what does only this
  device have", and summing two answers to different questions is what
  produced the bug. `getLocalOnlyStats`'s predicate (`uploadStatus NOT IN
  ('uploaded', 'verified')`) is chosen specifically so it is impossible for a
  local row to fall outside it or be double-counted within it. Do not
  reintroduce a sum of thematic subsets here even if a new terminal status is
  added later — extend or replace this single query instead.
- **A `failed_conflict` / `failed_description` / `failed_exhausted` /
  `failed_missing_file` row counts in the home total, on purpose.** These are
  all "the device has it, the server does not" — exactly what the total is
  supposed to answer — and the recordings list already surfaces them under
  its pending filter for the same reason (see
  [/lib/features/sync/docs.md](../../../sync/docs.md)). This is a deliberate
  semantics decision made alongside the ENG-355 fix, not an incidental side
  effect of the new query's predicate.
- **The unclassified count and the total's device addend are allowed to
  overlap.** They are two separate numbers answering two separate questions
  ("how many recordings total" vs "how many need classification"), unlike
  the two addends *within* the total, which must not overlap.

Created and maintained by Nori.
