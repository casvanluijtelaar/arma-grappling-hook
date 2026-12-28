---
type: Documentation
title: The faults a new check must still catch
description: "Each closed finding against the mod whose check is deleted until M14's test round, with the fault in one line and what a new check must show so that it fails if the fault returns."
---

# The faults a new check must still catch

M14's test round writes one check for each story and takes this list as input. Each row is a closed finding against the mod whose check is deleted. The finding holds the measurements. Where M14 changes the promise a row rests on, the spec as it stands decides what the check asks for.

The deleted checks, their helpers and how they read the game are in git at `3ae8235`: `tests/acceptance/`, `tests/_lib/` and `tests/acceptance/docs/`, of which `m01-suite.md` has how a lip is found and which touches are judged, and `m17-suite.md` how a loose rope, a hook in flight and a ledge under the feet are read.

## The throw and the edge

| Finding | The fault | What a new check must show |
|---|---|---|
| M01-004 | Hooks at a railed flat roof, a tower platform and a rock lip missed, up to every throw at a kind of rock | Real throws from straight on and 45 degrees either way at `Land_Cargo_HQ_V1_F`, `Land_Cargo_Patrol_V1_F`, `Land_Cargo_Tower_V1_F` and the sheer rocks of ROPE-03, onto the top and onto the face below the lip: each kind catches at ROPE-03's bar |
| M01-005 | A hook on a balcony's floor behind its parapet, 0.93 m high, missed 17 of 18 times | Throws that touch the floor 0.3 m behind the parapet of `Land_i_House_Big_02_V1_F`, on both balconies, catch |
| M01-006 | About once in 200 throws on a dedicated server the hook was neither caught nor missed, and gone | Every throw of a check, however it ends, is decided within 8 s and leaves a rope or a hook; a throw left undecided fails the check. Rare, so every check that throws counts it |
| M01-007 | Two throws at the middle of the patrol tower's south platform, 45 degrees either side, missed every time | That lip is thrown at from 45 degrees. The finding's two touches met a beam beside the ladder hatch, where ROPE-03 gives no top, so such a touch is not judged: the check throws where there is floor under the hook's way back from each side |
| M17-005 | A hook touching the patrol tower's platform 0.09 m behind the lip missed | Straight throws at `Land_Cargo_Patrol_V1_F` from the west onto the platform's top catch. The finding's second throw, over the open north window, touched no edge and is not judged |
| M06-002 | On a dedicated server the same throw at a lip caught or missed by chance | The same throw onto a VR block's top 0.19 m behind the lip and at the top edge of `Land_Cargo20_military_green_F`, made several times on a dedicated server, catches every time |

## The hook and its rope in the air

| Finding | The fault | What a new check must show |
|---|---|---|
| M17-001 | The loose rope trailed up to 6.8 m behind its hook on the thrower's machine | In every frame the thrower's machine draws of a throw and of a shot, the drawn hook is within 0.3 m of where its rope is drawn to start |
| M06-001 | Another player saw the hook fly 0.6 m to 6.2 m ahead of its rope | The same bar in every frame a second player's machine draws, for a throw and for a shot |
| M06-015 | A hook that caught vanished up to 1.7 m short of the lip and showed on it in the next frame | In every frame of a catch, thrown and fired, one hook shows; the last frame in flight lies within 0.5 m of the touch, and only then does the hook on the lip show. On a second player's machine too |
| M06-005 | The hidden end of the loose rope had an inventory that took items in | `agh_loose_end` has `maxLoad` 0 and `canAdd` false for a magazine, a weapon, an item and a backpack, while the missed hook's holder beside it takes each |

## The climb

| Finding | The fault | What a new check must show |
|---|---|---|
| M00-006, in part | A respawned player had none of the mod's actions. `CTL-02-2` and M03's `US-053` still hold it; the deleted `CTL-02-3` held a player who dies on the rope | After a death on a rope the new unit carries the actions, is on no rope on its own machine and on the server, and is not offered "Let go of the rope" |
| M02-002 | A climber's drawn hands and feet were up to 0.21 m inside the wall | At rest, through a push off and through a wall walk with its swing back, no drawn joint of the hands, feet, head, pelvis or chest is inside the face, in every frame. The unit's own position does not show it |
| M05-002, in part | A boot went 2 to 4 cm into the wall as the legs came up to it. M05's `US-072-1` still holds the boots | As M02-002; the joints lie inside the boot, so they do not show it alone |
| M02-008 | Climb over at a window 1.4 m high, with room to crouch, was refused with `noRoom` | At a window too low to stand in and high enough for the room to climb over, climb over takes the climber in, crouched on the sill |
| M02-014 | Passing a ledge the rope runs through, the climber was pushed 0.3 m out of it sideways | Going down onto a ledge under the rope, the feet stay within 0.1 m of the rope's line across the ground, in every frame until the climber stands on it |
| M17-006 | Climbing down off such a ledge, the climber was pushed 0.17 m aside and held under it for 2 s | On the part of the rope below a ledge, climb down held takes the climber down without a stop, within 0.1 m of the rope's line |
| M17-011 | Released at the wall, the motor's climber rose 4.5 cm and sank back before holding still | With the gun in hand, from the release of climb up, the feet move less than 0.05 m in the second after the climber is `HOLDING` |
| M06-011 | At the rope's foot a low top was not offered where the edge drop allows it | With `agh_edgeDrop` at 0.5 m, climb over is offered beside a 1 m high top with the feet 0, 0.2 and 0.4 m above the ground, and at the default drop at none of them |

M02-003, a slide that ended on a ledge the rope runs through, asks for nothing: CLB-16 stands the climber on such a ledge, off the rope.

## The broken rope, the text and the cost

| Finding | The fault | What a new check must show |
|---|---|---|
| M03-001 | In singleplayer the hook of a destroyed anchor lay 0.34 m inside the wall, out of reach | A rope whose anchor is destroyed with `setDamage 1`, and one whose anchor is deleted, each leave their hook at the foot of the face, out from the lip over the drop. In `sp-cba`, where the fault showed |
| M06-006 | The gun's description said it ties you to its rope | The text of `agh_gun` shown in the inventory has no word of a tie |
| M06-010 | Among 20 ropes a climb ran over 1 ms in every frame | On the climber's machine, among 20 ropes, the swing with its keep-out and the look for what the body is in stay within PERF-02's cost together. An exact cost is the backend's to test |
| M06-012 | With the edge drop at 0.5 m the look for a top at the rope's foot took over 6 ms among 20 ropes | At that drop, at the foot, with a low top in reach and with none, a look takes under 5 ms on average. An exact cost is the backend's to test |

## Closed findings that ask for nothing here

- **The contract dropped the bar**: M17-008 and M17-009, which held the mod's own drawn loose rope. The loose rope is the game's rope, and no bar holds where its free part starts or lies.
- **A document or a check was at fault, not the mod**: M17-010, M17-012 to M17-015.
