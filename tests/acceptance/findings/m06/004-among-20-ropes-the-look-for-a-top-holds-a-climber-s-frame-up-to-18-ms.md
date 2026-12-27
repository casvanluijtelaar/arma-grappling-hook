---
type: Finding
title: "M06-004 Among 20 ropes the look for a top holds a climber's frame up to 18 ms"
description: "Climbing among 20 ropes in singleplayer, the look for a top to step off onto, up to twice a second, takes 4 to 18 ms and 7.5 to 7.6 ms on average, against the 5 ms a look SPK-08 allows; with one rope up it takes 1.8 to 2.0 ms."
id: M06-004
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/PERF-02-a-climb-among-twenty-ropes-costs-what-it-costs-beside-none]
stories: [US-065]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T06:30:00+01:00, note: "A climber over a floor that runs on level round their feet is offered nothing at once, and each ray of the look does less beside it, so a look among 20 ropes takes 0.9 to 1.2 ms at the rope's foot and 3.7 to 4.3 ms up the face (docs/climbing.md, 'Climbing over and stepping off'; docs/milestones/m06.md, 'The look for a top among many ropes'). backend/perf/PERF-02-the-look-for-a-top-among-twenty-ropes-stays-under-its-bar failed without it at 21.3 ms (r-20261227-044432-5) and passes. The named check reads a mean of 3.0 to 3.7 ms a look and passed 11 of 12 in sp-cba (r-20261227-043523-3, r-20261227-052239-8); the one failure (r-20261227-043414-2) is its other bar, the median frame of the climb, 2.0 ms against 1.30 ms, which the finer readings put at 1.2 ms, so that bar is held by less than a coarse step of the clock." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T07:10:00+01:00 }
---

# M06-004 Among 20 ropes the look for a top holds a climber's frame up to 18 ms

## The promise

PERF-02 allows the climber's machine "its look for a top to step off onto at most twice a second (CLB-15), within the cost SPK-08 allows". SPK-08 (`plan/implementation-plan.md`) allows "the look for a top to step off under 5 ms a look, the budget of a placement scan (PERF-06)". PERF-05 has 20 ropes up.

## What the mod does

In `sp-cba`, on the mod of `backend/m06-perf2` at `9e522a6`, p1 climbs 4 s up the rope in the middle of M00's face, first with that rope alone up, then with 19 more beside it, 0.5 m apart. `agh_fnc_findStepTop` (`docs/climbing.md`, "Step off") is timed on p1's machine in each run of it.

| Run | One rope up, ms a look | Mean | 20 ropes up, ms a look | Mean |
|---|---|---|---|---|
| `r-20261227-035119-15` | 5.98, 5.00, 0.98, 0.98, 0.98, 0.98, 1.10, 0.00 | 2.00 | 18.07, 16.97, 4.03, 4.03, 4.03, 4.03, 4.03, 5.00 | 7.52 |
| `r-20261227-035741-19` | 5.00, 5.00, 0.00, 0.00, 0.00, 0.98, 0.98, 2.08 | 1.75 | 16.97, 17.94, 4.03, 5.00, 5.00, 4.03, 4.03, 4.03 | 7.63 |

The first two looks, about the first second of the climb, are the slow ones in both runs. The two longest frames of that climb, each held to at least 18 ms, were 50.0 and 47.0 ms in the first run and 49.0 and 48.0 ms in the second, over a median of 30.0 ms. What the climb adds to its median frame holds PERF-02: 0.98 ms more among 20 ropes than beside none.

The looks are the climber's machine's own and concern the ropes that hang beside it, not the hook in flight, so nothing here says `backend/m06-perf2` brought them. `main` was not measured.

## What it costs the player

A climber who starts up a rope on a face with many ropes sees the picture hitch in the first second, each hitch a frame about 18 ms longer than those around it.

## The check

`acceptance/m06/PERF-02-a-climb-among-twenty-ropes-costs-what-it-costs-beside-none` fails with "the look for a top to step off onto takes under 5 ms among 20 ropes" in both runs that time the look itself.

## The verify of 2026-12-27

On the mod of `main` at `2b40081`, in `sp-cba`, the named check passed 26 of 26: 6 with 4 s of climb (`r-20261227-053701-2`), a mean of 2.9 to 3.4 ms a look among 20 ropes, and 20 with 8 s (`r-20261227-054743-8`), 3.6 to 4.4 ms, against 5 ms. The first two looks of a climb, at the rope's foot, read 1 ms each. Closed.

The answer's 1 failure in 12, on what the climb adds to a frame, was the check's: it held the difference of four medians, each a whole step of the clock of about 1 ms, so it read 0, 1 or 2 ms for one cost. The check reads the mean of the middle three quarters of the frames over 8 s. In the 20 runs 19 ropes beside the climber add -0.12 to 0.80 ms to a frame, 0.44 ms on average, under 1.30 ms.

What the climb runs in every frame is [M06-010](010-beside-20-ropes-a-climb-runs-over-1-ms-in-every-frame.md). A top the look leaves out at the rope's foot where the edge drop is set low is [M06-011](011-at-the-rope-s-foot-a-low-top-is-not-offered-where-the-edge-drop-allows-it.md).
