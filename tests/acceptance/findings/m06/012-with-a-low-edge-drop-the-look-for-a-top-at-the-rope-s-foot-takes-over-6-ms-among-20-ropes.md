---
type: Finding
title: "M06-012 With a low edge drop the look for a top at the rope's foot takes over 6 ms among 20 ropes"
description: "With the edge drop set to 0.5 m and 20 ropes up, a climber who holds at the rope's foot has the look for a top to step off onto take 6.2 to 6.6 ms on average, twice a second, against the 5 ms a look SPK-08 allows; at the default drop of 1.5 m it takes 1.0 to 1.1 ms."
id: M06-012
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/PERF-02-a-look-for-a-low-top-at-the-rope-s-foot-among-twenty-ropes]
stories: [US-065]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T10:25:00+01:00, note: "The look starts a walk to an edge only where something drops away, and stops at a budget of rays by the ropes near it, from where the next look goes on. Among 20 ropes a look takes 4.2 ms at most at drops of 0.5 to 5 m, at the foot and up the face; a top may there be offered 1 to 3.5 s after it comes in reach. backend/perf/PERF-02-the-look-for-a-top-among-twenty-ropes-stays-under-its-bar holds it and fails without it. The named check passes, r-20261227-084510-14 and r-20261227-091723-21, and so do those of M06-004 and M06-011. docs/climbing.md, Climbing over and stepping off; docs/milestones/m06.md." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T12:55:00+01:00 }
---

# M06-012 With a low edge drop the look for a top at the rope's foot takes over 6 ms among 20 ropes

## The promise

PERF-02 allows the climber's machine "its look for a top to step off onto at most twice a second (CLB-15), within the cost SPK-08 allows". SPK-08 (`plan/implementation-plan.md`) allows "the look for a top to step off under 5 ms a look, the budget of a placement scan (PERF-06)". PERF-05 has 20 ropes up. Section 1 of `spec/04-functional-requirements.md` lets an admin set the drop, `agh_edgeDrop`, from 0.5 to 5 m, and neither requirement excepts a value of it.

`docs/climbing.md`, "Climbing over and stepping off", says "Among 20 ropes a look takes about 1 ms at the foot and 3 to 4.3 ms up the face". That holds at the default drop alone, and the text does not say so.

## What the mod does

In `sp-cba`, on the mod of `main` at `5f45933`, p1 holds still for 8 s at the foot of the middle one of 20 ropes, 0.5 m apart. `agh_fnc_findStepTop` is timed on p1's machine in each of its 16 looks. The mean, ms a look, in the three executions of `r-20261227-080321-3`:

| Edge drop | Beside the rope | A look | Climb over offered |
|---|---|---|---|
| 1.5 m, the default | nothing | 1.04, 1.07, 1.05 | no |
| 0.5 m | nothing | 6.23, 6.46, 6.26 | no |
| 0.5 m | two 1 m cubes, 0.7 m to the right | 6.40, 6.54, 6.61 | yes |

At 0.5 m every single look is over 5 ms, 6.0 to 8.0 ms. Only the drops 0.5 and 1.5 m were read, and only with 20 ropes up. The look up the face at the default drop holds its bar, 3.6 ms among 20 ropes (`r-20261227-080459-4`).

## What it costs the player

On a server whose admin lets low tops count as edges, a climber at the foot of a rope among many has a frame about 6 ms longer twice a second for as long as they stay there. At the default setting nobody meets it.

## The check

`acceptance/m06/PERF-02-a-look-for-a-low-top-at-the-rope-s-foot-among-twenty-ropes` fails with "at 0.5 m with nothing beside the rope: the look for a top takes under 5 ms among 20 ropes", 3 of 3. It holds the same bar with the low top there, and at the default drop, which passes.

## The verify of 2026-12-27

On the mod of `backend/m06-answers` at `4e2528e`, in `sp-cba`, the check passes in 4 of 4 executions that ended (`r-20261227-113950-12`, `r-20261227-114830-13`). A fifth ended `invalid`, as the game's mission time stood still during it; it was run again. The mean over 16 looks, ms a look:

| Edge drop | Beside the rope | A look | Climb over offered |
|---|---|---|---|
| 1.5 m, the default | nothing | 1.02 to 1.07 | no |
| 0.5 m | nothing | 2.58 to 3.38 | no |
| 0.5 m | two 1 m cubes, 0.7 m to the right | 3.40 to 3.65 | yes |

One single look of the 192 read 5.4 ms, on a clock that moves in steps of about 1 ms; every other was under 4.5 ms. The bar is held on the mean, as SPK-08's budget is. `acceptance/m06/CLB-15-a-low-top-is-offered-from-the-rope-s-foot`, `acceptance/m02/US-071-step-off-onto-a-ledge-beside-the-rope` and the other singleplayer checks of PERF-02 pass beside it (`r-20261227-113950-12`). Closed.
