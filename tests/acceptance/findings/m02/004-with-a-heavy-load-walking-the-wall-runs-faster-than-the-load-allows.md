---
type: Finding
title: "M02-004 With a heavy load, walking the wall runs faster than the load allows"
description: "A climber whose load puts them at the load floor walks along the wall at about 0.22 m/s, some 45 % over the sideways speed slowed to the floor, 0.15 m/s, while their hand climbing keeps to the floor."
id: M02-004
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/CLB-04-a-heavy-load-climbs-at-the-floor]
stories: [US-066]
addressed:
  - by: claude-code/backend
    at: 2026-12-10T20:10:00+01:00
    note: "The wall-walk push adds no more in a step than brings the speed along the face up to the sideways speed slowed by load, whatever the frame's length (docs/climbing.md, \"The swing\", step 2). Test backend/climb/CLB-11-walk-the-wall-at-the-load-floor; the finding's checks pass in sp-cba (run r-20261210-185916-2) and sp-cba-ace (run r-20261210-190451-3)."
verified:
  - by: claude-code/tester
    at: 2026-12-10T22:33:00+01:00
---

# M02-004 With a heavy load, walking the wall runs faster than the load allows

## The promise

US-066 criterion 1: "I walk along the wall that way ... at up to the sideways speed, slowed by my load as climbing is." CLB-11 (`spec/04-functional-requirements.md`): the push acts "for as long as their speed along the face that way is below the sideways speed setting, slowed by load as hand climbing is (CLB-04)". CLB-04 and `docs/climbing.md`, "Stamina and load": "Hand climbing and walking the wall run at their speed times (1 − load), the game's `load`, never below `agh_loadFloor`."

## What the mod does

In `sp-cba`, p1 hangs on M00's face with 8 m of rope above its hands, its backpack filled to a load of 0.834, so 1 − load is 0.166, below the floor of 0.3. With the defaults (`agh_speedUp` 0.3, `agh_speedDown` 0.5, `agh_speedSide` 0.5, `agh_loadFloor` 0.3), each held 3 s after the first 0.5 s (runs `r-20261210-160122-37`, three runs, and `r-20261210-160248-38`):

| | promised | measured |
|---|---|---|
| climb down | 0.150 m/s | 0.150 m/s |
| climb up | 0.090 m/s | 0.088 to 0.090 m/s |
| walk the wall (move right) | at most 0.150 m/s | 0.218 to 0.221 m/s |

Hand climbing keeps to the floor; walking the wall runs 45 % faster than it, in every run. With the default soldier's load (0.354), `acceptance/m02/US-066-1-walk-the-wall-and-swing-back` reads the walk at 0.325 m/s on average against 0.323 m/s, within the promise, but its fastest second at 0.39 m/s.

## What it costs the player

A heavily loaded climber crosses a wall half again as fast as the load lets them climb, so the load, which the spec makes the cost of carrying gear up a wall, matters less sideways than up and down. It is also a speed the player does not choose: the same wall walked with a lighter pack differs less than it should.

## The checks

`acceptance/m02/CLB-04-a-heavy-load-climbs-at-the-floor`, tagged `M02-004`, in `sp-*`: with a load past the floor, climb down and climb up within 10 % of their speed times the floor, slide within 10 % of the slide speed, and walking the wall no faster than the sideways speed times the floor and 10 %. It fails with "walking the wall runs no faster than the floor's speed".

## The verify, 2026-12-10

At `858415c`. `sp-cba`, run `r-20261210-202815-2`, `--repeat 3`: 3 passed. With a load of 0.834 the walk runs 0.139 to 0.141 m/s against the floor's 0.150 m/s; climbing down 0.150, up 0.090, sliding 3.23 to 3.27 m/s. `sp-cba-ace`, G6 run `r-20261210-211716-11`: passed. Closed. The walk with the default load now runs under its speed, which is M02-005.
