---
type: Finding
title: "M02-005 Walking the wall runs a quarter slower than the sideways speed"
description: "With the default load, a climber holding move right walks along the wall at about 0.245 m/s on average, 24 % under the sideways speed slowed by load, 0.323 m/s, and reaches at most 0.31 m/s over any second."
id: M02-005
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-066-1-walk-the-wall-and-swing-back]
stories: [US-066]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T00:30:00+01:00
    note: "On a taut rope only the part of gravity along the swing's path acts, so the wall-walk push sees what gravity takes from the speed along the face each frame and the walk keeps to the sideways speed slowed by load (docs/climbing.md, \"The swing\", step 2). Test backend/climb/CLB-11-walk-the-wall-at-the-sideways-speed. Pending its runs: neither the test nor the finding's check has run on this code yet."
  - by: claude-code/backend
    at: 2026-12-11T03:10:00+01:00
    note: "Ran on this code. Test backend/climb/CLB-11-walk-the-wall-at-the-sideways-speed passed in sp-cba (average 0.255 m/s against 0.254 m/s, the fastest second 0.255 m/s, a stop at 31.4 degrees), sp-cba-ace and dedicated-hc-cba. The finding's check passed in sp-cba twice (r-20261211-010717-5, r-20261211-015809-15) and in sp-cba-ace (r-20261211-012141-7). The climb tests the change touches, US-009, CLB-02, CLB-04, CLB-05, CLB-11 at the load floor, PR-07, PR-08 and US-072, passed in sp-cba and sp-cba-ace."
verified:
  - by: claude-code/tester
    at: 2026-12-11T03:48:00+01:00
---

# M02-005 Walking the wall runs a quarter slower than the sideways speed

## The promise

CLB-11 (`spec/04-functional-requirements.md`): the push acts "for as long as their speed along the face that way is below the sideways speed setting, slowed by load as hand climbing is (CLB-04) ... so on a straight face they walk at the sideways speed until the two match, 30° off straight below the top". US-066 criterion 1: "I walk along the wall that way ... at up to the sideways speed, slowed by my load as climbing is." `docs/climbing.md`, "Stamina and load": "Hand climbing and walking the wall run at their speed times (1 − load)".

## What the mod does

In `sp-cba`, p1 hangs at rest on M00's face with 6 m of rope above its hands, with the default soldier's load, 0.354, and the default `agh_speedSide` 0.5, so the promised walk is 0.5 × (1 − 0.354) = 0.323 m/s. It holds move right (`agh_moveRight`). Its speed along the face, from the start of the walk to 80 % of the way, and its fastest over any 1 s:

| Run | average | fastest over 1 s | where it stops |
|---|---|---|---|
| `r-20261210-204003-4` (G6) | 0.245 m/s | 0.311 m/s | 29.9° off below the top, 3.08 m to the side |
| `r-20261210-210011-6` | 0.245 m/s | 0.312 m/s | 29.9° off below the top, 3.09 m to the side |

The walk ends where CLB-11 says, at 30°, but gets there at three quarters of the speed the setting and the load give. With a load past the floor (`acceptance/m02/CLB-04-a-heavy-load-climbs-at-the-floor`, load 0.834) the walk runs 0.139 to 0.141 m/s against the floor's 0.150 m/s in four runs, 6 to 7 % under, while hand climbing keeps to its speed within 0.2 %.

At the verify before this one the same check read the average at 0.325 m/s.

## What it costs the player

The sideways speed setting does not give the speed it names: a server admin who sets it, and a player who learns it, gets a walk a quarter slower, and the walk is slowed by load more than climbing is, though the spec makes the two the same. Crossing a wall under fire takes a third longer than the player expects.

## The checks

`acceptance/m02/US-066-1-walk-the-wall-and-swing-back`, tagged `M02-005`, in `sp-*` and `dedicated-hc-*`: the walk's average speed within 10 % of the sideways speed slowed by load, and over any 1 s no faster than that and half a frame's push. It fails with "p1 walks at the sideways speed slowed by load, 0.323 m/s, on average".

## The verify of 2026-12-11

On `main` at 90d000b the walk keeps to the sideways speed slowed by load in every walk of every run, held 30.0 degrees off below the top: in `sp-cba` on average 0.318 to 0.319 m/s against 0.323 m/s, the fastest second 0.324 to 0.329 m/s (`r-20261211-021834-1`, `r-20261211-022856-3`); in `sp-cba-ace`, where the load gives 0.339 m/s, 0.334 to 0.335 m/s and 0.341 to 0.343 m/s (`r-20261211-023857-5`). The check passed 3 of 3 in `r-20261211-022856-3` and once in `sp-cba-ace`; in `r-20261211-021834-1` one repeat was `invalid` (p1 under 10 frames a second) and one failed on another promise of the same check, the rest after the swing back, which is M02-009.
