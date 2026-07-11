# Performance and mobile considerations

## Windows MVP budgets

Recommendation: target stable 60 fps (16.67 ms), measure CPU and GPU separately, and report frame-time median, 95th percentile, 99th percentile, and maximum observed hitch. Every report must identify CPU, GPU, RAM, OS, resolution, renderer, quality settings, build type, engine version, run/warm-up duration, and sampling method. A “normal Windows PC” is currently **unknown** and must become a named configuration before acceptance.

Initial content budgets are hypotheses: at most 25 active traffic actors, 8-12 visible road segments, pooled transient audio/effects, limited shadow casters, and bounded draw calls. After prewarm, product code must not instantiate new road, traffic, or repeated-effect scenes during a normal run. Engine-internal allocations are measured but are not automatically a failure. Profile before changing budgets.

## Required techniques

- Pool traffic, road segments, and repeated effects; reset all state on release.
- Spawn over multiple frames or prewarm before a run.
- Use LODs, distance culling, compressed textures, simple collision shapes, baked/static lighting, and quality tiers.
- Avoid per-agent navigation, per-frame allocations, repeated node-tree searches, and runtime mesh creation.
- Test long runs for memory growth, precision drift, and pool exhaustion.

## Android later

Godot's Mobile renderer targets newer mobile hardware, while Compatibility targets older devices [S12]. Android guidance emphasizes consistent frame pacing, thermal/power constraints, suitable refresh targets, load time, memory, and profiling rather than peak frame rate [S19-S21]. Android export is supported by Godot, but exact SDK/target-store requirements change and must be revalidated at that milestone [S11].

Plan touch/tilt input through the existing input port, scalable UI safe areas, texture compression variants, 30/60 fps quality targets, pause/background handling, device thermal soak tests, and at least low/mid/high representative devices. Do not claim Android readiness from desktop performance.
