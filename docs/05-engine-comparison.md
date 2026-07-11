# Engine comparison

Scores use 1 (poor) to 5 (strong) for LocalTraffic's stated constraints, not general engine quality. Weight × score is summed; maximum is 500.

| Criterion | Weight | Why this weight | Unity 6 | Godot 4.7-stable | Unreal 5 |
|---|---:|---|---:|---:|---:|
| Windows + Android workflow | 15 | Both platforms are committed targets | 5 — mature integrated exports | 4 — supported, smaller mobile toolchain | 4 — supported but heavier setup |
| Mobile 3D performance/control | 15 | Android is later but architecture must anticipate it | 5 — mature mobile controls/profiling | 4 — suitable Mobile renderer; prove on devices | 3 — capable but higher baseline/tuning burden |
| MVP iteration and learning | 12 | M1 must retire feasibility risk quickly | 4 — productive editor/C# workflow | 5 — compact editor and rapid GDScript loop | 3 — larger editor/build iteration cost |
| Modular/testable text-first maintenance | 15 | Documentation-driven, reviewable automation is central | 4 — C# plus YAML scenes/assets with Force Text | 5 — text scenes/resources and typed GDScript | 3 — C++ is text; many editor assets/Blueprints are binary |
| 3D/physics/UI/audio completeness | 12 | All are necessary, but high-end fidelity is not | 5 — mature integrated stack | 4 — complete enough; vehicle feel needs proof | 5 — strongest integrated high-end stack |
| Source-control friendliness | 10 | Small reviewable changes and merges matter | 4 — Force Text YAML helps; media stays binary | 5 — text-first formats; media stays binary | 3 — code is friendly, many content assets are binary |
| Ecosystem/documentation | 8 | Reduces bespoke mobile/vehicle/tool work | 5 — broad mobile and vehicle ecosystem | 4 — good docs, smaller vehicle ecosystem | 5 — broad high-end ecosystem |
| Licensing predictability | 8 | Commercial-policy risk matters but is not the product goal | 3 — proprietary tier terms | 5 — MIT engine | 3 — proprietary EULA/royalty administration |
| Codex maintainability | 5 | Automation helps, but human playtesting remains decisive | 4 — C# and YAML are inspectable; editor imports still matter | 5 — compact text project and headless-friendly workflow | 3 — C++ is maintainable; Blueprint/binary workflows limit text automation |
| **Weighted total / 500** | **100** | | **442** | **450** | **355** |

Calculations:

- Unity: `15×5 + 15×5 + 12×4 + 15×4 + 12×5 + 10×4 + 8×5 + 8×3 + 5×4 = 442`.
- Godot: `15×4 + 15×4 + 12×5 + 15×5 + 12×4 + 10×5 + 8×4 + 8×5 + 5×5 = 450`.
- Unreal: `15×4 + 15×3 + 12×3 + 15×3 + 12×5 + 10×3 + 8×5 + 8×3 + 5×3 = 355`.

## Unity

**Confirmed:** Unity 6 supports Windows editing and Android export [S13]. Unity supports text-based serialization for supported scenes and serialized assets; Force Text uses YAML and is commonly appropriate for version control [S38]. Imported media such as textures, models, and audio remains binary, as it does in other engines. Unity cancelled its proposed Runtime Fee and currently uses seat-based tiers; Personal eligibility has a stated financial threshold [S14-S15].

**Assessment:** Excellent mobile tooling, mature profiler, C#, physics, UI/audio, and the strongest relevant vehicle/mobile ecosystem. With Force Text it is source-control friendly, though YAML scene merges can still be conflict-prone and package/import metadata needs discipline. Commercial terms remain externally controlled and must be rechecked before release.

## Godot

**Confirmed:** Godot is MIT-licensed; distributed engine notices must be included [S10]. It supports Windows editing and Android export [S11]. Its Mobile renderer targets newer mobile/desktop hardware, while Compatibility covers older hardware [S12]. Godot 4.7-stable was released on 2026-06-18 [S35].

**Assessment:** The narrow best fit for a small, local, automation-heavy MVP: compact installation, text scenes/resources, typed GDScript, straightforward headless use, and predictable licensing. Its vehicle ecosystem and proven mobile production depth are weaker than Unity's, so M1 and later device testing are genuine gates.

## Unreal Engine

**Confirmed:** Unreal supports Android setup and packaging [S16-S17]. Epic states a 5% royalty on lifetime gross product revenue above USD 1 million, subject to its current agreement and exclusions [S18].

**Assessment:** Strongest high-end rendering, physics, audio, and profiling. Editor/build weight, mobile tuning, binary content assets, Blueprint reviewability, and C++ iteration are disproportionate to the deliberately small MVP.

## Recommendation and sensitivity

Godot remains recommended, but only by 8 weighted points over Unity; this is not a decisive universal advantage.

- **Mobile 3D maturity:** Increasing its weight substantially, or adding a dedicated production-mobile track record criterion, changes the choice to Unity.
- **Vehicle ecosystem:** Giving vehicle packages/examples high weight also changes the choice to Unity. LocalTraffic currently intends a custom arcade controller, reducing that value.
- **Local-only experimentation:** Increasing iteration and licensing weights strengthens Godot because no services or commercial packages are required.
- **Codex automation:** Increasing text-first/headless/automation weights strengthens Godot slightly; Unity remains credible because Force Text YAML and C# are inspectable.

Choose Godot 4.7-stable for M1. Do not adopt 4.7.1 while it is an RC as of 2026-07-11 [S36]. Any maintenance upgrade follows ADR-001. If M1 fails measured handling, collision, rendering, or workflow gates—or if Android becomes the immediate primary target—re-score Unity through a new ADR.
