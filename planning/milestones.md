# Milestones

## M0 — Research complete

Goal: approve scope, ADRs, sources, licensing policy, architecture, and risks. Dependency: none. Risk: unverified claims. Acceptance: documentation validation passes. Do not create an engine project.

## M1 — Technical proof of concept

Goal: retire feasibility risks with the minimal architecture in `docs/16-poc-implementation-plan.md`: greybox controller, recycled road, pools, traffic, collision, and instrumentation. Dependencies: explicit approval and Godot 4.7-stable. Risks: feel, seams, tunneling, frame spikes. Acceptance: seeded 10-minute run, clean restart, continuous road, constraint tests, and measured performance. Do not add scoring polish, production art, or speculative abstraction layers.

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
