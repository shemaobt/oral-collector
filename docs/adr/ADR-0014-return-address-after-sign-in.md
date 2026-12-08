# ADR-0014: The sign-in returns to the address that was opened

- Status: Accepted
- Date: 2026-12-08
- Epic: —
- Related: ENG-2812, ADR-0005

## Context

A person who opened a link while signed out landed on Home after signing in. The same redirect also runs on sign-out and on an expired session, where remembering the address would show one person's page to the next.

## Decision

The opened address travels as `/login?from=`. After the sign-in it is honoured only when it is a path inside the app and not one of the sign-in screens. Once a session has ended in an app run, no address is kept or honoured for the rest of that run.

## Consequences

- A stored session found to be expired at start-up counts as ended, so that sign-in goes to Home.
- The rule lives in memory. A browser tab reloaded after a sign-out in another tab is a new run and keeps its address.
- Going back to the sign-in from the forgotten-password screen on the web drops the address.
