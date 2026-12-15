---
type: Finding
title: "M02-011 Letting go into an opening, other machines see the climber jump half a metre in"
description: "On a dedicated server, a climber who swings into a gap in the wall and lets go is drawn by the server and the headless client 0.57 to 0.61 m further into the gap in one frame, held there 0.2 s and only then falling."
id: M02-011
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-070-swing-in-through-an-opening]
stories: [US-070]
addressed:
  - by: claude-code/backend
    at: 2026-12-15T20:30:00+01:00
    note: "Deferred to DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), which holds the readings, the fixes tried and the acceptance criteria. On the mod of main the half-metre jump does not show: the server and hc1 draw the let go with the step-off pose, and the check fails only now and then, 1 of 3 in dedicated-hc-cba (0.104 m, r-20261215-191328-34). What is left is the frames right after the detach, which other machines draw standing still and then catch up, as they do with the late or bunched updates of DEF-08. A fall carried on the helper and a let go by velocity were tried and did not hold the bar. The code is unchanged."
verified:
  - by: claude-code/tester
    at: 2026-12-15T21:35:00+01:00
    note: "Closed as deferred to DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), not as held: US-070 criterion 5 is still broken. On the mod of main at 9f8bf42 the half-metre jump in does not show: across the valid runs no frame's step on the server or hc1 is over 0.21 m. The check still fails on DEF-08's ground, 6 of 6 valid runs over the bar: dedicated-hc-cba, r-20261215-201152-2 (--repeat 3), the server 0.102, 0.112 and 0.116 m, hc1 0.100, 0.094 and 0.098 m, and r-20261215-201111-1, 1 valid of 3, the server 0.151 m; dedicated-hc-cba-ace, r-20261215-201521-4 (--repeat 3), the server 0.109, 0.201 and 0.102 m, and r-20261215-201441-3, 2 valid of 3, the server 0.112 m and hc1 0.189 m. The coordinator took the deferral (coordinator.md, 2026-12-15), so the check is split as spec/07-tech-stack.md, section 6.7, 'The filter', says: acceptance/m02/US-070-swing-in-through-an-opening holds criterion 5 alone, tagged DEF-08, M02-011 and M02-012 and not acceptance-m02, for DEF-08's acceptance criterion 2 (after the split it failed once in each dedicated setup, the server 0.108 m, r-20261215-201723-6 and r-20261215-202215-9); criteria 1 to 3 are acceptance/m02/US-070-1-3-swing-in-and-let-go, in G6, which passed in sp-cba, sp-cba-ace, dedicated-hc-cba and dedicated-hc-cba-ace (r-20261215-202545-11, r-20261215-203255-14, r-20261215-202215-9, r-20261215-201723-6)."
---

# M02-011 Letting go into an opening, other machines see the climber jump half a metre in

## The promise

US-070 criterion 5: "Another player, on a dedicated server, sees me swing in and land where I land, smoothly and without jumps." MP-06 (`spec/04-functional-requirements.md`): a watcher sees a climber swing "smoothly, on the path the climber takes, without jumps". SPK-08 holds "no jump" to a change of a frame's step of at most 0.1 m where another machine draws the climber, the bar M02-007 and DEF-08 use.

## What the mod does

In `dedicated-hc-cba`, on the mod of `main` at `dd994c0`, p1 hangs above a 2.5 m high gap in a wall of two VR blocks (the face plane y = 134.75, the gap's floor at 14.0 m ASL), pushes off, slides to 0.7 m above the floor and, once its drawn feet are 0.3 m inside the plane and moving in, lets go with `agh_fnc_letGo`. On p1's machine its drawn feet are at about [159.96, 135.06, 14.46] at the let go, and it lands inside on the floor at [160, 135.29, 14.00], as criteria 1 and 2 promise. The server and `hc1` log, each frame, where they draw p1's feet (the middle of the drawn `leftfoot` and `rightfoot`), from when p1 hangs above the gap. The server, `r-20261211-103435-8`, repeat 3, around the let go, time from the step:

    t s     drawn feet ASL [x, y, z]
    -0.04   [159.96, 135.06, 14.47]   swinging in at about 0.5 m/s
    -0.02   [159.96, 135.07, 14.47]
     0.00   [159.96, 135.66, 14.47]   0.59 m further in, in one frame
     0.02 to 0.18   unchanged
     0.20   [159.97, 135.74, 14.42]   falling
     0.31   [159.99, 135.70, 14.16]

The largest change of a frame's step, on the frames where p1 moves faster than 0.3 m/s:

| Run | server | hc1 |
|---|---|---|
| `r-20261211-103309-7` | 0.76 m (0.57 m at the let go; the rest the get on at the top, before the check's fix that leaves it out) | |
| `r-20261211-103435-8`, repeats 1 to 3 | 0.573, 0.601, 0.580 m | 0.588, 0.593, 0.594 m |

Three of three, on both machines, against a bar of 0.1 m. Read at the unit's origin instead of the drawn feet, the step is 0.82 m (`r-20261211-101255-4`, G6). Before the let go the swing in is drawn with steps changing by 0.07 m at most. In `dedicated-hc-cba-ace` the let go is drawn with no step over 0.25 m in four swings (`r-20261211-105130-10`, `r-20261211-110551-11`); the check fails there on the slide before it, M02-012.

## What it costs the player

A teammate watching a climber swing into a building sees them blink half a metre deeper into the room, freeze there for a fifth of a second and then drop: a teleport at the one moment the move is meant to look like a clean entry, and on a server the climber's body is not where every other player saw it go in.

## The checks

`acceptance/m02/US-070-swing-in-through-an-opening`, tagged `M02-011`, in `dedicated-hc-cba` and `dedicated-hc-cba-ace`: it fails with "server draws the swing in and the landing without jumps" when the server's or `hc1`'s largest change of a frame's step at p1's drawn feet is over 0.1 m.
