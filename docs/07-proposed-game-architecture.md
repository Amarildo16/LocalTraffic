# Proposed game architecture

## Shape

```mermaid
flowchart TB
    CR[Composition Root] --> GS[Run State Coordinator]
    IA[Input Adapter] --> SIM[Motorcycle Simulation]
    CFG[Immutable Config Resources] --> SIM
    CFG --> TD[Traffic Director]
    SIM --> PRES[Motorcycle + Camera Presentation]
    RS[Road Stream] --> TD
    TD --> POOL[Typed Traffic Pools]
    POOL --> TA[Traffic Agents]
    SIM --> COL[Collision / Proximity Adapter]
    TA --> COL
    COL --> SCORE[Scoring + Near-Miss Rules]
    GS --> SCORE
    SCORE --> VM[HUD / Results View Models]
    SCORE --> SAVE[Versioned Save Service]
    GS --> AUDIO[Audio Director]
```

## Boundaries

- **Domain:** pure rules for speed curves, steering target, score, near misses, difficulty, and save migration. No scene-tree lookup.
- **Application:** run coordinator, spawn decisions, pooling lifecycle, and ports.
- **Adapters:** Godot input, physics queries, files, audio, nodes, and UI.
- **Presentation:** meshes, camera effects, particles, and widgets consume snapshots/events.

Use dependency injection at a small composition root. A minimal autoload may host application lifetime and settings, but gameplay actors must not query a global singleton. Signals are local typed notifications; direct interfaces are preferred for commands. Avoid stringly typed global event buses.

## Principal interfaces

```text
InputPort.sample() -> InputSnapshot
RoadPort.lanes_at(distance) -> LaneSet
TrafficPool.acquire(kind) -> TrafficHandle | none
CollisionPort.events_since(tick) -> CollisionEvent[]
ScoreRules.apply(event, RunScore) -> RunScore
SavePort.load() -> LoadResult
SavePort.commit(SaveData) -> SaveResult
```

## Road and coordinate model

Author road segments with identical length, lane anchors, collision seams, and entry/exit transforms. In M1 the player stays near longitudinal origin, road segments translate/recycle past it, authoritative forward speed is a scalar, and traveled distance is accumulated logically. Traffic uses relative longitudinal speed. This removes the need for periodic origin rebasing in the proof of concept. Never generate meshes in the hot path. See ADR-011 and `16-poc-implementation-plan.md`.

## Determinism and diagnostics

Record run seed, fixed physics tick, difficulty profile ID, spawn decisions, pool misses, active counts, and score events. Full cross-platform physics determinism is not promised; deterministic decision logic is sufficient for reproducible scenario tests.
