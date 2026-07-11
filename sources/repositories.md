# Repository assessments

Assessed through public GitHub and official Godot Asset Library pages on 2026-07-11. No repository was cloned, downloaded, or executed. Commit hashes are included only where the public release page reliably exposed them; otherwise the required value is explicitly unknown.

## R01 — godotengine/godot-demo-projects

- **URL / owner:** https://github.com/godotengine/godot-demo-projects — godotengine
- **Purpose:** Official Godot demonstration/template projects.
- **Language / engine:** Predominantly GDScript; version branches match stable engine lines [S26]. Public tree evidence showed demos updated for Godot 4.6; a verified 4.7-stable branch/tag was **Unknown as of 2026-07-11**.
- **Latest relevant release/tag:** `4.2-31d1c0c`, released 2024-03-28. This is the latest GitHub release shown, but it is not relevant for direct Godot 4.7 adoption. Latest compatible 4.7 release/tag: **Unknown as of 2026-07-11**.
- **Commit hash:** **Unknown as of 2026-07-11**; no hash is needed because no revision is adopted.
- **License file:** Root `LICENSE.md` is present and states MIT [S26].
- **Bundled assets:** Demos contain media/assets. Whether every demo asset has separate notices must be checked per selected directory; blanket asset reuse is not approved.
- **Quality/security:** High-quality official study source, but broad and not a drop-in architecture. No files or scripts were executed.
- **Adoption decision:** Study selected demos only after a matching 4.7-stable revision and file-level license review are verified. Do not import the repository wholesale.

## R02 — bitwes/Gut

- **URL / owner:** https://github.com/bitwes/Gut — bitwes
- **Purpose:** GDScript unit-testing framework.
- **Language / engine:** GDScript. The project documents GUT 9.7.x for Godot 4.7.x [S27].
- **Latest relevant release/tag:** `9.7.1`, released 2026-07-10; it contains Godot 4.7 compatibility fixes. The initial 4.7 compatibility release was `9.7.0`, released 2026-06-19.
- **Commit hash:** Release `9.7.1` publicly exposed abbreviated commit `aeb5d4f`; do not treat the abbreviation as a supply-chain pin. Resolve and record the full immutable hash before adoption.
- **License file:** MIT license is documented at `addons/gut/LICENSE.md` [S27].
- **Bundled assets:** Editor icons/scenes are bundled with the add-on; separate asset licenses were **Unknown as of 2026-07-11** and require file-level review.
- **Quality/security:** Mature documentation, CLI, assertions, and JUnit output. It executes editor/game scripts and therefore remains a dependency requiring review.
- **Adoption decision:** Compatible candidate, not pre-approved. Before adoption, pin 9.7.1 or a later verified stable 9.7 maintenance release by full hash, inspect every shipped file/license, and run it only after explicit dependency approval.

## R03 — TheDuckCow/godot-road-generator

- **URL / owner:** https://github.com/TheDuckCow/godot-road-generator — TheDuckCow
- **Purpose:** Godot road/intersection editor plug-in.
- **Language / engine:** GDScript/Godot. The official Asset Library documents Godot 4.3-4.6 compatibility, not 4.7 [S28].
- **Latest relevant release/tag:** `0.9.0`, released 2026-02-24 in the official Asset Library. A later compatible 4.7 release was **Unknown as of 2026-07-11**.
- **Commit hash:** **Unknown as of 2026-07-11**.
- **License file:** MIT is stated in the official Asset Library record; exact repository LICENSE coverage at a pinned revision still requires inspection.
- **Bundled assets:** Demo/prefab/model asset license separation was **Unknown as of 2026-07-11**.
- **Quality/security:** Feature-rich editor tooling with road geometry, intersections, lanes, and collision generation. Editor plug-ins execute with project access and require a full audit.
- **Adoption decision:** Study-only. Its documented compatibility excludes Godot 4.7, and M1 needs only simple authored/recycled straight segments.

## R04 — 32kda/vehicle_sample

- **URL / owner:** https://github.com/32kda/vehicle_sample — 32kda
- **Purpose:** Experimental Godot 4 vehicle/racing sandbox.
- **Language / engine:** Mostly GDScript; README identifies Godot 4 [S29]. Exact Godot 4 minor compatibility was **Unknown as of 2026-07-11**.
- **Latest relevant release/tag:** No reliable release/tag was publicly verified; **Unknown as of 2026-07-11**.
- **Release date / commit hash:** **Unknown as of 2026-07-11**.
- **License file:** GitHub reports MIT, but exact coverage of all files requires a pinned file-level review.
- **Bundled assets:** README describes art from multiple external sites and AI generation. Separate license/provenance coverage is unclear [S29].
- **Quality/security:** Small experimental sandbox with mixed features and bundled textures/models; not production architecture. No content was downloaded or executed.
- **Adoption decision:** Do not adopt code or assets. Mixed asset provenance and unknown exact engine compatibility outweigh limited study value.

## Clone decision

Zero repositories cloned. If later approved, clone only a pinned shallow revision into ignored `references/repos/<name>/`, record the full hash, and add a sibling assessment before opening or executing it. Adopted source belongs in a separately reviewed third-party area, never copied casually from the research cache.
