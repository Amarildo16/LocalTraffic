# M1.1.1 visual and near-miss validation fix

## Status and scope

This focused correction fixes the observed road-boundary artifact and the unusable F9 near-miss validation path. It also adds automated restart revalidation. It introduces no new gameplay system, external dependency, asset, runtime pool, or post-M1.1 feature.

## Road artifact root cause and correction

Each 60 m road segment uses BoxMesh geometry centered on its Node3D, so the road and both shoulders occupy local Z `-30 m` through `+30 m`. The old manager recycled a segment only after its center passed `+60 m`. Its nearest end face therefore crossed the player/camera plane when the center reached `+30 m` and remained behind the cockpit for another 30 m. The visible blue/gray strip was the vertical end face of the road and shoulder boxes, not a separate gap-cover mesh.

The recycle center is now calculated as:

```text
segment_length / 2 - recycle_margin
= 60 / 2 - 1
= 29 m
```

At recycling, the nearest segment boundary is still at `-1 m`, so no road or shoulder end face reaches the longitudinal origin. The recycled center remains exactly one 60 m segment behind the furthest segment, preserving seam spacing and the existing five-item road pool. Tests also verify that the road, shoulders, edge lines, dashes, and roadside posts remain within the documented local `-30 m` to `+30 m` segment bounds.

`debug_road_boundaries_enabled` adds pre-created Label3D boundary labels with segment index, center Z, and nearest-boundary Z. It is disabled by default and creates nothing during a run.

## Near-miss root cause and correction

The runtime detector received the correct reference-frame values: traffic starts ahead at negative Z, relative movement increases Z, and a valid pass crosses from `previous_z <= 0` to `current_z > 0`. Activation IDs also reset correctly. The defects were in the validation setup and provisional geometry:

- F9 selected the nearest lane, normally the player's current lane, which created a collision trajectory rather than an adjacent close pass.
- The configured collision lateral extent is `0.45 + 0.90 = 1.35 m`. The former `1.55 m` near-miss threshold left only a 0.20 m valid band.
- At the 4 m/s minimum relative speed, traversing the full `-5 m` to `+5 m` longitudinal zone takes 2.5 s, exceeding the 2 s near-miss timeout.

The provisional lateral threshold is now 1.70 m, giving a 0.35 m collision-free validation band. F9 assigns an available pooled vehicle to an adjacent lane and places its validation trajectory at the midpoint of that band: `(1.35 + 1.70) / 2 = 1.525 m` from the player. Normal traffic remains at lane centers.

The debug scenario derives its required relative speed from the detector zone and timeout:

```text
max(minimum_relative_speed, (2 * longitudinal_threshold / timeout) * 1.1)
= max(4, (2 * 5 / 2) * 1.1)
= 5.5 m/s
```

If the player is slower, F9 visibly asks the player to accelerate rather than spawning a vehicle that cannot complete a valid pass. Otherwise the selected pooled vehicle starts at the configured `-42 m`, uses the real relative-motion, swept-collision, and detector paths, and never increments score directly. The F9 confirmation now remains visible for 2.5 s.

Optional `debug_validation_instrumentation_enabled` output records request receipt, selected pool vehicle, lane, X/Z, relative speed, activation ID, detector state, entry, longitudinal pass, exit/award, or rejection reason. It is disabled by default. Collision explicitly records `rejected: collision`.

## Restart revalidation

The integration-style restart check begins from CRASHED with nonzero speed, distance, near-miss count, lean, camera kick, feedback timers, moved road state, and a proximate traffic detector. `_start_run()` is verified to restore RUNNING, zero distance and near-miss count, reset motorcycle speed/X/lean, clear crash feedback and camera kick, reset road positions, reset pooled traffic detector state, and leave an available pooled vehicle usable by F9.

## Tests and validation

The original 36 checks remain unchanged. The focused suite now contains 59 checks covering:

- recycle threshold and one-metre camera margin;
- safe local bounds for all road-segment geometry categories;
- project input-map registration for the F9 action;
- request delivery, adjacent-lane selection, and reuse of an available pooled vehicle;
- a validation trajectory outside the 1.35 m collision extent and inside the 1.70 m near-miss threshold;
- ahead-to-behind crossing, real detector award, and exact one-shot behavior;
- collision rejection reason;
- activation/detector reset; and
- complete crash-to-running restart cleanup and post-restart F9 availability.

Godot validation used `C:\Tools\Godot\Godot_v4.7-stable_win64.exe`, version `4.7.stable.official.5b4e0cb0f`, with `--rendering-method gl_compatibility`.

- Import: exit code 0.
- Tests: `M1 tests: 59 checks, 0 failures`; exit code 0.
- 300-frame main-scene smoke test: exit code 0.
- Test and smoke logs: no parser/runtime errors, missing resources, ObjectDB leaks, retained-resource warnings, leaked Node3D, or leaked RefCounted instances.
- Dependency scan: no external add-on, media, repository, native extension, or runtime dependency introduced. Scene instantiation remains confined to initial road and traffic pool construction.
- `git diff --check`: passed.

The mathematical boundary fix and headless runtime are verified. Interactive human observation of a full-speed recycle, keyboard F9 confirmation/award, collision, and R restart should still be repeated on the target display before calling the visual playtest signed off; automation cannot honestly substitute for that observation.
