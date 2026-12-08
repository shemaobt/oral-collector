# ADR-0014: How the app moves

- Status: Accepted
- Date: 2026-12-08
- Epic: —
- Related: ENG-3249, ENG-3023, ENG-3040, ENG-3045 to ENG-3066, ADR-0002, ADR-0012

## Context

The redesign decided how the app moves one ticket at a time. Those decisions lived only in the tickets' rules, which do not survive the merge. Without them written down, each new screen could bring its own times, effects and loading signs.

## Decision

The app moves one way, and the kit carries it.

1. There is one set of times and curves, `MotionScale` and `AppMotion`.
2. The app stands still when the phone or the browser asks for less motion.
3. A pressed piece shrinks and springs back, and no ink spreads. With less motion it only darkens.
4. Sheets rise from the bottom and questions appear, each through its one helper. On a wide window a sheet opens as a centred window.
5. On Android a screen opens from the side over 40 px. The iPhone keeps its own slide and edge swipe. The web only fades.
6. A tab change fades, and each tab stays where it was left. Tapping the tab in use returns to its start, and the record tab always starts anew.
7. What the device holds shows at once, with a thin line at the top while the server is checked.
8. What has not arrived is drawn as still shapes, then the rows arrive one by one.
9. A row that leaves fades and the gap closes. «Desfazer» brings it back.
10. A quick notice arrives with a small jump and can offer «Desfazer».
11. Nothing spins.

## Consequences

- A screen gets its motion by using kit pieces (ADR-0012), and a change of pace is made once.
- Motion is judged in review, on a running app (ADR-0015).
- A spinner left on a screen not yet rebuilt is a defect against this decision, not an exception to it.
- Known gap: with less motion asked for, the iPhone's screen slide still moves.
