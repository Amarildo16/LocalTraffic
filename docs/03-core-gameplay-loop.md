# Core gameplay loop

## MVP loop

```mermaid
flowchart LR
    A[Start run] --> B[Accelerate and choose lane]
    B --> C[Read spawned traffic]
    C --> D{Decision}
    D -->|Pass safely| E[Distance grows]
    D -->|Close controlled pass| F[Near-miss bonus]
    D -->|Brake/steer| C
    D -->|Collision| G[Crash state]
    E --> C
    F --> C
    G --> H[Show run score]
    H -->|Restart| A
```

The player continuously trades reaction margin for score. Distance is monotonic while running. A near miss is an authored state machine, not merely overlap: a still-eligible vehicle must cross from outside to inside the configured proximity envelope, remain collision-free with sufficient configured relative speed, cross the pass plane in the allowed direction, then leave through the valid exit side before timeout. Each vehicle/run pair can score once. Exact formulas and invalidation rules are in `planning/mvp-acceptance-criteria.md`.

## Control and feel recommendations

- Arcade longitudinal model: target-speed/acceleration curves, not a simulation-grade drivetrain.
- Steering maps an input axis to lateral acceleration/yaw presentation with speed-dependent sensitivity and damping.
- Braking must always provide meaningful agency; never spawn formations that require impossible deceleration.
- Camera remains horizon-stable. Small FOV, vibration, wind, and audio changes convey speed; cap all effects for comfort.
- Collision freezes scoring immediately, captures the result once, transitions through a short non-interactive crash presentation, then enables restart.

## Difficulty

Use a `DifficultyProfile` curve over distance/time: target traffic count, vehicle speed bands, spawn interval, and pattern weights. Change one dimension slowly; validate safety horizon, reaction time, longitudinal gaps, maximum closing speed, and a reachable lane-change corridor using configuration-driven formulas. Seed random selection for replayable tests. Wrong-way traffic and missions are later systems.

## Edge cases

Pause/resume input spikes, low frame rate, tunneling at high speed, spawning inside the camera, despawning during a near miss, simultaneous collision/near miss, segment seam crossings, restart double-clicks, and corrupted high-score data all require explicit handling.
