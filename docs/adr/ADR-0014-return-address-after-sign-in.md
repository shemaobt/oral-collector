# ADR-0014: The sign-in returns to the address that was opened

- Status: Proposed
- Date: 2026-12-08
- Epic: —
- Related: ENG-2812, ADR-0005

## Context

A person who opened a link while signed out landed on Home after signing in. The same redirect also runs on sign-out and on an expired session, where remembering the address would show one person's page to the next.

## Decision

The opened address travels as `/login?from=`. After the sign-in it is honoured only when it is a path inside the app, other than the root and the sign-in screens. The sign-in screens are matched whatever the case, and their addresses, with any reset token, are never carried in `from`. Once a session has ended in an app run, no address is kept or honoured for the rest of that run.

## Consequences

What holds: within one app run, after a session ends, neither going back nor opening a `from` address brings the old page to the next sign-in.

What does not hold, because the rule lives in memory and a reload is a new run:

- On the web, after a sign-out, reloading and then going back to the old page keeps it as the return address for the next person.
- A tab reloaded after a sign-out in another tab keeps its own address the same way.

Whether these must be closed is an open product question, as is the next point; the record stays Proposed until both are answered.

- A stored session found to be expired at start-up counts as ended, so that sign-in goes to Home.

Also: going back to the sign-in from the forgotten-password screen on the web drops the address.
