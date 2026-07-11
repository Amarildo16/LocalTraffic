# Final research summary

## Outcome

LocalTraffic should proceed as an original, Windows-first **Godot 4.7-stable** project using typed GDScript and the Mobile renderer. The technical core is an arcade motorcycle simulation separated from input and presentation, fixed-length recycled road segments, deterministic lane-slot traffic spawning, typed object pools, event-driven scoring, and versioned atomic JSON saving.

Traffic Rider's official materials confirm the category's broad appeal and mechanics—first-person endless highway riding, overtaking, speed/near-pass risk rewards, environments, and later progression [S01-S04]. They reveal no authoritative implementation details. This plan therefore adopts common patterns but creates original rules, values, content, assets, audiovisual identity, and architecture.

## Why Godot

Godot satisfies Windows and Android export needs [S11], has a permissive MIT engine license [S10], supplies a mobile-oriented renderer [S12], and is well suited to text-based, automated, maintainable work. The corrected comparison recognizes Unity's text YAML serialization and still gives Godot a narrow weighted lead [S38]. Godot 4.7-stable is the fixed starting point [S35]; maintenance upgrades require the safeguards in ADR-001. Unity remains the closest alternative due to mobile and vehicle ecosystem maturity. Unreal is powerful but operationally excessive and carries royalty administration above its threshold [S18]. Revisit only if the proof of concept fails measured physics, rendering, or mobile feasibility gates.

## MVP

One endless three-plus-lane greybox road; first-person motorcycle; acceleration, braking, and steering; pooled placeholder traffic; speed display; collision; crash/restart; distance and robust one-shot near-miss scoring; keyboard controls; safe placeholder audio; versioned local high score; and stable measured Windows performance. Garage, multiple motorcycles, missions, economy, monetization, multiplayer, accounts, and Android deployment remain excluded.

## External material

Four repositories were reviewed; none was cloned or executed. Only the official Godot demos and possibly GUT are strong later candidates, and both still require pinned-version file review before adoption. CC0-first asset candidates are Poly Haven, Kenney, Quaternius, ambientCG, and per-file Freesound material [S30-S34]. No assets were downloaded and no proprietary content entered the repository.

## Principal risks

The proof phase must validate motorcycle feel, fair traffic formations, high-speed collision reliability, seamless long-running roads, and frame-time stability. Later risks are Android thermal/device fragmentation, provenance and trade dress, scope expansion, motion comfort, and evolving vendor/platform terms.

## Research boundary

Access date is 2026-07-11. Source records include publisher, URL, use, reliability, and license where applicable. Volatile store counts, prices, engine versions, and platform requirements must be rechecked at decision time. Research and planning stop here; implementation requires explicit approval.
