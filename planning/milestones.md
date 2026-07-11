# Milestones

## M0 — Research complete

Goal: approve scope, ADRs, sources, licensing policy, architecture, and risks. Dependency: none. Risk: unverified claims. Acceptance: documentation validation passes. Do not create an engine project.

## M1 — Technical proof of concept

**Status: Implemented; runtime validation pending Godot 4.7-stable availability.**

Goal: retire feasibility risks with the minimal architecture in `docs/16-poc-implementation-plan.md`: greybox controller, recycled road, pools, traffic, swept collision, near misses, and instrumentation. Static project/path checks and lightweight tests are present. Dependencies: Godot 4.7-stable for import, parsing, smoke, and soak validation. Remaining risks: unverified runtime feel, scene parsing, seams, tunneling behavior, and frame spikes. Acceptance still requires the seeded smoke/soak and measured performance gates in `docs/17-m1-implementation-report.md`. Do not add scoring polish, production art, or speculative abstraction layers.

### M1.1 — Gameplay feel and readability

**Status: Implemented and automated/render validated; interactive manual checklist pending.** Steering/camera smoothing, primitive cockpit/traffic detail, road reference objects, conservative fog, crash feedback, real-path F9 near-miss support, and 36 clean checks are complete. See `docs/18-m1-1-gameplay-feel-report.md`.

## M2 — Playable MVP

Goal: satisfy `mvp-acceptance-criteria.md`. Dependencies: M1 gates. Risks: fairness and state bugs. Acceptance: complete criteria and 30-minute soak. Do not add garage, missions, progression, Android, or monetization.

## M3 — Gameplay improvement

Goal: tune control/difficulty/feedback and add controller support. Dependency: playtest telemetry. Risk: tuning without representative players. Acceptance: documented playtest findings and resolved critical fairness issues. No economy.

## M4 — Visual improvement

Goal: original art/audio pipeline, LODs, scalable lighting, accessibility effects. Dependency: provenance ledger. Risk: performance/trade dress. Acceptance: art and performance review. No brands.

## M5 — Progression

Goal: original missions, garage, bikes, upgrades, currency. Dependency: proven retention value and save migrations. Risk: balance/soft locks. Acceptance: economy simulation and originality review. No monetization.

## M6 — Android adaptation

Goal: touch/tilt, packaging, quality tiers, device testing. Dependency: current platform requirements. Risk: thermals/fragmentation. Acceptance: agreed device matrix and soak. No unrelated gameplay.

## M7 — Test and optimize

Goal: regression, compatibility, accessibility, performance, release readiness. Dependency: feature freeze. Acceptance: release checklist, budgets, no critical defects. No scope growth.

## M8 — Optional systems

Each of weather, two-way traffic, achievements, leaderboards, new environments, and monetization requires its own value/risk/privacy/licensing decision. Multiplayer and accounts are not assumed.
