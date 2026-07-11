# M1 implementation report

## Status

The dependency-free M1 project has been implemented under `game/` for Godot 4.7-stable with the Mobile renderer and typed GDScript. No Godot executable was found in PATH or the searched standard/user locations on 2026-07-11. Consequently, file/path validation was performed, but Godot import, parser, test-runner, main-scene, screenshot, and runtime smoke/soak validation remain unverified.

## Files created

- `game/project.godot` and a project-authored SVG icon.
- `game/scenes/main.tscn`, plus motorcycle, road-segment, and traffic-vehicle scenes.
- Nine small gameplay/config/debug scripts matching the M1 component plan.
- `game/resources/default_run_config.tres`.
- `game/tests/test_runner.gd`.

No imported asset, add-on, repository, executable, native extension, C# code, audio, or generated build was added.

## Implemented architecture

`RunController` directly owns the motorcycle, road, traffic, and debug nodes. It implements only `READY`, `RUNNING`, and `CRASHED`. `MotorcycleController` owns scalar speed and lateral movement. `RoadManager` and `TrafficManager` instantiate fixed pools during `_ready()` initialization and recycle them thereafter. Signals are local only for collision and near-miss results. No container, service locator, repository, global bus, view-model, or single-implementation interface was introduced.

## Movement and road model

The player stays at longitudinal Z origin and moves on X within road bounds. Authoritative speed is metres per second. Each physics tick moves road segments toward positive Z by `player_speed × delta`, while logical distance adds `player_speed × delta`. Five 60 m segments are instantiated before the run and repositioned behind the furthest segment after passing the player. Each segment contains a generated box road, edge lines, and dashed three-lane markings.

## Traffic pooling and spawning

Twelve placeholder box vehicles are prewarmed. Seven activate initially beyond the 80 m safety horizon with 24 m longitudinal separation. Each is assigned a deterministic seeded lane/speed. Motion uses `(player_speed - traffic_speed) × delta`. Respawns require an available pooled node and a valid same-lane minimum gap. Only one vehicle is selected per spawn position, preventing an immediately generated all-lane wall at a single distance. There is no lane-changing AI.

## Collision approach

Every active vehicle stores previous and current relative Z. During `_physics_process`, custom swept collision checks lateral AABB overlap and whether the swept Z interval intersects the combined player/traffic half-length. This catches a vehicle crossing completely through the player interval within one physics tick. The first event invalidates that vehicle's near miss and moves the run to `CRASHED`; later events are ignored by `RunController`. Gameplay movement and scoring then stop until `R` resets all state.

## Near-miss model

Each pooled vehicle owns a detector with `ELIGIBLE`, `PROXIMATE`, `PASSED`, `SCORED`, and `INVALID` states and a per-activation ID. A valid attempt enters the configured lateral/longitudinal zone from ahead, remains collision-free above minimum relative speed, crosses Z=0, and exits behind beyond the longitudinal threshold before timeout. `SCORED` is terminal for that activation. Deactivation invalidates the detector; a subsequent activation resets it with a new ID.

## Provisional configuration

Values are centralized in `RunConfig` and `default_run_config.tres`: 0–45 m/s player range, 12 m/s² acceleration, 22 m/s² braking, 2 m/s² drag, 7.5 m/s steering, three 3.5 m lanes on a 10.5 m road, five 60 m segments, twelve pooled/seven initial traffic actors, 150 m spawn and 20 m rear-despawn distances, 24 m minimum gap, 10–25 m/s traffic speeds, 80 m safety horizon, 2 s reaction-time placeholder, 35 m/s maximum closing-speed target, 1.55 m lateral/5 m longitudinal near-miss zones, 4 m/s minimum near-miss relative speed, 2 s timeout, seed 104729, and 72–82° camera FOV. These are test inputs, not final tuning.

## Tests

The small `SceneTree` runner checks speed clamping, acceleration, braking, distance integration, lane centers, relative speed, spawn gaps, swept tunnelling detection, adjacent-lane non-collision, near-miss transitions, one-shot scoring, pooled vehicle reset, and deterministic RNG sequences. No external framework is used.

### Headless cleanup correction

Godot 4.7-stable verbose execution initially reported six leaked ObjectDB instances, including a standalone `TrafficVehicle`/`Node3D`, its script resources, and a retained `NearMissDetector`/`RefCounted`. The runner now centrally tracks every test-created standalone Node and retained RefCounted value. After all assertions—whether passing or failing—it immediately calls `free()` on valid standalone nodes, clears the node array, and clears the retained RefCounted array before calling `quit()`. No test-created node is added to the SceneTree, so deferred `queue_free()` and a frame wait are neither required nor used.

The corrected verbose run used `C:\Tools\Godot\Godot_v4.7-stable_win64.exe` (`4.7.stable.official.5b4e0cb0f`) with the Compatibility renderer. It completed 26 checks with zero failures and exit code 0. The resulting log contains no ObjectDB leak warning, resource-still-in-use warning, leaked Node3D, leaked RefCounted, parser error, or runtime error.

Intended command when Godot is available:

```powershell
godot --headless --path game --script res://tests/test_runner.gd
```

## Commands and validation

- `git status`: clean `main` baseline confirmed before edits.
- `git switch -c feature/m1-technical-poc`: succeeded.
- Executable discovery through `Get-Command` and searches under Program Files, Local AppData, Desktop, Downloads, and Documents: no Godot executable found; exact path/version unavailable.
- Static `res://` reference resolution: all discovered referenced project, scene, resource, script, and icon paths exist.
- Source scan: no external dependency/add-on/native/C# references introduced.
- Godot import/startup/script parsing/tests/main-scene/smoke/screenshot: not run because Godot is unavailable.
- `git diff --check`: passed with no whitespace errors (Git emitted only existing line-ending conversion warnings for edited Markdown files).

## Known limitations and unverified behavior

- Runtime scene syntax and GDScript parsing require Godot 4.7-stable confirmation.
- Handling, camera comfort, collision behavior, segment seams, spawn fairness, frame timing, and pool stability have not been observed in-engine.
- Spawn validation enforces lane gaps and avoids a same-distance all-lane wall; it does not yet implement the full dynamic braking/lane-corridor proof from MVP acceptance criteria.
- No physics collision shapes are used; M1 deliberately relies on custom swept arcade checks.
- No audio or local high-score save is included; those are MVP backlog items, not technical feasibility requirements in this implementation.
- The debug overlay reports instantaneous FPS-derived frame time, not percentile capture.

## Next recommended step

Install or provide Godot 4.7-stable outside this task, then run import, headless parser/test, main-scene smoke, a seeded 10-minute run, and collision/near-miss boundary tests. Fix only observed M1 defects before deciding whether M1 passes; do not begin M2 content or architecture expansion.
