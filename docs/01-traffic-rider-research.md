# Traffic Rider research

## Confirmed public information

SKgames' official product page and official store descriptions present Traffic Rider as an endless highway motorcycle game with first-person view, traffic overtaking, a career mode, motorcycle purchase/upgrades, recorded motorcycle sounds, day/night environments, missions, achievements, and online leaderboards [S01-S03, S37]. The listings also state that higher speed increases score, a close overtake above 100 km/h gives bonuses, opposite-direction riding in two-way mode gives bonuses, and wheelies give bonuses [S01, S03]. Google Play identifies ads and in-app purchases and reports Android/Windows availability; Apple reports iPhone/iPad availability [S01-S02]. Store counts and version dates are volatile snapshots, not design requirements.

The official trailers visually support the broad loop: forward motion, first-person cockpit framing, dense lane traffic, passing, and environmental variation [S04]. They are observation sources only; no frame extraction, asset acquisition, or reverse engineering occurred.

## Reasonable technical inferences

- The play loop rewards a tension curve: higher speed raises reward while reducing reaction time.
- Traffic arrangement and near-miss detection require safeguards against impossible formations and duplicate scoring.
- An endless presentation likely uses recycling or streaming, but Traffic Rider's implementation is **unknown**.
- Motorcycle physics, spawn algorithms, AI internals, economy constants, source engine, and save format are **unknown** from authoritative sources. They must not be guessed or replicated.

## Transferable category lessons

Use readable lane behavior, responsive steering, stable frame pacing, strong speed audio, and rapid crash recovery. Build original scoring thresholds through playtests. The MVP should test whether traffic-reading and close passes are enjoyable before adding progression.

## Information deliberately not used

APK sites, modified builds, datamining, decompilation, unofficial claims about internals, ripped audio/models, and fan-maintained mission/economy tables were excluded.
