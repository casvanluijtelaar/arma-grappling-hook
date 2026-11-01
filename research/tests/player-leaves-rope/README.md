---
type: Research
title: "Engine test: letting go, falling unconscious and dying on a rope"
description: "Measures fall damage after letting go at 2 to 30 m, and what happens to a held player who falls unconscious, dies or is hurt."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: letting go, falling unconscious and dying on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05]: how much damage the engine deals for a fall after a unit held by `attachTo` or by `setVelocityTransformation` is let go at a given height (CLB-02 wants normal fall damage), whether a release while sliding adds damage, and what a unit held by `attachTo` does when it falls unconscious, dies, or is hurt (CLB-05).

## Record

- Game version (logged), date.
- Mods: none. Optional second run with CBA_A3 and ACE3 (versions) to see ACE's medical damage for the same falls.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer; its `init.sqf` runs `leave.sqf` at mission start and ends the run. Agents, not the player, are held and dropped, so a death does not end the test.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test player-leaves-rope -Setup sp -Mods @()
```

1. A row of agents hangs at 2 to 30 m for 3 s, then all are let go together. Two more agents at 8 m are held by `setVelocityTransformation`; one is released at rest, one with 3 m/s downward speed.
2. Then three agents are held at 6 m: one is made unconscious, one is killed, one has its legs hurt.
3. How the three look on the rope is the user's in-game check, done in a manual run:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test player-leaves-rope -Setup sp -Mods @() -Manual"
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test player-leaves-rope -Setup sp -Mods cba,ace -Manual"
```

`manual.sqf` gives the player scroll actions: three agents hung 6 m up 10 m ahead that become unconscious, killed and hurt in the legs 3 s later; the player hung 6 m up; the player falling unconscious while hung (vanilla `setUnconscious`, or `ace_medical_fnc_setUnconscious` when ACE medical is loaded) and waking after 20 s; and the player killed while hung, which ends the mission. Once the player is held, the scroll menu is not available, so letting go is a debug-console line (Local Exec):

```
detach player; player switchMove [""]; deleteVehicle AGHT_leaveHelper; AGHT_leaveHelper = nil;
```

## Expected

- Damage grows with height; the wiki documents no formula, so the numbers are the result.
- Unknown: whether an attached unit that becomes unconscious or dies stays attached (ragdoll on a helper), and whether `HandleDamage`/`Hit` fire for fall damage.

## Result

| Height (m) | Damage (attach) | Legs | Alive |
|---|---|---|---|
| 2 | 0 | 0 | yes |
| 3 | 0.005 | 0.10 | yes |
| 4 | 0.012 | 0.23 | yes |
| 5 | 0.018 | 0.37 | yes |
| 6 | 0.022 | 0.44 | yes |
| 8 | 0.032 | 0.65 | yes |
| 10 | 0.042 | 0.85 | yes |
| 12 | 0.049 | 0.99 | yes |
| 15 | 1 | 1 | no |
| 20 | 1 | 1 | no |
| 30 | 1 | 1 | no |

| Check | Observed |
|---|---|
| 8 m via svt, at rest: damage | 0.031, legs 0.63 (attach at 8 m: 0.032, legs 0.65) |
| 8 m via svt, sliding 3 m/s: damage | 0.035, legs 0.70 |
| Fall damage fires `HandleDamage` / `Hit` | both, for every fall that did damage (3 m and up, fatal ones included; none for 2 m): `HandleDamage` 15 times per fall, one per hit point and the whole body, with no source; `Hit` once per fall |
| Unconscious while attached: stays attached? looks | stays attached at 6 m, `lifeState` `INCAPACITATED`, animation still `LadderCivilStatic`; looks: user's check |
| Killed while attached: stays attached? looks | stays attached at 6 m, `DEAD`, animation `DeadState`; looks: user's check |
| Hurt legs while attached: stays, lifeState | stays attached, `HEALTHY`, `LadderCivilStatic` |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

Notes: leg damage rises about 0.1 per metre from 3 m and reaches 0.99 at 12 m; the next height tried, 15 m, kills. Overall `damage` stays under 0.05 for every fall that is survived. Agents (`B_Soldier_F`) without ACE.

### Manual run: how a held unit looks unconscious, dead or hurt

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the manual run above. Units are held by `attachTo` a hidden helper 6 m up, in `LadderCivilStatic`. The quotes are theirs. The run's log lines are in [manual-2026-11-01-vanilla.txt](manual-2026-11-01-vanilla.txt).

| Case | Observed | Logged |
|---|---|---|
| Agent made unconscious (`setUnconscious`) | fell, and lies "on the ground, straight below where they fell"; it looks "a bit glitchy": the body is not drawn, only the head (seen from inside), the rifle and a hand, over a full-body shadow | still attached to its helper 2 s later, `INCAPACITATED`, `laddercivilstatic` |
| Agent killed (`setDamage 1`) | the same as the unconscious agent | still attached, `DEAD`, `deadstate` |
| Agent with legs hurt (`HitLegs` 0.6) | "still hanging" | attached, `HEALTHY`, `laddercivilstatic` |
| Player made unconscious, vanilla | "I was in the ladder pose, fell to the floor, still being able to see my surroundings, and seeing myself ragdoll" | attached, `INCAPACITATED`, `laddercivilstatic` |
| Player wakes 20 s later | "I shoot back up to the place where I was hanging before, but not in an animation, and there I am stuck now, can't move or look around"; detaching by the console line freed them | attached, `HEALTHY`, `unconsciousoutprone` |
| Player killed | "fell to the ground, screen went black, mission ended" | `-autotest` ended the mission with `EndMode = KILLED` and closed the game |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-11-01 · Setup: singleplayer.

The same run with CBA_A3 and ACE3 loaded; its log lines are in [manual-2026-11-01-ace.txt](manual-2026-11-01-ace.txt). Observed by human:casvanluijtelaar.

| Case | Observed | Logged |
|---|---|---|
| Agents: unconscious, killed, legs hurt (the same engine commands as above) | "similar, left and middle fell down, right stays up". The two that fell lie prone on the ground with the whole body drawn (described from a screenshot and confirmed by the user) | as without ACE: all three still attached, `INCAPACITATED`, `DEAD`, `HEALTHY` |
| Player made unconscious by `ace_medical_fnc_setUnconscious` for 20 s | "fell down, screen went black, after a while screen came back and was in the air stuck, like before. I can shoot but not move or look"; detaching by the console line freed them | attached, `INCAPACITATED`, `laddercivilstatic`, both 3 s and 23 s after; ACE kept the player unconscious past the 20 s asked for |
| Player killed | not run: it ends the mission, and the vanilla run showed it | — |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997), ACE3 (463939057), as subscribed on 2026-11-01 · Date: 2026-11-01 · Setup: singleplayer.

[^eng05]: research/05-engine-player-on-rope.md
[^r14]: research/14-test-automation.md
