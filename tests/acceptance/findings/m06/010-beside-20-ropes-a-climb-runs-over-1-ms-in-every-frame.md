---
type: Finding
title: "M06-010 Beside 20 ropes a climb runs over 1 ms in every frame"
description: "Climbing among 20 ropes in singleplayer, the swing with its keep-out and the look for what the body is in take 1.1 to 1.2 ms of every frame together, against the 0.3 ms a frame SPK-08 allows a climb; the swing alone holds it at 0.20 to 0.26 ms."
id: M06-010
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m06/PERF-02-what-a-climb-runs-in-every-frame-among-twenty-ropes]
stories: [US-065]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T07:50:00+01:00, note: "The look for what the body is in casts its rays 3 m ahead and keeps the surfaces they meet, so it casts them once in 3 m of a climb and not in each frame: 0.03 to 0.04 ms a frame among 20 ropes, 0.27 ms with the swing and its keep-out. backend/perf/PERF-02-what-a-climb-runs-in-a-frame-among-twenty-ropes-stays-under-its-bar holds it and fails without it, 1.15 ms. The named check passes, 2 of 2 in r-20261227-063308-19. The spec is as it was: what else of a climb the 0.3 ms bars, and its readings, are open for the user in docs/milestones/m06.md, What a climb runs in every frame among many ropes." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T09:10:00+01:00 }
---

# M06-010 Beside 20 ropes a climb runs over 1 ms in every frame

## The promise

PERF-02: "A rope someone is on costs per-frame script on the climber's machine for the climb, its swing and its keep-out (CLB-14) and its look for a top to step off onto at most twice a second (CLB-15), within the cost SPK-08 allows". SPK-08 (`plan/implementation-plan.md`) allows two costs: "the swing with its keep-out costs the climber's machine under 0.3 ms a frame on the machine the checks run on, the look for a top to step off under 5 ms a look". PERF-05 has 20 ropes up.

## What the mod does

In `sp-cba`, on the mod of `main` at `2b40081`, p1 climbs up 6 s and down 5 s on the rope in the middle of M00's face, first with that rope alone up, then with 19 more beside it, 0.5 m apart. Two functions `docs/climbing.md` says run in each frame of a climb are timed on p1's machine, about 665 frames each: `agh_fnc_swingStep`, the swing with its keep-out, and `agh_fnc_bodyPass`, which finds the objects the body is in. Milliseconds a frame, in the three executions of `r-20261227-054405-6`:

| Ropes up | The swing with its keep-out | The look for what the body is in | Together |
|---|---|---|---|
| 1 | 0.13, 0.09, 0.10 | 0.22, 0.22, 0.20 | 0.34, 0.31, 0.30 |
| 20 | 0.26, 0.25, 0.20 | 0.88, 0.86, 1.04 | 1.14, 1.11, 1.24 |

The swing with its keep-out holds its 0.3 ms among 20 ropes. The two together miss it by four times, and with one rope up they stand at the bar. These are two of the functions a climb runs; the others are not counted here.

**The reading.** PERF-02 names the climb beside the swing and the keep-out and gives all of it "the cost SPK-08 allows", and SPK-08 allows a frame 0.3 ms and nothing more for the climb. Read so that the 0.3 ms bars the swing and the keep-out alone, the bar holds and nothing bars the rest of what a climb runs in every frame. If that is what is meant, PERF-02 says neither it nor what the rest may cost.

What 19 ropes beside the climber add to a whole frame stays under the 1.30 ms of a held rope, 0.44 ms on average ([M06-004](004-among-20-ropes-the-look-for-a-top-holds-a-climber-s-frame-up-to-18-ms.md), "The verify of 2026-12-27").

## What it costs the player

A climber on a face with many ropes pays about 1 ms of every frame more than the budget allows, on a machine that draws 60 frames a second 6 % of the frame, for as long as they climb.

## The check

`acceptance/m06/PERF-02-what-a-climb-runs-in-every-frame-among-twenty-ropes` fails with "what the climb runs in every frame takes under 0.3 ms among 20 ropes", 3 of 3.

## The verify of the answer, 2026-12-27

On the mod of `main` at `5f45933`, in `sp-cba`, the check passes 3 of 3 (`r-20261227-075551-1`, 2, and `r-20261227-080459-4`). Milliseconds a frame:

| Ropes up | The swing with its keep-out | The look for what the body is in | Together |
|---|---|---|---|
| 1 | 0.11, 0.12, 0.11 | 0.03, 0.02, 0.02 | 0.14, 0.13, 0.14 |
| 20 | 0.21, 0.18, 0.20 | 0.04, 0.04, 0.04 | 0.25, 0.22, 0.23 |

`docs/climbing.md`, "What a climb costs in a frame", has the look cast ahead and keep what it meets. That agrees with US-048 and US-072 criterion 5, whose promise is that a climber passes what their body meets: `acceptance/m06/US-048-1-i-climb-past-a-sill-my-feet-touch` passes 2 of 2 (`r-20261227-075900-2`).

The defect the finding shows does not show. What else of a climb the 0.3 ms bars waits for the user (`docs/milestones/m06.md`); this verify settles nothing of it. Closed.
