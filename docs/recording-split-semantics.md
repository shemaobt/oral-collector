# Recording Split Semantics

## What counts as a split

Only a save **with cut points**. The trim editor also saves edits that just change the volume, and `TrimEditDecision.mode` calls those `boostOnly`. Nothing is divided there, so nothing in this document applies to them: no child rows, no parent disposition, no lineage.

On native, a `boostOnly` save goes through `RecordingBoostPersister` instead (`lib/features/recording/data/services/recording_boost_persister.dart`). It keeps the recording — same local id, same `serverId` — points it at the re-encoded audio, archives the file it replaced, and puts the row back in the upload queue so the new audio overwrites the recording the server already has. The blob path the server signs is derived from the recording id, so re-running upload-url → PUT → confirm-upload against an existing `serverId` replaces the audio in place. Because the row is the same row, this path has nothing to retire on the server and never calls `deleteRecording`.

Until ENG-402 a `boostOnly` save was persisted as a one-segment split: the original was deleted locally and, best-effort, remotely, and a new recording took its place. The remote delete fails silently — always, when the edit is made offline — so the server was left holding both, and the project's count and total duration doubled for that story. Gain **plus** cut points is a split, and goes through the table below, unless a stretch was excluded and the team picked one of the two joining options (next section).

A `boostOnly` save also changes the audio's duration and size, which the server verifies the uploaded blob against. Those two facts travel as one unit in the metadata outbox (`PendingMetadataField.audio`, ENG-403), and the outbox drains ahead of the uploads in the same `processQueue` pass — so the server has the new figures before the new bytes arrive, including when the edit was made offline.

The web save path (`_saveServerSide`) is unchanged: it asks the server to split, and the server marks the original `ARCHIVED_AFTER_SPLIT`, which every project count already excludes. The double count was native-only.

## Joining the kept parts instead of splitting (ENG-1187)

On native, a save with at least one excluded stretch asks the team to choose: **keep the segments separate** (the split this document describes, unchanged), **save as a new recording**, or **remove the stretch**. A save with cut points and nothing excluded, and a gain-only save, ask nothing and behave as above. The web never offers the choice and keeps the server split.

A stretch excluded with «Excluir trecho» (two handles around the playhead, ENG-1553) counts as an excluded stretch even though it adds no split mark: a save with only such a range gives the same three-option choice. The kept parts are the non-excluded segments minus every excluded range, and a kept part cut from a segment keeps that segment's per-segment classification when the segments are kept separate. «Restore all» clears the ranges with the excluded segments; clearing the split marks leaves the ranges, because they never were split marks. Confirming a range snaps each of its edges to the start, the end, any split mark and any earlier range edge within 250 ms (ENG-66's floor), so no kept part is shorter than that floor whatever the screen sent; the handles snap the same way while dragging, and a split mark within 250 ms of a range edge is held off like one too close to another mark. The web has no such range.

Both joining options produce one file from one ffmpeg re-encode over the kept ranges of the source, in order (`atrim` + `concat`, AAC at the source's bit rate (below), the gain inside the same pass). Pieces cut with `-c copy` are never concatenated: AAC frames click at the seams. Duration is the sum of the kept ranges, and the joined file is measured against it: a file with no audio, or one shorter than the kept ranges (a range past the real end of the recording), is refused and nothing is saved. Size is the output file's length.

Every file the app encodes — a finished recording, a join, a louder recording, a re-encoded part — is AAC at 3.5 bits per sample per channel of its source, never above 128k: 56k for the app's own 16 kHz mono, 128k for 44.1 kHz. An edit keeps its source's sampling rate and channels; a finished recording, and an imported WAV, are 16 kHz mono. A higher rate lets ffmpeg's AAC encoder write frames above the format's 768 bytes per channel, which the iPhone's decoder refuses: playback goes silent midway (ENG-3660). An edit that encodes reads the source's rate and channels first, and fails with nothing written when it cannot; a plain cut (`-c copy`) encodes nothing and does not read them.

| | Remove the stretch | Save as a new recording |
|---|---|---|
| Persister | `RecordingBoostPersister`, as for gain only | `RecordingSaveAsNewPersister` |
| Recording | same row: same id, title, `serverId`, classification and metadata; new audio, duration and size | one new row, inserted through the split's child insert, so every field follows the table below with N=1, except the title (below) and the lineage, which stays unset: it is not a part |
| Title | unchanged | `{original} (2)`, or the next free number among the project's local recordings (same exact-match rule as `isTitleTaken`) |
| Classification | unchanged | the original's; per-segment overrides set in the editor do not apply to a join |
| Format | unchanged when the server has the recording, because the server confirms the upload against the blob its format names; the joined file's (`m4a`) when it was never uploaded | the joined file's (`m4a`) |
| Original | its audio is replaced | untouched: row, file and server copy |
| Metadata outbox | owes `audio` (duration and size) when the recording has a `serverId`, then the audio re-uploads in place | nothing owed; the new row uploads as a new recording (`uploadStatus='local'`) |
| Trash | the previous audio goes to `RecordingTrash`, with the same sidecar as every trim save, and is kept 24 h from the moment it was trashed; failing to trash it does not undo the save | nothing trashed |
| Server | no new recording, no delete | no delete |

## Field propagation

When a recording is split into N child segments, every field on the child rows comes from one of three sources: **inherited from parent**, **segment-specific**, or **reset to default**. This document is the single source of truth for that mapping.

Two implementations write child rows independently — the Flutter client (`_saveSplitLocally` → `LocalRecordingRepository.splitRecordingReplacingParent`, native mobile) and the backend (`persist_split_segments` in `tripod-api`, web). Both implementations must follow this table. Both test suites assert against it.

## Field propagation table

| Field (client / server name) | Behavior | Source |
|---|---|---|
| `id` | new value per child | UUID generated for the child |
| `projectId` / `project_id` | inherit | parent.projectId |
| `genreId` / `genre_id` | segment override OR inherit | spec.genreId (if non-empty) else parent.genreId |
| `subcategoryId` / `subcategory_id` | segment override OR inherit | spec.subcategoryId (if non-empty). Else, on the client, none when the spec names a genre, and parent.subcategoryId when it does not (ENG-3553); the server still inherits (ENG-3570) |
| `registerId` / `register_id` | segment override OR inherit | spec.registerId (if non-empty) else parent.registerId |
| `secondaryGenreId` / `secondary_genre_id` | **inherit** | parent.secondaryGenreId |
| `secondarySubcategoryId` / `secondary_subcategory_id` | **inherit** | parent.secondarySubcategoryId |
| `secondaryRegisterId` / `secondary_register_id` | **inherit** | parent.secondaryRegisterId |
| `storytellerId` / `storyteller_id` | **inherit** | parent.storytellerId |
| `userId` / `user_id` | **inherit** | parent.userId |
| `description` | **inherit** | parent.description |
| `title` | inherited from parent | the original's title, whatever N (ENG-2984 on the server, ENG-3189 on the client) |
| `durationSeconds` / `duration_seconds` | segment-specific | end - start (from ffmpeg) |
| `fileSizeBytes` / `file_size_bytes` | segment-specific | size of the cut file |
| `format` | inherit | parent.format (typically `m4a`) |
| `localFilePath` (client) | segment-specific | new file path produced by ffmpeg |
| `gcs_url` (server) | segment-specific | new GCS blob URL of the cut |
| `uploadStatus` / `upload_status` | reset | `'local'` on client (child not uploaded yet); `VERIFIED` on server (child already in GCS) |
| `serverId` (client) | reset | `null` |
| `gcsUrl` (client) | reset | `null` |
| `md5Hash` (client) | reset | `null` |
| `uploadedBytes` (client) | reset | `0` |
| `resumableSessionUri` (client) | reset | `null` |
| `cleaning_status` / `cleaningStatus` | **reset** | `'none'` / `CleaningStatus.NONE` — split children must be re-cleaned |
| `cleaning_error` (server) | reset | `null` |
| `splitting_status` (server-only column) | reset | `SplittingStatus.NONE` (children are not themselves being split). The client schema has no equivalent column. |
| `splitFromId` / `split_from_id` | lineage | `parent.id` on server; on client the parent's `serverId`, else its local id; the pieces of a part whose send was never confirmed name that part's own origin while its removal is owed, so it keeps waiting for them (ENG-4269). It may name a recording the server no longer has, or never had: the client deletes the parent. The create request sends it, which keeps the part out of the server's one-title-per-project rule (ENG-3117) |
| `splitIndex` / `split_index` | lineage | `k` (zero-based index), on both |
| `splitSegmentCount` / `split_segment_count` | lineage | `N` (total kept segments), on both |
| `recordedAt` / `recorded_at` | inherit | parent.recordedAt |
| `retryCount` (client) | reset | `0` |
| `lastRetryAt` (client) | reset | `null` |
| `reviewFlagsJson` (client-only column) | reset | `'[]'` — a child is a new local recording, so it starts owing nothing; the server has not evaluated it yet |
| `uploaded_at` (server) | new value | `datetime.now(UTC)` — server already has the file in GCS |
| `createdAt` / `created_at` | new value | "now" |
| `updated_at` (server) | new value | "now" |

## Parent disposition after split

This is intentionally different between the two implementations:

- **Client (native)**: parent row is **deleted** from the local Drift DB; the server is asked to delete its copy, and the request is repeated until it is settled (ENG-4264). The transaction also writes the removal the phone owes (`owed_removals`: the parent's server id and who divided). It waits while any row on the phone that names the original in `splitFromId` is not sent, so a stopped part holds it and a part the person deletes does not (ENG-4269). It is asked at the end of the pass that sends the last part and again at every pass of the sending queue, on any connection, until the server accepts it, no longer has the recording, or refuses the person (403); no connection, a timeout, an ended session or a server error keeps it. Only the person who divided runs it, and meanwhile their recordings list and Home on that phone leave the original out; the web and other devices still show it.
- **Server (web)**: parent row is **kept** and marked `splitting_status = ARCHIVED_AFTER_SPLIT`.

This asymmetry pre-dates ENG-64 and is **not part of the contract this doc defines**. If you want to revisit it, file a separate ticket.

## Why this document exists

[ENG-64](https://linear.app/shema-obt/issue/ENG-64) reported silent data loss: the trim/split editor was wiping `description`, `storyteller_id`, `secondary_*`, and `user_id` from child recordings. Investigation found two parallel implementations of the split — one on the phone (`_saveSplitLocally`) and one on the server (`persist_split_segments`) — and both had been written omitting the same set of fields. The fix added the missing field propagation to both implementations and locked the contract behind this doc plus parallel unit tests.

If you change the propagation rules, update this table **and** both test files (`local_recording_repository_split_test.dart` and `test_oc_split_metadata.py`) in the same change.

## Cache hydration (server → local)

A second flavor of the same anti-pattern lived in the detail screen's "download for trim" code path. When the user opened a server-only recording and tapped Edit, `_ensureLocalFile()` downloaded the audio and hand-built a `LocalRecordingsCompanion` for the insert, omitting `description`, `storytellerId`, `userId`, `secondaryGenreId/SubcategoryId/RegisterId`, and the `splitFromId/splitIndex/splitSegmentCount` lineage. The `localRecordingStreamProvider` listener in the same screen would then re-render the recording with those fields as `null`. The user perceived this as "I tapped Edit, didn't change anything, and the description disappeared."

The contract is the same as the split table above: **every recording-level metadata field on the in-memory `LocalRecording` must reach the persisted row**. The canonical write site is now `LocalRecordingRepository.cacheDownloadedAudio(recording: …, localFilePath: …)`. It uses Drift's generated `toCompanion(false)` so the column list is always exhaustive — adding a new column to the `LocalRecordings` schema cannot silently divorce cache writes from the contract.

For rows already corrupted on a device before this fix landed, the detail screen heals them on the next online refresh via `buildHealMetadataCompanion(local, server)`. The bug omitted `userId` along with the user-content fields, so a local row with `userId IS NULL` paired with a server row that has one is the marker of corruption. When that marker is present, every user-content field on the row is rehydrated from the server. When it is absent, no user-content field is touched — so an intentionally cleared description (`''`) or a removed storyteller (`null`) survives a refresh instead of getting resurrected.

If you add a new `nullable` metadata column to `LocalRecordings`:

1. Make sure `serverRecordingToLocal` carries it from the server DTO.
2. Make sure `splitRecordingReplacingParent` propagates it from parent to children — the propagation lives in its `_insertSplitChildren` core (and update the table above).
3. Make sure `buildHealMetadataCompanion` heals it when the server has a value and the local row is empty.
4. Add the column to the cache tests in `local_recording_repository_cache_download_test.dart` and the heal tests in `recording_heal_companion_test.dart`.

## Collision invariant: the secondary triple ≠ the primary triple

The server enforces that a secondary classification is not a duplicate of the primary one. The unit of comparison is the **whole triple** `(register, genre, subcategory)`, not the individual fields (ENG-72): `(Formal, Narrative, Myth)` + `(Formal, Narrative, Legend)` is a legitimate pair and must stay expressible. Only an identical triple collides. A secondary that is entirely unset never collides, even against an equally unset primary — and "unset" means `null` **or** `''`, because Drift rows use both.

The single source of truth is `secondaryEqualsPrimary(...)` in [/lib/features/recording/domain/entities/classification.dart](../lib/features/recording/domain/entities/classification.dart). Every surface below calls it rather than re-deriving the comparison.

The client mirrors the invariant locally so we never POST/PATCH a body the server would reject with a 422. It does so by **prevention**: the pickers never offer the option that would complete an identical triple, so the invalid state is unreachable and there is no inline error to show.

Enforcement points on the client:

- `SecondClassificationFields` («Outra classificação») hides, in each of its three pickers, the primary's value for that field, and only when the other two fields already match the primary.
- The «Outra classificação» window also holds «Salvar» off for a colliding triple.
- `SegmentTaxonomySheet` (trim editor's per-segment override picker) receives the parent's primary *and* secondary triples and hides options the same way, comparing the segment's **effective** triple (override falling back to the parent's value) against the parent's secondary triple. Its "Inherit" option is withheld when the value it would apply is the hidden one. Save is never disabled.
- `TrimEditorScreen` refuses to open at all for a parent that already violates the invariant, showing a "primary and secondary are the same" message. Such a parent cannot be split under any selection — every child inherits the colliding triple — and the export runs *before* the persist, so opening the editor would cost a full FFmpeg export before the failure surfaced.
- `LocalRecordingRepository.splitRecordingReplacingParent` throws `SegmentClassificationCollisionException` when a child's effective primary triple would equal the secondary triple it inherits from the parent. This is defense in depth — reaching it means a UI path slipped past prevention and the regression should be fixed at the UI layer.
- `RecordingDetailScreen` says it in «Falta», with the button that removes the secondary, when a row already on the device violates the invariant (rows persisted before this enforcement landed). The user resolves manually; the client never auto-strips data the user once entered.

## Upload trigger after split (client)

The upload pipeline is pull-based: `SyncNotifier.processQueue` reads `getPendingUploadsOf()` via `.get()`, not `.watch()`, so inserting rows with `uploadStatus='local'` does not by itself wake the sync engine. Every call site that creates local recordings is responsible for kicking the queue explicitly afterwards (`unawaited(syncNotifier.processQueue())`) — see `save_recording_notifier.dart`, `file_import_screen.dart`, and the trim editor.

A `boostOnly` save is in the same position and kicks the queue the same way, from `RecordingBoostPersister` — its row goes back to `uploadStatus='local'` rather than being inserted, but the queue is just as pull-based about it.

For the trim/split path, that kick is wired through `RecordingSplitPersister` (`lib/features/recording/data/services/recording_split_persister.dart`). The persister is the single place that owns the post-FFmpeg pipeline: stop sending the parent (`SyncEngine.stopUpload`, which remembers a create still on the wire so that a later pass undoes it) → (write children + delete parent locally, in one Drift transaction) → trash the parent's audio (a failure is logged and the rest still runs) → trigger the queue, which sends the children and then asks the server to remove the parent. The child-insert and the local parent-delete are atomic via `LocalRecordingRepository.splitRecordingReplacingParent`, so a crash mid-split can never leave orphaned children beside a surviving parent (ENG-125). The parent's audio is trashed **after** the transaction commits (and outside it): a file move can't be rolled back, so running it post-commit means a split failure never moves the audio out from under a surviving parent row. If you add another way to create recordings, make sure it also triggers the queue, otherwise the new rows will sit unprocessed until the next connectivity transition.
