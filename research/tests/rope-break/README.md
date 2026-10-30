---
type: Research
title: "Engine test: what breaks a rope"
description: "Checks whether gunfire, explosions or overstretch break a vanilla rope, whether allowDamage false stops it, and which objects receive the RopeBreak event."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
---

# Engine test: what breaks a rope

Settles open claims in `research/04-engine-ropes.md`[^eng04]: whether gunfire, an explosion or overstretch breaks a vanilla rope, whether `allowDamage false` on the rope and its segments stops it, which objects receive the `RopeBreak` event and with which arguments, and whether a broken rope is deleted or keeps existing. ROPE-06 needs a rope that never breaks.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

1. In Eden, VR map, one playable rifleman with a rifle and ammunition, debug console enabled. Save as `aght_rope_break.VR`.
2. Copy `rope-break.sqf` into the mission folder.

## Steps

1. Play. Face open ground, run `[] execVM "rope-break.sqf";`.
2. Four ropes appear 12 m ahead: R1 (left), R2, R3, R4 (right, holding a cargo container). After 10 s two charges go off at R2 and R3, and R4 starts winding in.
3. Wait for the `done` line (about 50 s). Then fire a full magazine at the middle of R1, single shots, and note when or whether it parts.
4. Fire a magazine at R4 too, if it still stands.
5. Copy the `AGHT_BREAK` lines from the RPT next to this README as `result-<version>.txt`.

## Expected

- Unknown. A community note on the `ropeCreate` page says shooting ropes cuts them; the `Arma 3: Ropes` page says a rope breaks when stretched past `length * maxRelLenght + maxExtraLenght`.
- The `RopeBreak` event fires on the object it was added to; the wiki says on the transport (the anchor), ACE3 adds it to the rope object. The logged arguments show which.

## Result

(blank until run)

| Check | Observed |
|---|---|
| R1 parts from gunfire (shots needed) | |
| R2 parts from explosive | |
| R3 (allowDamage false) parts from explosive | |
| R4 breaks from overstretch, or lifts the load | |
| `RopeBreak` fires on anchor / rope, arguments | |
| `HandleDamage` / `Killed` fire on rope | |
| Broken rope: objNull, or still present | |

Game version: · Mods: · Date:

[^eng04]: research/04-engine-ropes.md
