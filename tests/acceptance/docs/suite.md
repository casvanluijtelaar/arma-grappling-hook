---
type: Documentation
title: The checks by story
description: "The 49 checks of the acceptance suite, one for each story or course of play, with the past faults each catches, and the stories no check holds and why."
---

# The checks by story

One check plays one story from start to finish as a player meets it, and holds the story's main promise and the faults once found there (`regressions.md`). A course of play that tells several stories is one check, tagged with each. Exact speeds, distances and costs are the backend's to test. A check names its stories in its file name and its tags, and lies in the folder of the milestone that brought its story.

## In singleplayer

Each runs in `sp-cba`; those where ACE changes the outcome name `sp-cba-ace` too.

| Check | Stories | What it plays | Past faults it catches |
|---|---|---|---|
| `m00/US-009-US-064-let-go-and-fall-as-the-game-does` | US-009, US-064 | Let go by key and by menu at 2, 3 and 15 m, each fall against the game's own from the same height | |
| `m01/US-001-US-076-a-throw-catches-and-its-rope-is-up` | US-001, US-076 | Throws at a roof, every drawn frame read: one hook, one rope, the cling once, the rope up within 1 s, the hook gone from the inventory | M17-001, M06-015, M06-005, M01-006 |
| `m01/US-025-thirty-throws-at-the-kinds-of-edge` | US-025 | 30 real throws spread over the edges of ROPE-03, four of them behind a balcony's parapet: at most 2 misses, and at most 1 of a kind of edge | M01-004, M01-005, M01-007, M17-005, M06-017 |
| `m01/US-025-a-hook-with-no-edge-falls-with-its-rope` | US-025 | Hooks at a slope, a person, a tree, a bush, a vehicle and a fence | M01-006 |
| `m01/THR-01-a-throwable-with-the-launch-speed` | US-001 | The hook in the game's own throwable selection, and its speed | |
| `m02/US-005-place-a-hook-and-climb-down` | US-005 | Place at a roof's edge, get on, climb down, stand; the choice that comes as p1 walks up to the edge and goes as it walks away, the length p1 chooses of two, and a hook thrown, taken back and placed | |
| `m02/US-006-climb-hold-and-change` | US-006 | Up, hold, down, hold, slide, at any point | |
| `m02/US-007-US-023-climb-to-the-top-and-over` | US-007, US-023 | To the top and over, with room, without, and into a low opening | M02-008, M06-011 |
| `m02/US-014-every-rope-key-does-its-move` | US-014 | The eight keys, one bound anew | |
| `m02/US-020-US-032-shot-at-on-the-rope` | US-020, US-032 | Hit in the leg, the rope shot at, a blast; knocked out, p1 comes down within 1 m of below where it hung | M02-001, M02-010, M02-013 |
| `m02/US-022-out-of-stamina-halfway-up` | US-022 | Out of stamina: no way up, still down and off | |
| `m02/US-024-the-rope-ends-above-the-ground` | US-024 | Held at the end, let go from there | |
| `m02/US-027-no-edge-to-place-on` | US-027 | Where there is no edge Place hook is not in the menu; chosen as p1 leaves an edge, it is refused | |
| `m02/US-066-walk-the-wall` | US-066 | Both ways, released, and while climbing | M02-002 |
| `m02/US-067-push-off-the-wall` | US-067 | Straight, to the side, bounding down, with no wall | M02-002 |
| `m02/US-070-swing-in-and-let-go-inside` | US-070 | In, let go, stand inside, unhurt; let go on the way out, outside | M02-006 |
| `m02/US-071-step-off-to-the-side` | US-071 | Walk the wall to a ledge beside the rope | |
| `m02/US-072-stopped-by-what-is-in-the-way` | US-072 | The wall on the swing back, a corner, a vehicle | M02-002, M05-002, M02-014, M17-006 |
| `m02/US-074-a-long-frame` | US-074 | Long frames in a climb, a slide and a swing | |
| `m03/US-050-the-rope-breaks` | US-050 | The anchor destroyed, and deleted | M03-001 |
| `m03/US-052-the-mission-removes-the-actions` | US-052 | Actions removed, the menu hidden: the keys work | |
| `m04/US-013-the-shot-and-who-hears-it` | US-013 | The shot's reach to the AI, the landing's silence | |
| `m04/US-018-the-rope-is-too-short` | US-018, US-015 | An edge 19 m off, with the hook of 15 m and the hook of 30 m; the gun with its rope set to 15 m, and at 100 m | |
| `m05/US-008-use-my-weapons-on-the-rope` | US-008 | Switch, turn, aim, fire, reload, holding still and climbing | M05-003 |
| `m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn` | US-008 | Turns at three speeds, in `dedicated-hc-cba` too | M06-016 |
| `m06/US-048-nothing-takes-me-off` | US-048 | A sill at the feet, a stutter, every call blocked; a mission's vehicle takes the climber off | |
| `m06/US-065-ropes-at-rest-cost-nothing` | US-065 | What runs with ropes and hooks at rest, and a climb among twenty | M06-010, M06-012 |
| `m06/US-063-US-082-what-the-page-says-is-there` | US-063, US-082 | Names and settings as the documents say; what is gone is gone | M06-006 |
| `m07/US-002-a-round-from-a-grenade-launcher` | US-002 | The 40mm round from every kind of launcher the moment it is loaded, at an edge beyond a throw, taken back, and fired again over open ground at 45°, in `dedicated-hc-cba` too | the round thrown by hand |
| `m07/US-015-US-038-four-hooks-in-the-arsenal-and-crates` | US-015, US-038 | The Arsenal's lists; out of a crate, in a saved kit; what release 0.1.0 handed out | |
| `m14/US-069-over-a-lower-roof-part-by-part` | US-069 | A thrown rope over a roof and a lower one: each part climbed | M17-006 |
| `m14/US-083-over-a-wall-with-a-part-on-both-sides` | US-083 | Over a thin wall: up one side, down the other | |
| `m17/US-003-up-by-motor` | US-003 | The gun in hand and put away halfway | M17-011 |
| `m17/US-017-US-078-the-gun-s-hook-comes-back` | US-017, US-078 | A shot with no edge and one past its rope's length, the round taken back and fired again | |
| `m17/US-028-the-gun-is-empty` | US-028 | Empty, loaded, fired the moment it is loaded, empty; what the gun does not take; its round taken out | |
| `m17/US-080-onto-a-ledge-off-the-rope` | US-080 | Down onto a ledge under the rope: standing, off, the rope free | M02-014 |

## For more than one machine

| Check | Stories | Setup | What it plays | Past faults it catches |
|---|---|---|---|---|
| `m01/US-061-forged-landings` | US-061 | `dedicated-hc-cba` | Landings a modified client makes up | |
| `m03/US-011-US-019-US-026-a-rope-shared` | US-011, US-019, US-026 | `dedicated-two-cba` | Another player on it, then free, then taken | |
| `m03/US-034-forged-requests-for-another-player` | US-034 | `dedicated-two-cba` | A modified client asks for another's rope and unit | |
| `m03/US-036-two-players-ask-at-once` | US-036 | `dedicated-two-cba` | One gets it, the other is told | |
| `m03/US-053-rope-actions-after-i-respawn` | US-053 | `dedicated-hc-cba` | Death on the rope, respawn, the actions | M00-006 |
| `m03/US-029-US-031-a-player-leaves` | US-029, US-031 | `dedicated-two-cba` | The holder leaves, who also put the rope up | |
| `m03/US-057-US-073-watched-by-another-player` | US-057, US-073 | `dedicated-two-cba` | A climb, a walk and a push off as another sees them; a swing out of bounds | M06-003 |
| `m03/US-030-US-046-a-late-joiner-uses-the-rope` | US-030, US-046 | `dedicated-late-cba` | Sees the ropes and hooks that are there and climbs one | |
| `m06/US-054-blocked-calls` | US-054 | `dedicated-hc-cba` | The whitelist, and calls that never arrive | |
| `m06/US-065-twenty-ropes-keep-the-frame-rate` | US-065 | `dedicated-two-cba` | Twenty ropes and two climbers | |
| `m17/US-076-another-player-sees-one-hook-and-one-rope` | US-076 | `dedicated-two-cba` | A throw and a shot as another sees them, one throw made several times | M06-001, M06-002, M06-015 |

Two checks more, `m02/US-070-swing-in-through-an-opening` and `m02/US-074-a-long-frame-does-not-fling-me`, wait on DEF-08 with the tag `DEF-08` in place of their milestone's: what the server and a headless client draw of a swing.

## Without a check

| Story or part | Why |
|---|---|
| US-059, the hint for the rope keys | A script cannot read a hint on the screen. The user looks at it at G7 |
| US-081, and the texts of US-063 and US-082 | Documents and pictures, read by the test developer and looked at by the user before a release |
| US-029 and US-031 where a game crashes | A check cannot crash a game (`plan/deferred/05-a-crash-a-check-can-cause.md`). A player who disconnects stands for it |
