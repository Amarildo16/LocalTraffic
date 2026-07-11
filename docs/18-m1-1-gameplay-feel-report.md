# M1.1 gameplay feel and readability report

## Status

M1.1 is implemented and passes Godot 4.7-stable import, 36 automated checks, a 300-frame Compatibility-renderer smoke run, and off-screen rendered-frame inspection on Intel HD Graphics 5500 through ANGLE. Interactive manual keyboard validation could not be completed from this automation session because the launched display process did not expose a controllable window handle; this limitation is not presented as a manual pass.

## Files changed

- Configuration: `run_config.gd`, `default_run_config.tres`, and the F9 action in `project.godot`.
- Gameplay/presentation: motorcycle, run controller, traffic manager/vehicle, and debug overlay scripts.
- Primitive visuals: motorcycle, traffic vehicle, road segment, and main scenes.
- Tests: `test_runner.gd`.
- Planning/status: README, milestones, and feature backlog.

No imported asset, downloaded texture/audio, add-on, external dependency, C#, native extension, or new architectural layer was introduced. Procedural audio was intentionally skipped to keep the milestone focused and stable.

## Steering and camera

Raw action input is shaped by a configurable response curve, then smoothed independently for input engagement, return to center, and lateral velocity. The authoritative player X position remains the collision position. Visual lean and camera roll use separate conservative limits and response/recovery rates; neither affects collision. FOV uses a clamped quadratic speed curve and smooth interpolation. High-speed camera vibration and cockpit bob are small, configurable positional offsets and can be disabled with all presentation effects.

## Speed sensation and cockpit

Speed cues now combine smoothed FOV, closer dashed markings, contrasting shoulders, and recycling roadside posts. The primitive cockpit uses narrower handlebars, grips, a central fork/fairing reference, dashboard block, and small mirrors. It remains separate from authoritative collision and does not obstruct the center road view in the captured frame.

## Traffic, road, and environment

Pooled traffic vehicles now consist of body, cabin, four low-segment wheel placeholders, and bright rear lights. Four materials are created once in the scene and selected by index on activation; no material is created during play. Deactivation resets appearance state along with transform, lane, speed, visibility, and near-miss state.

Road segments retain the original fixed pool/recycling logic. Each now contains contrasting shoulders and eight roadside posts in addition to dashed dividers and solid edges. All new roadside geometry belongs to the precreated segment scene and recycles with it. The environment uses a flat sky color, ambient/directional light, and conservative Compatibility-supported depth fog configured through `RunConfig`.

## Collision and near-miss feedback

The original swept collision test remains unchanged. Its first accepted transition applies one camera kick, a short fading red overlay, a clear CRASHED state, and restart instructions. Repeated collision events cannot transition an already crashed run. Restart clears camera, steering/lateral velocity, FOV, overlays, messages, and all existing run/pool state.

A debug-only F9 action requests a controlled vehicle from the existing pool in the nearest valid lane, ahead at a configured distance and with a legitimate relative-speed opportunity. It does not increment score, bypass collision, or alter the near-miss detector; player positioning still decides collision versus near miss. The request is disabled while crashed and can be disabled in configuration. A real detector score displays one short `NEAR MISS` message.

## Tests

The original 26 checks remain. Ten focused checks were added for steering response/recovery, FOV bounds, lean clamping, collision one-shot transition, appearance reset, and a pooled debug request that leaves the detector eligible rather than awarding score. Test-created Nodes and RefCounted values continue to use the centralized leak-free cleanup.

## Validation commands and results

- Import: `Godot_v4.7-stable_win64.exe --headless --rendering-method gl_compatibility --path game --import` — exit 0. Godot could not persist global editor settings outside the workspace sandbox; project import completed successfully.
- Tests: headless Compatibility run with verbose M1.1 log — `M1 tests: 36 checks, 0 failures`, exit 0.
- Smoke: headless Compatibility main scene with `--quit-after 300` — exit 0.
- Render inspection: two 1280×720 Compatibility frames captured to the system temporary directory — exit 0; road, cockpit, traffic, shoulders, posts, fog/sky separation, and overlay were visible.
- Log scan: no parser error, runtime error, missing resource, ObjectDB leak, or retained-resource warning in test/smoke logs.
- Dependency scan: no add-on or external media/dependency introduced.
- Pool scan: `instantiate()` remains limited to road and traffic initialization; normal gameplay continues to reuse those objects.
- `git diff --check`: passed for the complete staged milestone.

## Manual validation and performance observations

Rendered-frame inspection confirmed the new scene is readable and not black, but it is not equivalent to interactive manual validation. Steering feel, controlled camera roll under input, collision flash timing, restart feel, F9 keyboard flow, successful manual near-miss scoring, and visible segment recycling still require a human interactive pass.

On the Intel HD Graphics 5500 test system, Godot selected ANGLE for Compatibility because of the native OpenGL driver warning. Headless smoke completed normally. Short movie-writer captures reported sub-millisecond scene CPU render sampling, but those startup-only samples are not a gameplay performance benchmark and no FPS claim is made.

## Known limitations and next step

- F9 chooses the nearest valid lane; the player must move just outside the collision envelope while remaining inside the near-miss envelope to score.
- Traffic remains lane-following only and the palette is deliberately small.
- Fog values and all feel defaults are provisional.
- No audio was added.
- The debug overlay reports instantaneous frame information rather than percentiles.

Next, perform the interactive checklist from the milestone request on the target PC, adjust only configuration defaults supported by observed behavior, and record results before considering M1.1 fully playtest-approved. Do not begin progression or content systems.
