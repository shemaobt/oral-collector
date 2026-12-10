# ADR-0015: A screen is reviewed beside its board

- Status: Accepted
- Date: 2026-12-08
- Epic: —
- Related: ENG-3249, ADR-0012, ADR-0014

## Context

A widget test can pass while a screen looks nothing like its approved board, and tests that pin sizes and words break on every redraw. On 2026-11-26 the owner set how screen work is judged and what it is tested for.

## Decision

A screen is judged by looking at it, and tests are kept for what must not break unseen.

1. A screen change is reviewed by running the app on the phone simulator and in a browser, beside the approved board, light and dark. Neither run is a release build, which only talks to production.
2. Sizes, gaps, colours, order, words, signs, motion, screen-reader labels, text scale and right-to-left are review lines, not tests. A broken flow fails the review.
3. Tests are written only for:
   - data: a recording, its file, its upload, a delete, the local database;
   - state and lifecycle: the recording session, sync, the active project, navigation guards;
   - auth and sessions;
   - a route that must not exist in a release build.
4. A ticket that replaces a flow removes that flow's tests in the same pull request.

## Consequences

- A redraw does not carry a trail of tests about its look.
- A change of look is caught only by the review, so the review needs a running app and the board.
- Running the app for a review must not touch production; `AGENTS.md` says how.
