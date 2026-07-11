# Architecture Decision Records

Evidence identifiers refer to `sources/SOURCES.md`. Decisions are recommendations until implementation begins.

## ADR-001: Godot 4.7-stable

- **Status:** Accepted for the first implementation phase
- **Context:** The project needs Windows-first 3D development, later Android export, mobile-aware rendering, maintainable text assets, testable logic, and predictable commercial terms.
- **Decision:** Use Godot 4.7-stable as the initial implementation version. Upgrade to a 4.7 maintenance release only when it is stable—not an RC, beta, or dev build—and only after changelog review, a project backup or Git checkpoint, automated validation, and a successful playable smoke test. Revalidate export templates before Android work.
- **Alternatives:** Unity 6 has the deepest mobile ecosystem but proprietary seat-tier terms; Unreal 5 has excellent 3D tooling but a heavier mobile/editor footprint and royalty administration.
- **Consequences:** Small repository footprint, MIT engine, no royalty, direct engine source access, and good automation. The team accepts a smaller vehicle-tool ecosystem and must prototype motorcycle feel early.
- **Evidence:** S10-S18, S35-S36.

## ADR-002: Windows is the initial target

- **Status:** Accepted
- **Decision:** Deliver and profile the MVP on a normal Windows PC. Android is milestone 7, not an MVP target.
- **Consequences:** Faster iteration and keyboard-first validation; mobile input, thermal behavior, packaging, and device testing remain explicit later risks.
- **Evidence:** S11, S19-S21.

## ADR-003: GDScript with static typing

- **Status:** Accepted
- **Decision:** Use typed GDScript for product logic. Native extensions or C# require a measured performance need and a new ADR.
- **Alternatives:** C# adds tooling and language maturity but increases build/export complexity; C++ is unnecessary for this MVP.
- **Consequences:** Fast Godot iteration and simple automation; enforce types, explicit interfaces, and unit-testable pure logic.
- **Evidence:** S11.

## ADR-004: Mobile renderer from project start

- **Status:** Accepted
- **Decision:** Author the game for Godot's Mobile renderer, scalable lighting, restrained post-processing, and baked/static environment lighting where practical.
- **Alternatives:** Forward+ is desktop-focused; Compatibility reaches older devices but has a smaller advanced feature set.
- **Consequences:** Desktop visuals are intentionally bounded, while later Android adaptation has less renderer churn. Compatibility remains a possible low tier after device evidence.
- **Evidence:** S12.

## ADR-005: Recycled fixed-length road segments

- **Status:** Accepted
- **Decision:** Build a small authored set of straight, metrically compatible road segments. For M1, segments translate toward the player and recycle behind it according to ADR-011; logical distance is independent of world Z.
- **Alternatives:** One huge mesh wastes precision/memory; arbitrary runtime procedural geometry adds risk; physically moving the player forward requires origin rebasing on long runs.
- **Consequences:** Predictable collisions, culling, pooling, and art authoring. Segment seams need automated tests; M1 avoids long-distance player-coordinate drift.
- **Evidence:** Engineering inference from S23 and Godot capabilities; validate in proof of concept.

## ADR-006: Budgeted lane-slot traffic spawning

- **Status:** Accepted
- **Decision:** A deterministic director selects valid lane/time slots beyond a safety horizon, draws vehicles from typed pools, and enforces density, visibility, and escape-route constraints.
- **Alternatives:** Random world positions can create unavoidable walls; full road-network AI is out of scope.
- **Consequences:** Fairness and reproducible tests; patterns may become visible unless weighted variations and cooldowns are used.
- **Evidence:** Genre inference from S01-S04; architecture recommendation.

## ADR-007: Versioned local JSON save

- **Status:** Accepted
- **Decision:** Store a minimal schema (`schema_version`, settings, best distance, best score) in `user://`, write to a temporary file, then replace the prior save; validate bounds and retain defaults on corruption.
- **Alternatives:** Godot resources risk loading executable resource types from untrusted data; binary is opaque; SQLite is excessive.
- **Consequences:** Inspectable and migratable data with modest tamper resistance only. High scores are local and non-authoritative.
- **Evidence:** S24; security recommendation.

## ADR-008: Input action abstraction

- **Status:** Accepted
- **Decision:** Gameplay reads semantic actions (`steer`, `accelerate`, `brake`, `pause`, `restart`) through an input-port snapshot, never physical keys directly.
- **Consequences:** Keyboard now; controller and touch later without changing motorcycle simulation.
- **Evidence:** S25.

## ADR-009: Original/CC0-first assets

- **Status:** Accepted
- **Decision:** Use primitives and self-authored assets for MVP. Later assets must be original, commissioned with written rights, or individually approved under CC0/MIT/BSD/Apache; attribution licenses require an attribution plan.
- **Consequences:** Lowest provenance risk, but final visual/audio quality requires budget and art direction. Avoid recognizable motorcycle/vehicle trade dress.
- **Evidence:** S30-S34.

## ADR-010: Permissive repository licensing policy

- **Status:** Accepted
- **Decision:** Reusable code must have a verified MIT, Apache-2.0, BSD-2-Clause, or BSD-3-Clause license and pass security/provenance review. GPL is study-only; no-license code is never copied. References remain ignored research cache, not submodules.
- **Consequences:** Reduced dependency and disclosure risk; fewer available examples. Every adopted component needs a pinned version, license copy, attribution, and update owner.
- **Evidence:** S26-S29 and repository assessments in `sources/repositories.md`.

## ADR-011: M1 arcade movement reference frame

- **Status:** Accepted for the technical proof of concept
- **Context:** M1 must validate feel, endless-road recycling, traffic fairness, collision, and near-miss logic without spending effort on realistic motorcycle dynamics or floating-origin infrastructure.
- **Decision:** Keep the player close to longitudinal origin and move it primarily laterally. Store authoritative forward speed as a scalar. Road segments move and recycle relative to the player. Traffic longitudinal motion uses relative player/traffic speed, and run distance accumulates logically from forward speed over simulation time rather than from global Z. Do not use a full rigid-body motorcycle simulation. Visual lean, pitch, vibration, handlebars, and camera effects are presentation only.
- **Alternatives considered:** Move a rigid-body motorcycle through a static world; periodically rebase a moving world/player; implement a simulation-grade two-wheel model.
- **Consequences:** No long-distance floating-point drift, simpler endless recycling, and easier deterministic traffic tests. Relative speeds can still be high, so custom swept collision/proximity checks remain necessary. This is explicitly an arcade simulation, not real motorcycle physics.
- **Evidence:** Architecture recommendation to be validated in M1; compatible with the project constraints in S12 and the test strategy.
