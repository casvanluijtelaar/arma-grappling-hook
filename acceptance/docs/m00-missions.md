---
type: Documentation
title: The M00 missions
description: "How the acceptance missions m00-keys, m00-let-go and m00-falls put a rope up, drive the climber and measure a let go against the game's own fall, and what building them learned about the game and the harness."
---

# The M00 missions

Three missions hold the checks of M00 (`acceptance/README.md`): `m00-keys` (the keybinds), `m00-let-go` (let go at the top and while climbing) and `m00-falls` (let go while holding, against the game's own fall). Each is `missions/common/` plus its own `acc_climber.sqf`, which includes `acc_base.inc.sqf` and `acc_rope.inc.sqf`, so the steps below are shared. Each runs in singleplayer and on a dedicated server with clients `p1` and `p2`, the late client `p3` and the headless client `hc1`; several run in one game start.

## What runs where

| Machine | File | Does |
|---|---|---|
| server | `initServer.sqf` | Creates the test building, a castle tower (`Land_Castle_01_tower_F`) at `[1300, 500]`; on a dedicated server logs `AGH_TEST|START|p3` once `agh_ropeCount` is above 0, waits for the climber and, if a rope went up, the watchers, and ends the mission. |
| `p1` (or the singleplayer machine) | `acc_climber.sqf` | The climber: every check but the watchers' lines of `US-009-1-freed` and `MP-01-drawn`; at each moment `MP-01-drawn` samples, it asks the server for its rope and waits until every machine with a player has compared its own. |
| server, in `acc_lib.sqf` | `acc_drawQ` handler | Answers a sample with the server's rope, `[anchor, [anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose` (`spec/07-tech-stack.md`, section 6.5), sent to every machine as `acc_drawA`. |
| `p2`, `p3` | `acc_watcher.sqf` | Record every `agh_holderChanged`; when the climber is done, log `US-009-1-freed` for what they saw. On each `acc_drawA`, `p1`, `p2` and `p3` log `MP-01-drawn` for their own `agh_ropeDrawn` against the server's rope (`acc_fnc_drawCompare` in `acc_lib.sqf`). |
| `hc1` | none | Runs nothing (`hasInterface` is false). |

## The climber's run

1. Reads the keybinds with `CBA_fnc_getKeybind` (`CTL-01-keys`, `CTL-01-defaults`). The default key mapping is `configFile >> "CfgDefaultKeysPresets" >> "Arma3" >> "Mappings"`, one entry per action; a key with one modifier is encoded as in `actionKeys`: the modifier's DIK code times 2^24 plus the key's DIK code.
2. Finds the tower's east lip by rays down every 5 cm from the middle of its top (about 18.3 m above the ground), stands 0.3 m short of it facing east, gives itself a backpack and `agh_placed_long`, and places the hook with `agh_fnc_placeHook`. The anchor is the argument of the first `agh_ropeUp`.
3. On a dedicated server, waits for `p2` before placing and for `p3` after, so both see every change of the holder.
4. Each case: stands on the top again (`setPosASL`) and rests there for 15 frames, gets on from the top with `agh_fnc_getOn` (`AT_TOP`, the feet about 16.4 m up), climbs down with `agh_fnc_setClimbInput` to the height (in `m00-falls`, for 2, 3 and 5 m, stands on the ground 0.8 m out from the line, gets on from below and climbs up instead), and lets go with `agh_fnc_letGo` or the let go key's handler. An `EachFrame` handler samples position, velocity and `agh_climbState` and the game's `time` from the let go until the player is `OFF` and 5 cm lower, or 1 s of game time has passed, with a 10 s ceiling. The player must be 5 cm lower within 0.2 s of when a free fall from its velocity would be: 0.3 s from rest, 0.63 s climbing up at 2 m/s, since a player who keeps the velocity they had rises for a moment first. "At once" is measured in game time: in a frame hitch at 13 frames a second, game time ran at a third of real time, and the player fell 5 cm in 0.14 s of game time but 0.40 s of real time.
5. The game's own fall from the same point: the same unit, healed, put at rest at the point it let go from with `setPosASL` and `setVelocity [0, 0, 0]`; a unit that died is replaced by a rifleman of the same class. Without ACE the game's fall is the same every time and one fall is the reference. With ACE a fall's wound is random and a fall from 8 m now and then kills, so only the leg damage is compared and the unit falls again until one fall matches the let go, at most ten times. A let go that none of the ten matches still passes when its leg damage lies within what they did: no more than the worst of them, and no wound only if one of them did none. From 8 m ACE gives the legs 0.95 nearly every time and 0.45 now and then, and ten falls can all miss the rare draw. A fall is compared only when both the let go and the game's fall have settled on the ground: two units left in the air both read no damage.

The height is the feet's height above the first surface below them (`lineIntersectsSurfaces`). A unit has settled when it is on a surface and slower than 0.2 m/s for 15 frames, with a 12 s ceiling. Cases that are not about damage run with `allowDamage false`.

## What building it learned

- A rifleman (`B_Soldier_F`) cannot carry a placed hook: its uniform and vest have no room for mass 35 or 66, so `addItem` adds nothing. The mission gives the climber a carryall.
- Of the buildings tried, standing 0.3 m to 1 m short of the first drop found walking east from the top's middle, the stand-in edge finder found an edge on the east lips of `Land_Castle_01_tower_F` and `Land_Cargo_Tower_V1_F`, and none on `Land_Offices_01_V1_F`, `Land_i_Shop_02_V1_F`, `Land_Hospital_main_F`, `Land_Airport_Tower_F` or `Land_VR_Block_04_F` (refused `noEdge`).
- A check calls the keybind's down and up handlers (indexes 3 and 4 of `CBA_fnc_getKeybind`'s result) with `[display, dik, shift, ctrl, alt]`, as CBA calls them on a key press; a handler that returns `false` passes the key through to the game.
- On a dedicated server, a unit moved with `setPosASL` reaches the server a moment later; a placement sent in the same moment put no rope up. Before each request the climber asks the server, by public variables, where it has the unit, and polls until it is within 0.1 m and 3 degrees.
- The game's `-autotest` ends a singleplayer mission the moment the player dies (`EndMode = KILLED`). Once a unit that may die has let go, the singleplayer machine's player becomes a spare rifleman on the ground with `selectPlayer`, so the falling unit lands as AI; afterwards the player is the climber again, or a new rifleman if the climber died. Without ACE an AI rifleman's fall damage is the player's (the 15 m fall kills both); with ACE the comparison stays within one kind of unit.
- ACE's medical gives a fall a random wound: from 5 m the legs read 0, 0.45, 0.5 or 0.95 over a few falls from the same point, and a 15 m fall ends dead or `INCAPACITATED`. ACE's full heal (`ace_medical_treatment_fnc_fullHealLocal`) takes effect over a few frames; the mission polls `lifeState` after it.
- The harness can end a game client before its last log lines are written out, so a line a client logs just before the end can be missing from `result.txt`. On a dedicated server every check line a client logs is therefore also sent to the server, which logs it with `reportedTo=server`, and the runner requires a line from each of `p1`, `p2` and `p3` for `US-009-1-freed` (`MultiplayerMachines` in the suite file).
- A rifleman made the player with `selectPlayer` right after it was created and moved to the top was once refused `outOfReach` 1.9 m from the anchor, from where the same request and every later one were accepted. The climber therefore rests on the top for 15 frames before each request, and a failed get on or descent logs the refusals, the state and the life state.
- Without ACE the game's own fall from one point is the same every time: 30 falls of the same unit at rest from a point 8 m up all read legs 0.625 and damage 0.031 (2026-11-03). One fall is therefore the reference without ACE. The let gos from that point read 0.616 to 0.622, and one in ten 0.683, which is finding M00-004.
