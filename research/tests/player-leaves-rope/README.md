---
type: Research
title: "Engine test: letting go, falling unconscious and dying on a rope"
description: "Measures fall damage after letting go at 2 to 30 m, and what happens to a held player who falls unconscious, dies or is hurt."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
---

# Engine test: letting go, falling unconscious and dying on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05]: how much damage the engine deals for a fall after a unit held by `attachTo` or by `setVelocityTransformation` is let go at a given height (CLB-02 wants normal fall damage), whether a release while sliding adds damage, and what a unit held by `attachTo` does when it falls unconscious, dies, or is hurt (CLB-05).

## Record

- Game version (logged), date.
- Mods: none. Optional second run with CBA_A3 and ACE3 (versions) to see ACE's medical damage for the same falls.
- Setup: singleplayer.

## Setup

1. In Eden, VR map, one playable unit, debug console enabled. Copy `leave.sqf` into the mission folder.

## Steps

1. Face open ground and run `[] execVM "leave.sqf";`.
2. A row of agents hangs at 2 to 30 m for 3 s, then all are let go together. Two more agents at 8 m are held by `setVelocityTransformation`; one is released at rest, one with 3 m/s downward speed.
3. Then three agents are held at 6 m: one is made unconscious, one is killed, one has its legs hurt. Look at them.
4. Collect the `AGHT_LEAVE` lines next to this README as `result-<version>.txt`.

## Expected

- Damage grows with height; the wiki documents no formula, so the numbers are the result.
- Unknown: whether an attached unit that becomes unconscious or dies stays attached (ragdoll on a helper), and whether `HandleDamage`/`Hit` fire for fall damage.

## Result

(blank until run)

| Height (m) | Damage (attach) | Legs | Alive |
|---|---|---|---|
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |
| 6 | | | |
| 8 | | | |
| 10 | | | |
| 12 | | | |
| 15 | | | |
| 20 | | | |
| 30 | | | |

| Check | Observed |
|---|---|
| 8 m via svt, at rest: damage | |
| 8 m via svt, sliding 3 m/s: damage | |
| Fall damage fires `HandleDamage` / `Hit` | |
| Unconscious while attached: stays attached? looks | |
| Killed while attached: stays attached? looks | |
| Hurt legs while attached: stays, lifeState | |

Game version: · Mods: · Date:

[^eng05]: research/05-engine-player-on-rope.md
