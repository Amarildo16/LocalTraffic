# Recommended technology stack

| Layer | Choice | Rationale / constraint |
|---|---|---|
| Engine | Godot 4.7-stable | Fixed initial version, MIT, Windows editor, Android export [S10-S12, S35] |
| Language | Statically typed GDScript | Fast iteration; no native build dependency |
| Renderer | Mobile | Mobile-oriented feature/performance compromise [S12] |
| Physics | Built-in Godot 3D physics initially | Adequate for arcade controller; do not model a full motorcycle rigid-body unless tests demand it |
| Art | Blender + glTF 2.0 workflow | Create original low/mid-poly assets; verify every add-on license |
| Audio | Original recordings/synthesis or individually cleared CC0 files | Keep source file, license snapshot, creator, and edit history |
| Data | Typed custom `Resource` configs; JSON only for saves | Inspector-friendly tuning; versioned, inspectable persistence |
| Input | InputMap actions behind an adapter | Keyboard MVP, controller/touch later [S25] |
| Testing | Pure GDScript tests plus headless scene validation; evaluate GUT only after implementation starts | Avoid dependency before need; candidate assessment S27 |
| Version control | Git; Git LFS only after measured need | Text-first; generated/imported content ignored |
| CI | Later: pinned headless Godot validation and tests | No CI service selected in research phase |

Do not install plug-ins now. Every later dependency needs an ADR or dependency record, pinned revision, license copy, security review, and removal path. Godot Asset Library entries may carry different licenses, including GPL, so library presence is not approval [S22].

Maintenance upgrade policy: accept only a stable 4.7 maintenance release, never an RC/beta/dev build. Review its changelog, create a project backup or Git checkpoint, run automated validation, and pass a playable smoke test before adopting it [S36].
