---
type: Documentation
title: The past faults and the check that catches each
description: "Each closed finding against the mod, with the fault in one line and the check that fails if it returns, and what a check cannot show of it."
---

# The past faults and the check that catches each

Each row is a fault the mod once had. The finding holds the measurements; the check carries the finding's ID as a tag, so `shakedown run --tag M02-008` runs it. An exact cost, speed or distance is the backend's to test.

## The throw and the edge

| Finding | The fault | The check |
|---|---|---|
| M01-004 | Hooks at a railed flat roof, a tower platform and a rock lip missed | `m01/US-025-thirty-throws-at-the-kinds-of-edge`: 30 throws, straight and at 45 degrees, on the top and on the face, at most 2 misses, and at most 1 of a kind of edge |
| M01-005 | A hook on a balcony's floor behind its parapet missed 17 of 18 times | The same: four throws touch the floor about 0.3 m behind the parapet of `Land_i_House_Big_02_V1_F`, two flat and two lobbed over it, on both balconies. Two of them that miss fail the check |
| M01-007, M17-005 | Certain throws at the patrol tower's platform missed every time | The same, `Land_Cargo_Patrol_V1_F` |
| M06-017 | Hooks at the front of a balcony's floor, in a strip less than 0.01 m high, missed | The same throws at the balcony. So thin a strip is hit by the backend's full set, not by a sample of 30 |
| M01-006 | About once in 200 throws on a dedicated server the hook was neither caught nor missed, and gone | Every check that throws fails on a throw left undecided. So rare a fault shows over many runs, not in one |
| M06-002 | On a dedicated server the same throw at a lip caught or missed by chance | `m17/US-076-another-player-sees-one-hook-and-one-rope`: one throw made five times catches five times |

## The hook and its rope in the air

| Finding | The fault | The check |
|---|---|---|
| M17-001 | The loose rope trailed up to 6.8 m behind its hook on the thrower's machine | `m01/US-001-US-076-a-throw-catches-and-its-rope-is-up`, every drawn frame of a throw and a shot |
| M06-001 | Another player saw the hook fly up to 6.2 m ahead of its rope | `m17/US-076-another-player-sees-one-hook-and-one-rope`, every frame p2 draws |
| M06-015 | A hook that caught vanished short of the lip and showed on it in the next frame | Both of these: one hook shows in every frame |
| M06-005 | The hidden end of the loose rope had an inventory that took items in | `m01/US-001-US-076-a-throw-catches-and-its-rope-is-up` |

## The shot from a launcher

The user found this fault in their look at M07 of 2026-12-30, and it has no finding: `docs/milestones/m07.md`, "The user's look", and `docs/grapple-round.md`, "Fired and not thrown", hold the measurements.

| Requirement | The fault | The check |
|---|---|---|
| GL-01 | The game threw a loaded 40mm round by hand: the weapon key passed over the launcher, p1 played the hand grenade's throw, and a shot right after a load went far off the aim | `m07/US-002-a-round-from-a-grenade-launcher`: from each kind of launcher, fired in the first frame the game allows and with no aim set by the check, no throw is played and the round leaves within 2° of p1's view; loaded, it is none of p1's throwables. `m17/US-028-the-gun-is-empty` holds the same of the grapple gun's round. The press of the weapon key is the user's |

## The climb

| Finding | The fault | The check |
|---|---|---|
| M00-006 | A respawned player had none of the mod's actions | `m03/US-053-rope-actions-after-i-respawn`: dies on the rope, respawns, has them |
| M02-002 | A climber's drawn hands and feet were up to 0.21 m inside the wall | `m02/US-066-walk-the-wall`, `m02/US-067-push-off-the-wall`, `m02/US-072-stopped-by-what-is-in-the-way`: the drawn joints in every frame |
| M05-002 | A boot went 2 to 4 cm into the wall as the legs came up to it | `m02/US-072-stopped-by-what-is-in-the-way`: rays inside the wall against the climber's own body |
| M02-008 | Climb over at a window 1.4 m high, with room to crouch, was refused | `m02/US-007-US-023-climb-to-the-top-and-over` |
| M06-011 | At the rope's foot a low top was not offered where the edge drop allows it | The same |
| M02-014, M17-006 | Passing a ledge, the climber was pushed aside, or held under it | No check fails on the game's own collision pushing the body out of a ledge: the backend's to test (below). `m02/US-072-stopped-by-what-is-in-the-way` fails on a climber moved aside at a sill, 0.1 m or more along the face; `m14/US-069-over-a-lower-roof-part-by-part`: from one part of the rope to the next |
| M05-003 | Got on while a weapon switch still played, the climber could not fire | `m05/US-008-use-my-weapons-on-the-rope` |
| M06-016 | A climber's feet left the wall while they turned fast | `m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn` |
| M17-011 | Released at the wall, the motor's climber rose and sank back before holding still | `m17/US-003-up-by-motor` |
| M06-003 | After a walk along the wall other players drew the rope 3 m from the server's | `m03/US-057-US-073-watched-by-another-player` |
| M02-001, M02-010, M02-013 | Knocked unconscious on a rope, a player was flung off the wall | `m02/US-020-US-032-shot-at-on-the-rope`: in every frame until it wakes, the body is within 1 m across the ground of where it hung |
| M02-006 | A push off swung back short of an opening below the climber | `m02/US-070-swing-in-and-let-go-inside` |

## The broken rope, the text and the cost

| Finding | The fault | The check |
|---|---|---|
| M03-001 | In singleplayer the hook of a destroyed anchor lay inside the wall, out of reach | `m03/US-050-the-rope-breaks` |
| M06-006 | The gun's description said it ties you to its rope | `m06/US-063-US-082-what-the-page-says-is-there` |
| M06-010, M06-012 | Among 20 ropes a climb, and the look for a top at the rope's foot, took too long | `m06/US-065-ropes-at-rest-cost-nothing`, with wide bars |

## What was shown to fail

A check that has never failed may hold nothing. Each of these failed on a fault staged from the check's side, in a copy that is not in the suite:

- **M01-005**: the judge, fed the 30 throws of a run with two of the four behind the parapet turned to misses, fails on that kind, 2 against 1, though the whole has only 2. With one turned it passes.
- **M02-001, M02-010, M02-013**: the unconscious body, pushed off the wall by a force, comes down 3.4 m from below where it hung, against 1 m. A sound fall reads 0.25 to 0.3 m.
- **GL-01**, on the mod of 17c8cf4, which has the fault itself: `m07/US-002-a-round-from-a-grenade-launcher` fails on the first launcher, with the hand grenade's throw played, the round 0.72 s after the load and 43° off p1's view. A sound round leaves after 0.2 s, 0.3 to 0.6° off.
- **M06-015**: at open ground, three frames with no hook, three with two, and a laid rope whose hook never shows each fail.

**M02-014 and M17-006 could not be shown.** The rope lies over a sill (ROPE-10), so the climber hangs 0.7 m out from the sill's front and their body never reaches into it, 0.3 m or 0.5 m deep. A sill beside the rope reaches the body, but with the game's collision with it turned back on in every frame, nothing pushed the climber, so a pass there would show nothing.

## Closed findings that ask for no check here

- **What other machines draw of a swing** (M02-007, M02-011, M02-012): DEF-08 holds them, with two checks of its own (`m02-suite.md`).
- **The contract dropped the bar**: M17-008 and M17-009, which held the mod's own drawn loose rope. The loose rope is the game's rope, and no bar holds where its free part starts or lies. M02-003, a slide that ended on a ledge the rope runs through: CLB-16 stands the climber on such a ledge, off the rope.
- **An exact speed or place**, the backend's to test: M02-004 and M02-005, the pace of a wall walk, and M02-009, where a climber comes to rest after one.
- **A document or a check was at fault, not the mod**: M05-001, M06-007, M17-010, M17-012 to M17-015.
