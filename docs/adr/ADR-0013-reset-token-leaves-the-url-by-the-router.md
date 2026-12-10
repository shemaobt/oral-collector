# ADR-0013: The reset token leaves the web address through the router

- Status: Accepted
- Date: 2026-11-29
- Related: ENG-3082, ENG-133, ADR-0005

## Context

ADR-0005 decided that the password-reset token is scrubbed from the web address, and did it with one `history.replaceState` when the reset screen opened. On the profile web build that never held: the router reports its own location after the first frame, and its location still carried `?token=`, so the token came back into the address bar and stayed in the browser's history. Moving the router with a plain `go` cleans the address bar but pushes a new history entry, so Back shows the token again.

## Decision

The reset screen keeps the token it was opened with, then moves the router to `/reset-password` inside `Router.neglect`. The router reports that move as a replacement of the current history entry, so no entry with the token remains. Nothing writes to the browser's history behind the router's back. This replaces the mechanism ADR-0005 names for the scrub; the scrub itself stands.

## Consequences

- The address bar reads `/reset-password` once the form shows, and Back and Forward never show the token.
- A browser refresh after the scrub opens the dead-link state, because the token is no longer in the address. Opening the e-mail link again works.
- A widget test can hold the router to it: the router's location carries no token, and every route report it sends is a replacement.
- The token still reaches the web server on the first request and is in the address bar until the first frame, as ADR-0005 already records.
