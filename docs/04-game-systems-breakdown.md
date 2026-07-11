# Game systems breakdown

All interfaces are conceptual ports, not engine API promises.

| System | Responsibility and main data | Dependencies / expected interfaces | Edge cases and performance risks | Test approach |
|---|---|---|---|---|
| Game state | Own Boot/Menu/Running/Paused/Crashed transitions and run seed | `start_run`, `crash`, `restart`; coordinates services | Reentrant transitions, scoring after crash | Transition-table unit tests |
| Motorcycle simulation | Speed, acceleration, braking, lateral state | Input snapshot, road bounds; emits pose/speed | Delta spikes, boundary oscillation, tunneling | Deterministic fixed-step tests |
| Camera | First-person pose, FOV and bounded shake | Read-only motorcycle presentation state | Motion sickness, clipping, jitter | Golden parameter tests + comfort playtest |
| Road stream | Activate/recycle compatible segments and lane metadata | Segment pool; `ensure_ahead(distance)` | Seams, gaps, precision drift, activation spikes | Seam/continuity and long-soak tests |
| Traffic director | Select fair lane/time spawn slots from difficulty profile | Road lanes, pool, seeded RNG, player envelope | Unavoidable walls, bursts, visible pops | Seeded property tests for spacing/fairness |
| Traffic agent | Follow lane with target speed and limited reactions | Lane sample, director lifecycle | Oscillation, rear collisions, CPU per agent | Scenario tests; budget measurements |
| Object pools | Prewarm, acquire, reset, release typed actors | Factory at load only | Dirty state, pool exhaustion, memory excess | Reuse/reset contract tests |
| Collision | Detect player/traffic contacts once | Physics adapter; emits collision event | Multiple callbacks, high-speed miss | Swept collision scenarios and idempotency |
| Scoring | Distance and event points; immutable run result | Speed/distance, near-miss events | Double scoring, pause time, numeric growth | Pure unit tests and replay fixtures |
| Near miss | Track proximity lifecycle per traffic ID | Relative pose/speed and collision status | Despawn midway, two cars, side-by-side linger | Boundary matrix and one-shot tests |
| Mission system | Later: evaluate data-defined objectives | Gameplay event stream | Conflicting objectives/save migrations | Contract tests; excluded from MVP |
| Progression/economy | Later: unlocks, prices, upgrades | Run results, save service | inflation, soft locks, exploits | Simulation/balance tests; excluded |
| Save service | Versioned settings and local records | File adapter, migration registry | partial write, corruption, newer schema | Temp-directory roundtrip/failure tests |
| UI | Menus, HUD, pause, crash summary | View-model snapshots and commands | aspect ratios, focus loss, localization | Scene smoke tests + resolution matrix |
| Audio | Music-free MVP layers: engine/wind/traffic/crash/UI | Speed/events, buses, pool | voice explosion, clipping, abrupt restart | Bus/voice limits and listening tests |
| Input adapter | Physical devices to semantic action snapshot | Godot InputMap [S25] | conflicting bindings, focus regain | Injected snapshots and device matrix |
| Graphics settings | Quality tier, resolution scale, shadows | Renderer adapter, persisted settings | invalid settings, shader hitch | Tier comparison and cold-start tests |
| Debug/telemetry | Seed, speed, counts, pool misses, frame timings | Read-only system probes | debug cost leaking into release | Toggle and overhead test |
| Tests/validation | Pure tests, scene smoke tests, soak runs | Headless runner; optional vetted framework | flaky timing/engine-version drift | CI with pinned engine |
| Profiling | Capture CPU/GPU/frame/memory budgets | Godot profiler and platform tools | averages hiding spikes | percentile/frame-time captures |

## Data ownership

Configuration resources are immutable during a run. Runtime state belongs to the system that mutates it. Communication uses typed commands/events; presentation may observe snapshots but cannot alter simulation. Avoid a universal event bus and mutable global service locator. A narrow composition root may construct long-lived services.

