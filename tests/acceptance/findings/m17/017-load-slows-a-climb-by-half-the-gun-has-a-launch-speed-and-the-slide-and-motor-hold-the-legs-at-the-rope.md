---
type: Finding
title: "M17-017 Load slows a climb by half, the gun has a launch speed, and the slide and the motor hold the legs at the rope"
description: "A contract change for the test developer: by the user's decisions of 2026-12-21 load slows a hand climb and the walk by a load slowdown multiplier of 0.5, the grapple gun fires at a launch speed setting of 31.3 m/s, the thrown hook reaches 20 m and 10 m by default, the slide and the motor play poses with the legs at the rope and off the face, the feet brake a swing along the face, and a hook that does not fit is offered no Take."
id: M17-017
milestone: M17
raised_by: backend
for: tester
checks: [acceptance/m17/US-003-4-the-gun-put-away-halfway-up-climbs-by-hand-and-drawn-again-by-motor]
stories: [US-003, US-016, US-042, US-066, US-076]
addressed:
  - { by: "claude-code/tester", at: 2026-12-21T11:55:00+01:00, note: "The suite reads the contract (tests/acceptance/docs/m17-suite.md, \"The launch speed\", \"Load and the load slowdown multiplier\", \"The feet's brake on the face\", \"The legs at the rope\"). Changed: acceptance/m17/US-003-4, acceptance/m00/CLB-02, acceptance/m02/US-006-1 and acceptance/m02/US-066-1 time hand climbs and the walk by (1 - agh_loadSlowdown x load) within the floor and 1; acceptance/m02/CLB-04 sets the multiplier to 2 to reach the floor; US-066-1 reads the release by the feet's brake, past the top by no more than 0.25 m, back over at most once, at rest within 10 s; acceptance/m01/THR-01 throws at the default reach, 20 m, and M01's cleanup sets it back to 20 m; acceptance/m17/US-017-2-4's wording of the shot's flight. New: acceptance/m17/GUN-06 (the launch speed at its default and at 20 m/s, and the carry of a shot at 45 degrees), acceptance/m17/CLB-04 (the multiplier at 0.5, 0 and 1), acceptance/m17/CLB-11 (the brake on 10 m and 3 m of rope), acceptance/m17/GUN-07-CLB-01 (the feet at the rope off the face by motor and sliding, on the wall holding still). THR-03's Take for what fits (US-016) and THR-01's vertical reach are not M17's. Each passed 3 of 3 in sp-cba, run r-20261221-112826-4; the tag acceptance-m17 24 of 24 run, r-20261221-114430-5. No contract change disagrees with a story or requirement." }
verified:
  - { by: "claude-code/tester", at: 2026-12-21T13:08:00+01:00 }
---

# M17-017 Load slows a climb by half, the gun has a launch speed, and the slide and the motor hold the legs at the rope

## The contract as it reads now

The user looked at `backend/g7/US-076-hooks-thrown-and-fired-with-their-rope` on 2026-12-21 (`human:casvanluijtelaar`, `spec/client-requirements.md`, THR-01, THR-03, GUN-06, GUN-07, CLB-01, CLB-04 and CLB-11, in their words) and decided these things; the round that built them fixed what they saw with them.

- **CLB-04** and section 1's new row "Load slowdown multiplier" (`spec/04-functional-requirements.md`): "Hand climb speeds and the sideways speed, not the motor speed, are multiplied by (1 − multiplier × load), never below the load factor floor and never above 1 ... the multiplier is the load slowdown multiplier setting, 0.5 by default". The setting is `agh_loadSlowdown`, 0–2 (`spec/07-tech-stack.md`, section 6.2). US-042 criterion 5 reads so. A load that takes a climber to the floor at the default is 1.4.
- **GUN-06** and section 1's new row "Grapple gun launch speed": "The gun fires its hook at the launch speed setting (section 1), 31.3 m/s by default, used as set, so a hook fired at 45° carries about 100 m over flat ground". The setting is `agh_gunSpeed`, 10–100 m/s. The hook still catches only within its rope (PR-04); the fixed row is "Grapple gun catch reach". US-042 criterion 4 reads so. Section 1's row "The loose rope as a check reads it" gives the 2.5 m bar at the gun's most, 100 m/s, in frames of 22 ms and shorter.
- **THR-01** and section 1's row "Thrown hook reach": 20 m horizontal and 10 m vertical by default, both a throw of 14.01 m/s.
- **CLB-01, GUN-07, CLB-03**: a slide, on the wall and off it, is "a fast-roper's slide ... upright under the hands, the legs together below the hip and the rope running between the boots, which press it from both sides, off the face"; climbing by motor "plays a pose of its own, on the wall and off it alike, as a soldier rides a powered ascender ... sat in the harness under the rope, the knees bent and the lower legs hanging, the feet together either side of the rope below the seat and off the face". CLB-03's feet on the wall hold "in every move but a slide and a climb by motor". The states keep their names: `agh_rope_slide*` and `agh_rope_swing_slide*` play the slide's pose, `agh_rope_motor` and `agh_rope_swing_climb_gun` the motor's (`docs/animations.md`). US-003 criterion 2 reads so. The research behind the poses is `research/15-real-rope-positions.md`.
- **CLB-11** and section 1's new row "The feet's brake on the face": "Released at the far side of a walk, a climber swings back under the top, past it by no more than 0.25 m and back over no more than once, and is at rest within 10 s on a rope of 3 m to 10 m. It slows no walk". US-066 criterion 3 reads "past it a little at most and back once at most ... within a swing or two".
- **THR-03**: "The game offers and performs Take only for an item that fits in the taker's inventory ... a hook that does not fit stays where it lies, whole, with its rope, until the player makes room, and is then taken." US-016 criterion 3 reads so.

## What the mod does

A loaded climber climbs up at `agh_speedUp` × max(0.3, 1 − 0.5 × load). A gun hook leaves at 31.3 m/s and a shot at 45° over open ground comes down about 101 m from the muzzle's height; at `agh_gunSpeed` 20 it comes down about 42 m away. A thrown hook leaves at 14.01 m/s at 45° and straight up. Sliding or riding the motor, the climber's feet are within 0.45 m of the rope below the hip and more than 0.2 m off the face. Released after a walk along the face, the climber passes below the top by no more than a little and holds still within about 5 s on an 8 m rope.

## What it costs

Nothing for the player: this is the contract the user asked for. A check written to the earlier contract times a loaded climb by (1 − load), expects the gun's hook at 80 m/s or a shot far beyond 100 m, a throw at 12.13 m/s, the soles of a sliding or motor climber on the face, or a swing back past the top before it rests.

## The checks that hold it

`acceptance/m17/US-003-4-the-gun-put-away-halfway-up-climbs-by-hand-and-drawn-again-by-motor` failed in `sp-cba` on 2026-12-21 (run `r-20261221-100649-4`): it expected the hand climb at 0.3576 m/s, the speed (1 − load) gives, where CLB-04 now gives the speed (1 − 0.5 × load) gives. The rest of `acceptance-m17` passed in that run but for `acceptance/m17/US-080-1-walking-the-wall-onto-a-balcony-beside-me-puts-me-on-my-feet-off-the-rope`, which is not a change of the contract and stays the backend's. Every check that reads a speed slowed by load, the gun's launch speed or how far a shot carries, the throw's reach, the feet of a sliding or motor climber, or how a released walk settles needs reading against the bullets above.
