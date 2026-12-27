---
type: Deferred
title: A rope walk first played outside a hold
description: "Keeping a climber's feet on the wall through every loop of a turned walk once a rope walk state was played on a unit with no hold earlier in the game session, which sends the walk's loop back to the pose of the climber facing the wall, its feet up to 1.1 m off the wall, for the rest of the session on that machine."
id: DEF-12
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-19T13:50:00+01:00 }
---

# A rope walk first played outside a hold

## Summary

CLB-03 promises that the feet stay on the wall at every turn the climber can make there, and `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` holds a foot within 0.16 m of the face through each walk. The test passes alone, after the tests of `backend/climb` and after its own copy that walks facing the wall first. It fails every time it runs after `backend/anims/PLAT-04-own-states` in the same game session: in G3 of M17 (`r-20261219-092909-1`, `r-20261219-102816-7`, `r-20261219-134145-39`) and in 9 of 9 runs of the two alone, 2026-12-19. The gate round of M17 found where it starts, and found no change in the mod that removes it in the time it had.

## Current behaviour

In `sp-cba`, on rope A of the climb scene, the MX in hand, turned 60° or 113.69° right of facing the wall, p1 walks to either side in `agh_rope_side_left_rfl_071` or `agh_rope_side_right_rfl_071`. The walk plays the frames of its turn's row, and 1.5 s in, at the end of the row's loop, `agh_fnc_turnPose` puts the state back a loop in the same row, from place 0.2712 to 0.2420 at 60°. From that frame on, `getUnitMovesInfo` reads the place it was put at, and the drawn body is in another pose: the left toe in model space moves from x −0.47 to x +0.46, the pose at the start of the state's first row, facing the wall, and both feet are 0.8 m to 1.25 m off the face until the walk ends. The turns to the left, −60° and −113.69°, stay within 0.15 m.

What starts it, each in a fresh `sp-cba` session followed by the test:

| Played before the test | The test |
|---|---|
| Nothing | passes (`r-20261219-121116-22`) |
| `PLAT-04-own-states` whole | fails (`r-20261219-120049-19`, `r-20261219-122625-24`) |
| Its first step alone, the read of the config | passes |
| Its third step alone, the AI soldier beside a placed rope | passes |
| Its second step alone, every rope state played on p1 with `switchMove` until every machine sees it | fails (`r-20261219-131014-32`) |
| The same, the rifle's side walks only | fails (`r-20261219-131726-34`) |
| The same, `agh_rope_side_left_rfl_071` only, played two frames from place 0 | fails (`r-20261219-132050-35`) |
| The same, put with `switchMove [state, 0, 1, false]`, the form `agh_fnc_holdAnim` uses | fails (`r-20261219-132627-36`) |
| Every rope state played on a unit of its own made on p1, not p1 | fails (`r-20261219-133757-38`) |
| Every rope state put on p1 for one frame each, from SQF | passes (`r-20261219-123632-27`) |
| The test itself, then `PLAT-04-own-states` | the test passes again |
| A copy of the test that walks facing the wall before it walks turned | passes (`r-20261219-132930-37`) |

Once started it holds for the rest of the session, whichever unit played the walk: the test fails again on each later run in the session.

The readings above are of 2026-12-19, at a sideways speed of 0.5 m/s. On the mod of 0.1.0 (`28a7c76`), at 1.2 m/s and with the test's rope in the middle of the face, the test passes after `PLAT-04-own-states` in the same session, one run of one (`r-20261227-160204-2`, 2026-12-27). What in the mod between the two dates bears on it is not known, and G3 as a whole has not run with the test in that form.

## The gap

A rope walk state is played on a unit with no hold on its machine, from the start of the state, wherever `PLAT-04-own-states` plays the states and wherever `agh_fnc_srvAnim` and `agh_fnc_clAnim` show a remote climber's state on another machine with `switchMove [move]`. If that first play is what starts it, a machine that has seen another climber walk the wall may draw its own turned walks, and the remote climber's, with the feet off the wall after a loop. No test shows that: `PLAT-04-own-states` is the only test that plays a walk with no hold, and no test on the two-player setups (DEF-07) has a climber walk the wall while another machine watches.

A change of state does not hold it either. Each of these was tried on 2026-12-19, in `sp-cba` after `PLAT-04-own-states`, on the mod as built otherwise:

| Change in the mod | The test |
|---|---|
| `agh_fnc_turnPose` puts the walk back a loop, or into another row, through `agh_rope_hold` in the same frame: `switchMove ["agh_rope_hold"]`, then the walk at its place | the turns to the right pass; turned −60° the feet are 0.53 m and 0.63 m off, turned −113.69° 1.22 m and 1.28 m (`r-20261219-142831-1`, again `r-20261219-144146-1`) |
| `agh_fnc_turnPose` puts it back in the same state, blended, the third value of `switchMove` 0 | the climb down turned 60° has the feet 0.72 m off (`r-20261219-143509-1`) |
| The first, and `agh_fnc_holdAnim` also changes from one rope state to the next through `agh_rope_hold` | turned 60° to the right 0.43 m; turned −60° and −113.69° as the first (`r-20261219-144542-3`, in the session of the run before, after a mission restart) |

With the first change, a frame-by-frame record of the walk turned −60° shows the loops put back drawn right, and the feet off in the frames as the walk starts: `agh_fnc_holdAnim` changes from `agh_rope_down_rfl_050` at place 0.7876 to `agh_rope_side_left_rfl_050` at 0.7882, and the drawn left toe is at x −0.39 in model space, the pose of a turn to the right, where the row's pose has it at +0.53. A state the mod puts at a place, by a change of state or in the same state, is drawn at another place of it in some frames once a walk was played with no hold; which frames differs with the way it is put. None of the changes was kept, and `agh_fnc_srvAnim` and `agh_fnc_clAnim` were left as they are, as no change on the climber's own machine held.

## Options

1. Put the walk back a loop without `switchMove` to the same state: switch between two states of the same walk, or between paces, so each loop starts as a change of state. Tried through `agh_rope_hold` and with a blend, as above: neither holds; a change between two paces of the same walk is untried.
2. Lay each walk out as a looped state per row, so no loop is put back by the mod.
3. Find in the engine what the first play of a state with no hold keeps, and play each rope state once at load in the way that keeps the right pose.
4. Play the states of `PLAT-04-own-states` on a machine or session of their own.

## Recommendation

Option 2. Option 1's changes of state through another state and with a blend do not hold, which leaves the walk with no place the mod puts it at once it loops: a looped state per row of each walk, laid out by `tools/anim_poses.py` as it lays out the rows (`docs/animations.md`), plays its loop by itself, and the mod puts a walk at a place only as it starts. A test on a two-player setup (DEF-07) then shows whether a watcher's machine starts it through `agh_fnc_srvAnim` and `agh_fnc_clAnim`; the machine that holds the checkout runs those setups (DEF-07). Option 4 only hides it.

## Acceptance criteria

- `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` passes after `backend/anims/PLAT-04-own-states` in the same session, and in G3 run as a whole.
- On a two-player setup, after p2 has seen p1 walk the wall facing it, p1 and p2 each walk turned 60° and 113.69° to both sides with a foot within 0.16 m of the face throughout, as each machine draws them.
