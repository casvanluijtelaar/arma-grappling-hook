---
type: Research
title: "Engine test: what breaks a rope"
description: "Checks whether gunfire, explosions or overstretch break a vanilla rope, whether allowDamage false stops it, and which objects receive the RopeBreak event."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: what breaks a rope

Settles open claims in `research/04-engine-ropes.md`[^eng04]: whether gunfire, an explosion or overstretch breaks a vanilla rope, whether `allowDamage false` on the rope and its segments stops it, which objects receive the `RopeBreak` event and with which arguments, and whether a broken rope is deleted or keeps existing. ROPE-06 needs a rope that never breaks.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR; its `init.sqf` runs `rope-break.sqf` at mission start and ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test rope-break -Setup sp -Mods @()
```

1. Four ropes hang 12 m ahead of the player from anchors 15 m up (quad bikes with damage and simulation off): R1, R2, R3 (rope and segments `allowDamage false`), and R4 holding a 7.5 t cargo container on the ground from an anchor 30 m up.
2. After 10 s, a demolition charge goes off at the middle of R2 and of R3, and R4 winds in to 1 m at 2 m/s. The state of every rope is logged each second for 40 s.
3. Then, in place of the player's rifle, 30 rifle bullets (`B_65x39_Caseless`, 900 m/s) are fired one every 0.5 s from the player's eye at the middle of R1, then 30 at the middle of R4.

The middle of a rope is taken halfway between the two positions `ropeEndPosition` returns, which are above ground level (AGL), and converted to ASL. A segment object's own position does not give it: every segment reports `[0,0,0]`.

## Expected

- Unknown. A community note on the `ropeCreate` page says shooting ropes cuts them; the `Arma 3: Ropes` page says a rope breaks when stretched past `length * maxRelLenght + maxExtraLenght`.
- The `RopeBreak` event fires on the object it was added to; the wiki says on the transport (the anchor), ACE3 adds it to the rope object. The logged arguments show which.

## Result

| Check | Observed |
|---|---|
| R1 parts from gunfire (shots needed) | no: unchanged after 30 bullets aimed at its middle (40 segments, damage 0). Whether the bullets struck the rope is not recorded |
| R2 parts from explosive | no: a demolition charge at its middle left it whole, damage 0 |
| R3 (allowDamage false) parts from explosive | no, as R2 |
| R4 breaks from overstretch, or lifts the load | lifts the load: wound from 32 m to 1 m, it raised the 7.5 t container to 27.9 m and did not break; 30 bullets at its middle afterwards left it whole |
| `RopeBreak` fires on anchor / rope, arguments | did not fire on any anchor or rope |
| `HandleDamage` / `Killed` fire on rope | neither fired; `Deleted` did not fire either |
| Broken rope: objNull, or still present | no rope broke; all four are present at the end |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

Notes:

- `ropeEndPosition` of a 20 m rope hanging from an anchor 15 m above the ground gave its ends at 16.6 m and 0.4 m above the ground; the charges went off at 8.5 m above the ground, on the rope.
- The anchors had damage and simulation off; an anchor that can be damaged or moves is not covered.
- Two earlier runs are not counted: the first placed the charges and aimed the bullets at the middle segment's own position, `[0,0,0]`; the second read `ropeEndPosition` as ASL and hit each rope 3.5 m above the ground instead of at its middle, with the same outcome as the counted run.

[^eng04]: research/04-engine-ropes.md
[^r14]: research/14-test-automation.md
