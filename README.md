# LocalTraffic

LocalTraffic is a research-stage project for an original first-person motorcycle traffic-racing game. It studies a gameplay genre; it is not a clone of Traffic Rider and must not reuse proprietary code, assets, audio, text, missions, data, branding, or reverse-engineered material.

## Current status

Research and architecture are complete. The M1.1 gameplay-feel prototype now exists under `game/`, targeting **Godot 4.7-stable**, typed GDScript, the Mobile renderer, and Windows desktop. Compatibility-renderer import, 36 automated checks, smoke testing, and rendered-frame inspection pass; interactive manual validation remains pending. See `docs/18-m1-1-gameplay-feel-report.md`. Android is a later milestone. Any move to a 4.7 maintenance release requires a stable release (never RC, beta, or dev), changelog review, a project backup or Git checkpoint, automated validation, and a successful playable smoke test.

Start with [project scope](docs/00-project-scope.md), [final research summary](docs/15-final-research-summary.md), [architecture decisions](DECISIONS.md), and [agent rules](AGENTS.md). Sources are indexed in [SOURCES.md](sources/SOURCES.md).

## Repository policy

- `docs/` contains research and architecture.
- `planning/` contains executable scope and acceptance criteria.
- `sources/` records provenance, licenses, and assessments.
- `references/repos/` is an ignored, non-executable research cache. It is empty at this phase.
- `game/` contains the dependency-free M1 Godot prototype and lightweight tests.

## M1 controls

- `W` / Up: accelerate
- `S` / Down: brake
- `A`, `D` / Left, Right: steer
- `R`: restart after a crash
- Escape: quit
