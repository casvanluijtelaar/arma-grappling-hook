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

## The gap

A rope walk state is played on a unit with no hold on its machine, from the start of the state, wherever `PLAT-04-own-states` plays the states and wherever `agh_fnc_srvAnim` and `agh_fnc_clAnim` show a remote climber's state on another machine with `switchMove [move]`. If that first play is what starts it, a machine that has seen another climber walk the wall may draw its own turned walks, and the remote climber's, with the feet off the wall after a loop. The setups this machine runs show none of that: `PLAT-04-own-states` is the only test that plays a walk with no hold, and the two-player setups run on another machine (DEF-07).

## Options

1. Put the walk back a loop without `switchMove` to the same state: switch between two states of the same walk, or between paces, so each loop starts as a change of state, which the tests show draws the place it is put at.
2. Lay each walk out as a looped state per row, so no loop is put back by the mod.
3. Find in the engine what the first play of a state with no hold keeps, and play each rope state once at load in the way that keeps the right pose.
4. Play the states of `PLAT-04-own-states` on a machine or session of their own.

## Recommendation

Option 1, after a test on a two-player setup shows whether a watcher's machine starts it: it keeps the animation files and needs no knowledge of the engine's inside. Option 4 only hides it.

## Acceptance criteria

- `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` passes after `backend/anims/PLAT-04-own-states` in the same session, and in G3 run as a whole.
- On a two-player setup, after p2 has seen p1 walk the wall facing it, p1 and p2 each walk turned 60° and 113.69° to both sides with a foot within 0.16 m of the face throughout, as each machine draws them.
