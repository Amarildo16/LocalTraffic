# MVP acceptance criteria

All tuning below is configuration-driven. Final gameplay values are intentionally not invented here. Before a test run, record provisional values, their rationale, and the supported test range; tune them through instrumented testing.

## Constraint definitions

Let player speed be `v_p ≥ 0`, traffic speed in the same world-forward direction be `v_t`, relative closing speed be `v_c = max(0, v_p - v_t)`, current longitudinal separation be `d`, measured input-to-effective-lane-clear time be `t_lane`, and measured braking response time be `t_brake`.

- **Supported maximum speed (`V_max`):** highest configured player speed for which movement, spawning, collision, and near-miss tests must pass. Provisional value: configuration required before testing; no final value selected.
- **Maximum closing speed (`V_close_max`):** maximum supported `|v_p - v_t|` across allowed traffic directions. All swept checks and spawn validation test this bound. Provisional value: configuration required.
- **Minimum reaction time (`T_react_min`):** guaranteed time from first unobstructed perception of a hazard to the latest required steering/braking response, including configured input/control latency allowance. Provisional value: derived from playtests, not fixed here.
- **Safety horizon (`D_safe`):** minimum forward spawn/activation distance. For a closing hazard, `D_safe ≥ v_c × T_react_min + D_brake(v_p) + D_margin`, where `D_brake` is measured from the controller and `D_margin` covers vehicle length, collision envelope, and update latency. Use the worst permitted `v_c`.
- **Minimum longitudinal gap (`D_gap_min`):** bumper-to-bumper separation between traffic in the same lane. It must satisfy `D_gap_min ≥ max(D_static_margin, |v_rear-v_front| × T_gap)` with configurable time gap `T_gap`.
- **Minimum lane-change opportunity:** at every validated blockage, at least one reachable adjacent-lane corridor remains clear for `T_lane_window ≥ t_lane + T_input_margin`; its front and rear gaps must remain valid over that interval under maximum configured relative speeds.

## Near-miss state machine

A vehicle/run pair starts `Eligible` only when active, unscored, non-colliding, and relative speed meets configurable `V_near_min`. It enters `Proximate` only by crossing from outside to inside a lateral/longitudinal proximity envelope. It enters `Passed` only when the player's reference plane crosses the configured vehicle pass plane in the permitted direction while collision-free. It scores once only after exiting the envelope through the valid exit side within configurable `T_near_max`. Collision, reverse crossing, despawn, run-state change, falling below the required relative-speed rule, or timeout invalidates the attempt. The vehicle ID remains consumed after scoring so re-entry cannot score twice.

## Functional acceptance

- First-person view is stable; configurable camera shake/FOV effects do not affect authoritative movement/collision.
- Player stays within the configured longitudinal-origin tolerance for 30 minutes; distance equals the numerical integral of authoritative forward speed within recorded tolerance.
- One road of at least three lanes recycles for 30 minutes without visible/collision gaps at supported speeds.
- Keyboard acceleration, braking, and steering use semantic actions. Measured acceleration, stop distance, and lane-change time stay within configured curves/tolerances from 0 through `V_max`.
- Traffic spawns only when `D_safe`, `D_gap_min`, `V_close_max`, and lane-change-opportunity constraints pass. Property tests cover agreed seeds and boundary values.
- Swept/custom collision checks register exactly once at relative speeds from 0 through `V_close_max`; no tested actor crosses completely through another without detection.
- Crash stops scoring and enables one clean restart. Restart resets motorcycle, road, traffic, proximity states, audio, run seed policy, and diagnostics.
- Distance score is monotonic only while Running. Near misses satisfy the entry/pass/exit/one-shot rules above.
- Basic original/generated or verified-CC0 placeholder audio responds to speed/crash without clipping or unbounded voices.
- Local high score survives restart; missing/corrupt data falls back safely; interrupted writes retain the previous valid save.

## Allocation and performance acceptance

“No allocations after prewarm” means product code performs no new road, traffic, or repeated-effect scene instantiation during a normal run. Engine-internal allocations are measured and reported but are not automatically a failure. Pool exhaustion is an explicit diagnostic failure for the configured normal-run envelope.

Every performance report records test hardware (CPU, GPU, RAM), OS, resolution, renderer, quality settings, build type, engine version, run duration, warm-up duration, sample method, active/pool counts, and frame-time median, 95th percentile, 99th percentile, and maximum observed hitch. The proposed 60 fps target corresponds to 16.67 ms, but acceptance thresholds must be approved against named hardware rather than inferred from averages.

The MVP contains no production proprietary material, unverified-license dependency, garage, missions, monetization, multiplayer, accounts, or Android deployment.
