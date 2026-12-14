# ADR-0017: Production promotes the tested rc and waits for the owner

- Status: Accepted
- Date: 2026-12-12
- Epic: —
- Related: ENG-3626, ADR-0016

## Context

ADR-0016 made every release a tag the CI creates and left production to a later ticket. The owner set the rule on 2026-12-10: production is one button, it promotes the build that was tested without building again, and in both stores the release then waits for his own go.

## Decision

1. The «Publish to production» workflow takes a test tag `vX.Y.Z-rc.N` and runs in the GitHub environment `production`, in this order: checks, Google Play, App Store, then the tag `vX.Y.Z` on the rc's commit and its GitHub Release, then the web. The tag comes after both stores, so a store that fails never leaves a tag that would block a corrected rc. A `vX.Y.Z` already on the rc's commit therefore means both stores are done: a second run skips each store that already holds the build and finishes what is missing. A `vX.Y.Z` on another commit is refused.
2. No store build is made. Google Play's production track gets the rc's build from the closed test as a draft; the owner starts the rollout. The App Store gets the rc's build submitted for review with manual release; the owner releases it after approval.
3. Google Play promotes only the build its closed test serves now, so an older rc is refused before anything is sent: promote the newest rc, or cut a new one.
4. The notes come from `fastlane/metadata/<language>/release_notes.txt` at the rc's commit, one folder per language named by its App Store code; the step that sends to Google Play maps a code where the stores differ. The App Store's languages are read from App Store Connect before the tag, never written in the repository, and one without notes stops the run. A Google Play language without notes is named in the run's summary, not refused.
5. Every CI file the button runs comes from the workflow's own commit, never from the rc's commit, so a change to the CI's scripts never holds back an rc. A change to a workflow file does: GitHub refuses the workflow's token a tag on a commit whose `.github/workflows/` differs from `main`'s, so while `vX.Y.Z` or a `web-…` tag is still to be put on the rc's commit, the checks refuse such an rc before either store, and a new one is cut from `main`.
6. The web is published from the rc's commit by the web workflow, and the tag gets a GitHub Release with generated notes.

## Consequences

- The workflow refuses to run from any branch but `main`, and the `production` environment, once the owner sets a required reviewer and limits it to `main`, holds every run for approval. The store keys stay repository secrets, because `release.yml` uses them too, so a workflow on another branch could still read them.
- A second run skips the web when a `web-…` tag already points at the rc's commit, so it never rolls the web back over a newer publish.
- The run works only with fastlane on the runner, so its store jobs pin `ubuntu-24.04`.
- The checks compare with `main` as it is when they run. If a workflow file changes on `main` between the checks and a tag, that tag step fails after the stores, and the owner tags by hand.
- The button's first real run is the first time these store commands meet the stores; it is watched step by step.
