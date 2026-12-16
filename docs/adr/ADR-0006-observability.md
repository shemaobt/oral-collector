# ADR-0006: Observability

- Status: Accepted
- Date: 2026-12-16
- Epic: E3 (Error Handling & Observability)
- Related: ENG-101, ENG-3619, ENG-3620, ADR-0001, ADR-0010

## Context

The app had no reporting abstraction and no crash package, so uncaught errors were invisible in production. We want one pluggable sink now and a Sentry adapter later.

## Decision

- `ErrorReporter` in `lib/core/observability/` is the single telemetry seam, with `reportError`, `addBreadcrumb`, `setUser`, `clearUser`, `setTag` and an `ErrorLevel` enum. Signatures mirror `sentry_flutter` so the adapter is a thin pass-through.
- `errorReporterProvider` gives `NoopErrorReporter`, which drops everything. **Today no error reaches anybody outside the phone (or browser).** That changes when Sentry comes (ENG-3620).
- `installGlobalErrorHandlers` sets two hooks. Their own trace goes to `dart:developer log()`, which is silent in release:
  - `FlutterError.onError` calls `FlutterError.presentError`, logs, and reports at the default level, `error`. `presentError` does print in release, to the device console (the browser console on web): the exception and stack through `debugPrintStack` for the first error, a one-line summary for later ones, nothing for errors marked silent.
  - `PlatformDispatcher.instance.onError` logs, reports at `fatal`, and returns `true`.
- `main()` also runs startup inside `runZonedGuarded`, whose handler logs and reports at `fatal`. The reporter comes from a `ProviderContainer` created outside the zone and handed to the tree through `UncontrolledProviderScope`, so handlers and widgets share one reporter and one zone.

## Consequences

- `runZonedGuarded` partly overlaps `PlatformDispatcher.onError`; it stays as defense in depth.
- The Sentry adapter must own the bootstrap: `SentryFlutter.init(appRunner: ...)` installs the global handlers itself, so keeping `installGlobalErrorHandlers` would report errors twice.
- Other isolates are not covered by the hooks. `compute` failures come back through the caller's `Future`, but the two `flutter_foreground_task` entry points (recording and upload) run in their own isolate, install no hooks, and their errors do not reach the reporter.
