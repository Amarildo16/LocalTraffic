# Instructions for coding agents

LocalTraffic is an original game, not a Traffic Rider clone. Never copy proprietary code, assets, models, audio, UI, text, missions, maps, branding, gameplay data, or reverse-engineered material.

Before editing code, read `README.md`, `docs/00-project-scope.md`, `docs/07-proposed-game-architecture.md`, `docs/12-mvp-roadmap.md`, `planning/mvp-acceptance-criteria.md`, and `DECISIONS.md`.

Rules:

- Keep systems modular, data-driven, testable, and maintainable. Separate input, simulation, presentation, and persistence.
- Prefer small, reviewable changes. Explain assumptions and unresolved risks.
- Do not install dependencies without documenting name, version, source, purpose, license, and removal path.
- Do not use repositories or assets without a verified license. No-license material is study-only and must not enter the product.
- Never execute files from `references/repos/`; treat that directory as untrusted read-only evidence.
- Do not commit generated builds, import caches, editor state, engine binaries/libraries, credentials, signing keys, device identifiers, or secrets.
- Do not make large architectural changes without adding or superseding an ADR in `DECISIONS.md`.
- Run available automated tests, headless project validation, import checks, and relevant engine validation after code changes. Report what could not run.
- Preserve license notices and update the third-party attribution manifest when dependencies or assets change.
- Do not implement garage, monetization, multiplayer, online accounts, Android deployment, or other post-MVP scope during the MVP unless an ADR explicitly changes scope.

