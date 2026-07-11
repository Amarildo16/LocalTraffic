# M1 proof-of-concept implementation plan

This document deliberately narrows the long-term architecture in `07-proposed-game-architecture.md`. It specifies future files only; it does not create a Godot project, scenes, scripts, assets, or dependencies.

## Goal and rule

M1 validates motorcycle feel, the arcade movement reference frame, endless-road recycling, traffic fairness, high-relative-speed collision/near-miss behavior, and measurable frame stability. Build the simplest direct scene relationships that answer those questions. Extract an abstraction only after duplicated behavior or an unstable boundary is observed. Do not add generic repositories, service containers, universal event buses, view-model layers, or an interface without two concrete implementations.

## Minimal component set

| Component | M1 responsibility | Direct collaborators |
|---|---|---|
| `Main/RunController` | Start, Running, Crashed, restart; logical distance; configuration ownership | Holds direct references to all managers/controllers |
| `MotorcycleController` | Authoritative forward-speed scalar, acceleration/braking, lateral movement and bounds | Reads input actions and `MotorcycleConfig`; reports state to `RunController` |
| `RoadManager` | Prewarm, translate, and recycle fixed road segments relative to the near-origin player | Owns `RoadSegment` children and `RoadConfig` |
| `RoadSegment` | Mesh/collision placeholder and lane-anchor data | Passive child of `RoadManager` |
| `TrafficManager` | Seeded spawn selection, prewarm/reuse, relative longitudinal updates, release | Owns `TrafficVehicle` children; reads run/motorcycle state |
| `TrafficVehicle` | Lane, traffic-speed scalar, relative position, active/reset state | Updated by `TrafficManager` |
| Collision and NearMiss logic | Swept relative-motion collision check and per-vehicle near-miss state machine | May live in `RunController` or a small child node until complexity justifies separation |
| `DebugOverlay` | Speed, distance, seed, frame samples, active counts, pool misses, collision/near-miss state | Reads direct references; debug build only |
| Minimal configuration resources | Typed tuning data for movement, road, traffic, proximity, and performance | Read-only during a run |

No full rigid-body motorcycle is used. The motorcycle remains near longitudinal origin and moves mainly laterally. Road Z displacement per simulation step is `player_forward_speed × dt`. A traffic vehicle's relative longitudinal displacement is `(traffic_forward_speed - player_forward_speed) × dt`. Logical distance increments by `player_forward_speed × dt`. Lean, pitch, vibration, handlebars, and camera motion never feed back into collision or movement.

## Proposed future layout

```text
project.godot                         # future; not created in this phase
scenes/
  main/main.tscn                      # RunController root and direct child references
  player/motorcycle.tscn              # MotorcycleController + placeholder presentation
  road/road_segment.tscn              # one fixed straight greybox segment
  traffic/traffic_vehicle.tscn        # one reusable placeholder vehicle
  ui/debug_overlay.tscn
scripts/
  main/run_controller.gd
  player/motorcycle_controller.gd
  road/road_manager.gd
  road/road_segment.gd
  traffic/traffic_manager.gd
  traffic/traffic_vehicle.gd
  gameplay/near_miss_tracker.gd       # create only if RunController becomes unclear
  ui/debug_overlay.gd
config/
  motorcycle_config.tres
  road_config.tres
  traffic_config.tres
  proximity_config.tres
tests/
  test_movement.gd
  test_road_recycling.gd
  test_spawn_constraints.gd
  test_collision_near_miss.gd
```

## M1 sequence

1. Pin Godot 4.7-stable and record executable/export-template hashes locally.
2. Build scalar-speed plus lateral motorcycle motion and debug readout.
3. Add three fixed road segments, then prove recycling for a seeded 10-minute run.
4. Add a fixed prewarmed traffic pool and relative-speed motion.
5. Add configuration-driven spawn constraints from `mvp-acceptance-criteria.md`.
6. Add swept collision and the near-miss state machine.
7. Add restart/reset and frame-time capture.
8. Run deterministic, smoke, and soak gates before considering long-term abstractions.

## Exit criteria

M1 passes only when the reference frame produces no longitudinal drift, recycling has no gap, traffic constraint tests pass for agreed seeds, supported maximum/closing speeds do not tunnel through collision checks, near misses are one-shot, restart resets every pooled object, and the required frame-time report is captured. Presentation polish, save data, progression, production assets, Android deployment, and long-term service boundaries are not part of M1.
