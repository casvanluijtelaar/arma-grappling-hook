---
type: Finding
title: "M02-009 Released after a wall walk, a climber can come to rest off straight below the top"
description: "In one of twelve wall walks released in sp-cba and sp-cba-ace, the climber's swing back came to rest 0.136 m to the side of straight below the rope's top, 2 s sooner than the other swings, which came to rest within 0.1 m of it."
id: M02-009
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-066-1-walk-the-wall-and-swing-back]
stories: [US-066]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T04:30:00+01:00
    note: "Not reproduced, and no code changed. In sp-cba the finding's check passed 3 of 3 releases each way (r-20261211-030358-7). Test backend/climb/US-066-released-comes-to-rest-below-the-top released 7 wall walks: 4 from 3.0 m right and 3 from 1.07 m left (r-20261211-030010-6, r-20261211-030358-7). It recorded every frame of each swing back. Each came to rest 0.031 m to 0.042 m from straight below the top, and no frame slowed the swing along the face by more than gravity and the damping can. The swing is deterministic at a steady frame rate. A rest 0.136 m off with gravity's pull of 0.25 m/s² there needs something that took the swing's speed, which these runs did not show. A per-frame trace of the climber's hands from the failing release would show which frame did."
verified: []
---

# M02-009 Released after a wall walk, a climber can come to rest off straight below the top

## The promise

US-066 criterion 3: "When I release the key, I swing back under the rope's top, past it a little and back, and come to rest straight below it; from a swing 2 m out I am at rest within 15 s." `docs/climbing.md`, "The swing": released, "they swing back under it and come to rest", and "a climber whose speed has stayed under 0.05 m/s for 1 s is at rest". On a taut rope gravity's part along the swing's path pulls the climber back toward straight below the top, about 0.25 m/s² at 0.14 m to the side with 5.4 m of rope above the hands, so no point but straight below holds a climber under 0.05 m/s for a second.

## What the mod does

In `sp-cba`, p1 hangs at rest on M00's face with 6 m of rope above its hands, holds move right and then move left until gravity holds it 30° off, about 3.1 m to the side, holds the key 5 s and releases it. The check reads where p1 is when it has been at rest, under 0.05 m/s for 1 s, measured to the side from straight below the anchor:

| Run | released after | s until at rest | side at rest |
|---|---|---|---|
| `r-20261211-021834-1`, repeat 1 | move right, move left | 12.50, 12.46 | -0.047 m, +0.048 m |
| `r-20261211-021834-1`, repeat 3 | move right | 12.36 | -0.048 m |
| `r-20261211-021834-1`, repeat 3 | move left | 10.21 | **-0.136 m** |
| `r-20261211-022856-3`, three repeats | both | | within 0.1 m |
| `r-20261211-023857-5` (`sp-cba-ace`) | both | | within 0.1 m |

In the one run the climber, walked west to 3.05 m, swung back past the top to 1.44 m east and came to rest 0.136 m west of straight below, on the side it was walked to, 2.2 s before the swings that centred. The bar is 0.1 m.

## What it costs the player

A climber who lets the swing settle is left hanging a hand's width to the side of the rope's top, held there by nothing the player sees, and the next climb or push off starts from a slant.

## The checks

`acceptance/m02/US-066-1-walk-the-wall-and-swing-back`, tagged `M02-009`, in `sp-*` and `dedicated-hc-*`: it fails with "p1 comes to rest straight below the rope's top" when p1 rests more than 0.1 m from straight below the anchor. It showed once in twelve releases; a verify runs it with `--repeat 3` at least twice.
