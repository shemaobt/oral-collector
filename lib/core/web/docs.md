# Noridoc: Core Web

Path: @/lib/core/web

### Overview

- Web-platform browser plumbing that the rest of the app reaches through a
  conditional-import facade, so a feature can call one symbol and get a real
  browser action on web and a no-op everywhere else.
- [./reduced_motion.dart](reduced_motion.dart): `prefersReducedMotion()` reads the browser's
  `prefers-reduced-motion` synchronously and `watchPrefersReducedMotion()`
  streams each later change; the non-web stub answers `false` and never emits. Its only reader is `AppFrame`
  ([../startup/docs.md](../startup/docs.md)).

### How it fits into the larger codebase

- Sibling to [../platform](../platform): both folders hide a per-target
  implementation behind a conditional-import facade. Platform splits
  native-vs-web for IO/FFmpeg; this folder splits **no-op-vs-web** for a
  browser-only API. Callers never import the `_stub` / `_web` files directly.
- The password-reset token is not scrubbed here but by the router
  ([ADR-0013](../../../docs/adr/ADR-0013-reset-token-leaves-the-url-by-the-router.md)):
  a `history.replaceState` behind the router's back does not hold.

### Things to Know

- **The split is no-op-vs-web, not native-vs-web.** `dart.library.js_interop`
  selects the web variant; everything else (Android, iOS, tests, the VM) links
  the stub, so the facade is always safe to call from shared widget code.
- Importing `package:web` unconditionally breaks the Android/iOS AOT build.

Created and maintained by Nori.
