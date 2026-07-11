# Risks and open questions

| Risk / unknown | Likelihood / impact | Mitigation and decision point |
|---|---|---|
| Arcade motorcycle feels artificial or unstable | High / High | Prototype a kinematic-style model before content; compare control curves in blind playtests |
| Traffic creates impossible situations | Medium / High | Lane-slot validator, safety horizon, seeded property tests, debug visualization |
| High-speed collision tunneling | Medium / High | Swept tests/continuous detection where supported; cap supported speed; proof gate |
| Road seam or precision drift | Medium / High | Fixed metrics, seam tests, long soak, origin strategy |
| Godot mobile performance/ecosystem gap | Medium / High | Mobile renderer from day one; representative-device spike before progression |
| Asset provenance/trade dress | Medium / High | Original/CC0-first ledger, source retention, review before import |
| License/engine/platform terms change | Medium / Medium | Pin versions; recheck before adoption/release; maintain notices |
| Scope creep from genre features | High / Medium | MVP acceptance criteria and “must not add” gates |
| Save corruption/migration | Low / Medium | Atomic replacement, validation, defaults, migration tests |
| Motion sickness/accessibility | Medium / Medium | Bounded shake/FOV, toggles, horizon stability, remapping later |

## Open questions requiring later evidence

1. What exact Windows hardware and resolution define “normal PC”?
2. Is 60 fps mandatory, or is a stable 30 fps fallback acceptable on later low-end Android?
3. Which input feel is intended: auto-throttle option, analog throttle, or keyboard-only initial behavior?
4. What art direction distinguishes LocalTraffic without recognizable commercial motorcycle designs?
5. Which Android device/OS floor and store territories are targets?
6. Will final audio be commissioned, recorded in-house, or sourced under CC0?

None blocks research completion. Questions 1 and 3 must be resolved during the proof-of-concept acceptance pass.

