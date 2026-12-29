---
type: Finding
title: "M06-016 A climber's feet leave the wall while they turn fast"
description: "Turning at 360 degrees a second at a wall, a climber sees their own feet come up to 0.56 m off it for up to 0.05 s at a time and go up to 0.03 m into it, and at 180 degrees a second up to 0.03 m into it, against US-008 criterion 2, my feet stay on the wall while I turn; at 90 degrees a second they stay on it."
id: M06-016
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn]
stories: [US-008]
addressed:
  - { by: "claude-code/backend", at: 2026-12-28T18:25:00+01:00, note: "Holds for singleplayer only. The pose was put at most once in 0.15 s in a turn, and the feet swung with the body between two puts; in a singleplayer game it is put in every frame of a turn (docs/animations.md, 'The turn on the wall'). The named check passes in sp-cba, r-20261228-165959-1, with backend/climb/CLB-03-feet-on-the-wall-in-a-fast-turn, which fails without the change (r-20261228-151416-1). In a multiplayer game the wait stays, and the feet still leave the wall: without it other players see the climber drop 0.6 to 1.3 m for a moment. That is a trade between CLB-03 and MP-06 for the user, with the readings of both sides in plan/deferred/17-the-findings-0-1-0-ships-with.md, 'The trade in multiplayer'." }
  - { by: "claude-code/backend", at: 2026-12-28T19:10:00+01:00, note: "The user decided the multiplayer half on 2026-12-28 (human:casvanluijtelaar), 'keep it as is': the feet follow a turn at most once in 0.15 s there, so other players see a steady climber. No mod code changed for it. Changed spec/04-functional-requirements.md (CLB-03, and the value 'The feet while the climber turns' in section 1), spec/stories/player/US-008-use-my-weapons-on-the-rope.md (criterion 2), plan/deferred/17-the-findings-0-1-0-ships-with.md and docs/milestones/m14.md: in singleplayer the feet stay on the wall in every frame of a turn, in a multiplayer game they may swing off it in a fast one and are on it again within 0.15 s of its end." }
verified:
  - { by: "claude-code/tester", at: 2026-12-29T00:46:00+01:00 }
---

# M06-016 A climber's feet leave the wall while they turn fast

## The promise

US-008 criterion 2: "On a wall my feet stay on it while I turn, and I turn as far as a body does". CLB-03: "no part of their drawn body enters the wall at any turn", and "With a wall to stand on their feet stay on it at every turn, while they hold still and in every move but a slide and a climb by motor" (`spec/04-functional-requirements.md`).

`docs/animations.md`, "What other machines see of a put", says that a put for a turn "comes at most once in 0.15 s", for the sake of the players who watch (MP-06). No document says what the climber's own feet do in between. The user accepted for release 0.1.0 how a turned climber dips as another player sees them (`docs/milestones/m06.md`, "What MP-06 leaves open"); that is another machine's view and another fault.

## What the mod does

In `sp-cba`, on the mod of `28a7c76`, p1 hangs at rest against the face with its rifle up and turns 100 degrees to the right and back and 100 to the left and back, a little in each frame. In every frame p1's machine draws, the check reads how far each foot's joint is out from the face: 0.05 m at rest, on the wall up to 0.3 m, in it below -0.02 m. The three executions of `r-20261227-180843-8`:

| Degrees a second | Frames | Frames with a foot off the wall or in it | Furthest out | Furthest in |
|---|---|---|---|---|
| 90 | 270 each | 0, 0, 0 | 0.15 m | 0.01 m |
| 180 | 138, 138, 134 | 6, 5, 5 | 0.27 m | 0.03 m |
| 360 | 70, 70, 70 | 14, 15, 16 | 0.52, 0.53, 0.56 m | 0.03 m |

Turning away from the wall the feet swing out with the body, and jump back onto the wall every 0.15 s or so; turning back toward it one foot goes in by some 0.03 m. A turn of 174 degrees made in one frame, which no mouse does, leaves the feet 1.4 m out for 0.15 s (`r-20261227-175940-4`). Once the turn ends, the feet are on the wall again within 0.15 s, at every angle to the limit.

## What it costs the player

A climber who looks round quickly, as one shot at from behind does, sees their feet swing off the wall and snap back a few times in the quarter second of the turn, in third person or looking down. Nothing else of the climb changes: they stay on the rope, and aim and fire where they face.

## The checks

`acceptance/m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn` fails with "p1's feet stay on the wall in every frame of the turns", listing for each speed the frames off it and the furthest out. `acceptance/m05/US-008-2` holds the feet at rest after a turn, and passes.
