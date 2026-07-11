# LocalTraffic

LocalTraffic is a research-stage project for an original first-person motorcycle traffic-racing game. It studies a gameplay genre; it is not a clone of Traffic Rider and must not reuse proprietary code, assets, audio, text, missions, data, branding, or reverse-engineered material.

## Current status

Research and architecture are complete. No game project has been created. The recommended initial implementation version is **Godot 4.7-stable**, with GDScript, the Mobile renderer, and a Windows-first playable MVP. Android is a later adaptation milestone. Any move to a 4.7 maintenance release requires a stable release (never RC, beta, or dev), changelog review, a project backup or Git checkpoint, automated validation, and a successful playable smoke test.

Start with [project scope](docs/00-project-scope.md), [final research summary](docs/15-final-research-summary.md), [architecture decisions](DECISIONS.md), and [agent rules](AGENTS.md). Sources are indexed in [SOURCES.md](sources/SOURCES.md).

## Repository policy

- `docs/` contains research and architecture.
- `planning/` contains executable scope and acceptance criteria.
- `sources/` records provenance, licenses, and assessments.
- `references/repos/` is an ignored, non-executable research cache. It is empty at this phase.
- Implementation begins only after explicit approval.
