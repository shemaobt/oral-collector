# ADR-0016: A release is a tag the CI makes

- Status: Accepted
- Date: 2026-12-10
- Epic: —
- Related: ENG-3623

## Context

Every push to `main` deployed the web and uploaded to Google Play's closed test and to TestFlight, with the build number read from `pubspec.yaml`. A merge that did not raise that number failed on Google Play («Version code 240 has already been used»), and the build number was a second counter a person had to keep by hand. The owner set the release policy on 2026-12-10.

## Decision

1. The version in `pubspec.yaml` is `X.Y.Z`, with no `+N`. Major: the way a person uses the app changed. Minor: a new capability. Patch: corrections.
2. A test release is the tag `vX.Y.Z-rc.N`, a production release the tag `vX.Y.Z` on the commit of the tested rc, a web-only publish a tag `web-…`. The CI creates every tag; nobody types one, and a tag is never moved or reused.
3. A merge to `main` publishes nothing by itself. A release PR raises the version and rewrites every `fastlane/metadata/*/release_notes.txt`; its merge makes the CI create `rc.1` and send it to the test channel. Only that merge makes `rc.1`, on its own commit, even when `main` has moved on since; its run refuses when an rc of the version already exists or a later commit changed the version. If that run failed before tagging, the fix is re-running it; if it failed after tagging, re-run only its failed jobs. A manual run makes the next rc from `main` after a correction: it refuses when the version has no rc yet, and when `main`'s head is the commit the last rc already holds.
4. The build number comes from the tag and is the same in both stores: `X × 1 000 000 + Y × 10 000 + Z × 100 + N` (`v2.0.0-rc.1` is 2000001). Y, Z and N above 99 are refused.
5. Before a tag is pushed, the CI refuses a build number at or below the higher of what App Store Connect and Google Play already hold. The run that pushes an rc sends that same build to Google Play's closed test and to TestFlight.
6. The stores' «what is new» text, `fastlane/metadata/*/release_notes.txt` for every language there, pt-BR and en-US at least, is written by the agent that prepares the release PR. It draws on the tickets since the last release tag and is written for the person who uses the app, at most 500 characters per language. The owner approves it by merging. A test release sends no notes to either store; the production release sends them (ENG-3626). The technical list is a GitHub Release with generated notes, made with the production tag (ENG-3626).

This supersedes the reasoning that put the build number in `pubspec.yaml`: a version now has several test builds, both stores share one number, and there is no counter left to keep.

## Consequences

- The tag is pushed by the workflow's own token, which starts no other workflow, so the build and upload run in the same workflow run, after the tag job.
- Release runs go one at a time, never cancelled once started: two runs on the same commit would both push the same tag and publish it twice. A run waiting behind another is replaced by a newer one; a replaced release merge is re-run by hand and still makes `rc.1`.
- Re-running an old run never tags old code: a merge's run makes only `rc.1`, and a manual run is refused when `main` has moved past its commit.
- TestFlight has no run of its own: it uploads only the rc the release run tagged (ENG-3624). A failed upload is fixed by re-running only the failed jobs, which tags nothing new.
- Production promotion and the web button come in later tickets. Until then the web publishes only by its manual run.
