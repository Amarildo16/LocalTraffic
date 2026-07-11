# Open-source repository review

No repository was cloned. Web inspection was sufficient and avoids adding untrusted binaries or mixed-license assets. Detailed records are in `sources/repositories.md`.

## Shortlist

| Repository | License | Decision |
|---|---|---|
| godotengine/godot-demo-projects | MIT | High-quality official study source; selectively consult matching stable tag later |
| bitwes/Gut | MIT | GUT 9.7.1 documents Godot 4.7 compatibility; still defer pending a pinned full-hash and file review |
| TheDuckCow/godot-road-generator | MIT | Study-only; release 0.9.0 documents Godot 4.3-4.6, not Godot 4.7-stable |
| 32kda/vehicle_sample | MIT code claim, asset provenance unclear | Do not reuse; study concepts only if needed |

The official demos are broad and large; cloning the entire repository adds unnecessary binaries/assets. A future agent may shallow-clone a pinned tag into ignored `references/repos/` after recording an assessment beside it. Never execute reference code. Copying even permissive code into product source requires notice preservation and a deliberate dependency decision.

## Cache strategy

Use an ignored research cache rather than Git submodules. Submodules make external code appear as a project dependency and add supply-chain/update complexity. If a dependency is actually adopted, vendor only the needed reviewed files under a dedicated third-party directory with pinned commit, license, notices, and documented update procedure.
