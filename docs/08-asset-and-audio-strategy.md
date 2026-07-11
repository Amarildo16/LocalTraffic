# Asset and audio strategy

## MVP

Use Godot primitives and self-authored flat materials. Vehicles should be unmistakably generic silhouettes with no real logos, model names, liveries, dashboards, or distinctive trade dress. Audio placeholders should be generated in-house or chosen from a verified CC0 source per-file.

## Production pipeline

1. Write an asset brief and originality checklist.
2. Create in Blender or commission under a written work-for-hire/assignment agreement.
3. Export glTF, retain editable source, and create LOD/collision variants.
4. Record provenance in an asset manifest: source URL, author, acquisition date, license/version, file hash, modifications, attribution text.
5. Review trademarks, embedded textures, fonts, and audio samples separately.

## Candidate sources

- Poly Haven: its official license states its published assets are CC0; website branding/metadata is not included [S30]. Good for HDRIs and PBR materials, but optimize resolution and verify the asset page snapshot.
- Kenney: official support states asset-page game assets are CC0 and its logo is reserved [S31]. Good for prototypes/UI prompts.
- Quaternius: creator states packs are CC0 [S32]. Check each downloaded pack's included license and avoid recognizable branded vehicles.
- ambientCG: candidate CC0 material source; verify each item and current terms at acquisition [S33].
- Freesound: licenses vary per upload; use only a file explicitly marked CC0 after retaining its item page and metadata [S34].

## Audio design

Build original layers for engine RPM/load, wind, tire/road, traffic pass-bys, collision, and UI. Parameterize pitch and gain smoothly; cap simultaneous voices and avoid copyrighted music in MVP. “Real recorded sounds” is a competitor feature [S01-S03], not permission to use its recordings.

