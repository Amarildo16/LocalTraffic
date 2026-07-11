# MVP roadmap

| Stage | Goal and features | Dependencies / risks | Acceptance criteria | Must not add yet |
|---|---|---|---|---|
| Research complete | Scope, evidence, ADRs, architecture, licenses | Source volatility | Required docs complete and consistent | Engine project/code |
| Technical proof of concept | Greybox first-person controller, three lanes, one recycled road, pooled placeholder traffic, diagnostics | Godot pin; feel, seams, collision | 10-minute seeded run; no gaps; reliable collisions; stable frame time on named PC | Scoring polish, assets, progression |
| Playable MVP | Accel/brake/steer, speed HUD, spawn/collision, crash/restart, distance/near miss, keyboard, placeholder audio, high score | Proof gate; save schema | All MVP acceptance criteria pass | Garage, missions, Android, monetization |
| Gameplay improvement | Tune steering, traffic fairness, difficulty, feedback, controller | Telemetry and playtests | Players understand risk; no known unavoidable patterns | Economy/content expansion |
| Visual improvement | Original road/vehicles, LODs, lighting, VFX, final audio direction | Asset provenance and budgets | Art review + performance budgets | Branded designs, copied UI/audio |
| Progression systems | Original missions, unlocks, upgrades, garage/economy | Proven core loop, balance tools, save migration | No soft locks; migration tests; authored originality review | Monetization/online accounts |
| Android adaptation | Touch/tilt, UI scaling, packaging, Mobile renderer/device tiers | Current SDK/store rules; device lab | Install/run/soak on agreed matrix; frame/power targets | New gameplay systems |
| Testing/optimization | Regression, compatibility, accessibility, soak, profiling | Stable feature set | Release checklist and zero critical defects | Scope growth |
| Optional future | Weather, two-way/wrong-way, achievements, leaderboards, new environments/bikes | Separate business/design ADRs | Individually approved milestones | Multiplayer/monetization by default |

Each stage must close its risks before the next expands scope. See `planning/milestones.md` for stage detail.

