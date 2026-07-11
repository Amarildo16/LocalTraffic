# Testing strategy

## Layers

- **Pure unit tests:** acceleration curves, steering bounds, score arithmetic, near-miss state machine, difficulty interpolation, spawn-slot validation, save migration.
- **Contract tests:** pool reset, traffic lifecycle, input adapter, file adapter, segment connectors.
- **Scene smoke tests:** load/start/pause/crash/restart, HUD bindings, missing-resource handling.
- **Seeded simulations:** thousands of spawn decisions checked for minimum gaps, reaction window, lane availability, and density caps.
- **Soak tests:** 30-60 minute headless/visible runs for memory, drift, pool misses, and frame spikes.
- **Manual tests:** handling feel, camera comfort, audio mix, focus loss, display modes, keyboard/controller, later touch devices.

## MVP quality gates

No crash or error logs in a 30-minute run; collision and near-miss events are one-shot; save corruption falls back safely; restart produces clean initial state; segment seams remain continuous; no hot-path pool instantiation after prewarm; stable 60 fps target on a named Windows configuration at a named resolution/quality preset.

## Tooling

Godot supports headless workflows and built-in profiling; exact CLI flags must come from Godot 4.7-stable documentation during implementation. GUT 9.7.1 publicly documents Godot 4.7 compatibility [R02/S27] but is not installed. First determine whether a minimal in-project runner suffices; adoption still requires a full immutable hash and file-level review.

## Defect policy

Every regression gets the smallest deterministic reproducer. Gameplay-fairness defects record the seed and spawn trace. Performance reports include CPU/GPU/RAM/OS, engine version, build type, renderer, resolution, quality, warm-up/run duration, sampling method, frame-time median/95th/99th/maximum hitch, memory peak, and active/pool counts.
