---
type: Finding
title: "M02-012 With ACE, other machines draw a climber sliding in a swing in uneven steps"
description: "In dedicated-hc-cba-ace, a climber who pushes off and slides down while the swing carries them is drawn by the server or the headless client with a change of a frame's step of 0.11 to 0.24 m, frames standing still and then catching up, in three of four swings."
id: M02-012
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-070-swing-in-through-an-opening]
stories: [US-070]
addressed:
  - by: claude-code/backend
    at: 2026-12-15T20:30:00+01:00
    note: "Deferred to DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), which holds the readings, the options and the acceptance criteria. The uneven steps are the late or bunched updates of DEF-08: in dedicated-hc-cba a slide in a swing is drawn 0.106 to 0.167 m over in 4 of 5 slides. The helper carrying the swing's velocity holds the slide (3 of 3 within) but puts acceptance/m02/US-074-a-long-frame-does-not-fling-me over the bar in 3 of 4; half the velocity holds the held frame and fails the slide in 2 of 4. dedicated-hc-cba-ace was not run in this round. The code is unchanged."
verified:
  - by: claude-code/tester
    at: 2026-12-15T21:35:00+01:00
    note: "Closed as deferred to DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), not as held: US-070 criterion 5 is still broken in both dedicated setups. On the mod of main at 9f8bf42, dedicated-hc-cba-ace, where the finding showed: r-20261215-201521-4 (--repeat 3) failed 3 of 3, the server 0.109, 0.201 and 0.102 m, hc1 0.094, 0.094 and 0.095 m, and r-20261215-201441-3 failed both valid runs of 3, the server 0.112 m and hc1 0.189 m. dedicated-hc-cba: r-20261215-201152-2 failed 3 of 3, the server 0.102 to 0.116 m. The coordinator took the deferral (coordinator.md, 2026-12-15), so acceptance/m02/US-070-swing-in-through-an-opening holds criterion 5 alone, tagged DEF-08, M02-011 and M02-012 and not acceptance-m02, and `--tag DEF-08` runs it for DEF-08's acceptance criterion 2 (spec/07-tech-stack.md, section 6.7, 'The filter'); criteria 1 to 3 are acceptance/m02/US-070-1-3-swing-in-and-let-go, in G6, which passed in all four setups here."
---

# M02-012 With ACE, other machines draw a climber sliding in a swing in uneven steps

## The promise

US-070 criterion 5: "Another player, on a dedicated server, sees me swing in and land where I land, smoothly and without jumps." MP-06 (`spec/04-functional-requirements.md`): a watcher sees a climber "move along the rope and swing on it ... smoothly, on the path the climber takes, without jumps". SPK-08 holds "no jump" to a change of a frame's step of at most 0.1 m where another machine draws the climber, the bar M02-007 and DEF-08 use.

## What the mod does

In `dedicated-hc-cba-ace`, on the mod of `main` at `dd994c0`, p1 hangs above a gap in a wall, pushes off and 0.3 s later slides (3 m/s) until its feet are 0.7 m above the gap's floor, while the swing carries it out and back in. The server and `hc1` log, each frame, where they draw p1's feet (the middle of the drawn `leftfoot` and `rightfoot`). On the server, `r-20261211-110551-11`, repeat 3, at the slide's start near the swing's outer end, time from the largest change:

    t s           drawn feet ASL [x, y, z]
    -0.09 to -0.02   [159.627, 131.206, 15.812]   four frames standing still
     0.00          [159.627, 131.124, 15.585]    0.24 m in one frame
     0.02          [159.627, 131.042, 15.356]    0.24 m
     0.04          [159.627, 130.960, 15.127]    0.24 m
     0.07 to 0.11  [159.627, 130.957, 15.118]    three frames standing still
     0.13          [159.627, 130.933, 15.042]    0.08 m a frame from here on

The largest change of a frame's step, on the frames where p1 moves faster than 0.3 m/s, from when p1 hangs above the gap until it lands:

| Run | server | hc1 |
|---|---|---|
| `r-20261211-105130-10` (G6) | 0.076 m | 0.098 m, passed |
| `r-20261211-110551-11`, repeat 1 | 0.074 m | 0.192 m |
| repeat 2 | 0.109 m | 0.083 m |
| repeat 3 | 0.241 m | 0.100 m |

Three of four over the bar on one machine or the other. The let go itself is drawn with no step over 0.25 m here, unlike `dedicated-hc-cba` (M02-011). p1's machine ran at about 29 frames a second in this session; the check does not log p1's own frame times, so whether p1 held a frame is not known.

## What it costs the player

A teammate watching a climber slide down mid-swing sees them hang still for a tenth of a second, then drop a quarter metre a frame to catch up: the slide stutters instead of running smoothly.

## The checks

`acceptance/m02/US-070-swing-in-through-an-opening`, tagged `M02-012`, in `dedicated-hc-cba` and `dedicated-hc-cba-ace`: it fails with "server draws the swing in and the landing without jumps" or "hc1 draws ..." when either machine's largest change of a frame's step at p1's drawn feet is over 0.1 m.
