---
type: Deferred
title: The findings 0.1.0 ships with
description: "Fixing the two findings open in release 0.1.0, a climber's feet that leave the wall in a fast turn (M06-016) and some hooks that miss at the front of a balcony's floor (M06-017), and mending the test developer's THR-01 check, which fails for a cause not shown."
id: DEF-17
state: planned
milestone: M14
generated: { by: "claude-code/backend", at: 2026-12-28T10:03:51+01:00 }
---

# The findings 0.1.0 ships with

## Summary

G6 on `28a7c76` raised two findings against the mod, and the user ended that run as good enough. Release 0.1.0 was published with both, to be fixed in the next update; that is how the user's words were read, and they were told so. A third check, THR-01's, fails with no broken promise shown. M06 closed with all three open (`plan/milestones/m06.md`, "Close"). M14 takes them (`plan/milestones/m14.md`, "The order of the build"). The fixes of M06-017 (`005d7a4`) and, for singleplayer, of M06-016 are on `main` and wait on the test developer to verify them. In a multiplayer game a climber's feet leave the wall in a fast turn, as the user decided on 2026-12-28 ("The trade in multiplayer").

## Current behaviour

- **M06-016** (`tests/acceptance/findings/m06/016-a-climber-s-feet-leave-the-wall-while-they-turn-fast.md`): in singleplayer the feet stay on the wall in every frame of a turn at 90, 180 and 360 degrees a second, the balls of the feet within 0.15 m of it. In a multiplayer game they leave it, up to 0.58 m at 360 degrees a second, which the spec allows (`spec/04-functional-requirements.md`, section 1, "The feet while the climber turns").
- **M06-017** (`tests/acceptance/findings/m06/017-some-hooks-that-touch-the-front-of-a-balcony-s-floor-miss.md`): 71 of 78 hooks that touch the front of a balcony's floor catch, against ROPE-03's 95 in 100. The seven misses lie in a strip less than 0.01 m high.
- **THR-01's check**, `acceptance/m01/THR-01-a-throwable-with-the-launch-speed`: passed once, then failed 6 of 6 because the player looked up, why is not shown. The speed, fall and drag it measured were right (`tests/acceptance/coverage/m01.md`).

## The gap

Nothing of M06-016 is left to build. Its cause is that a put for a turn comes at most once in 0.15 s, which keeps other players from seeing the climber dip at each put (`docs/animations.md`, "What other machines see of a put"): with that wait alone changed, in `sp-cba`, 50 of 68 frames of the turns at 360 degrees a second had a foot more than 0.16 m off the wall or in it at 0.15 s, 26 at 0.05 s and none with no wait (`r-20261228-151918-3`). ROPE-03 says that a lip up to 1.05 m above the touch counts, which M06-017 asked.

`backend/climb/CLB-03-feet-on-the-wall-at-every-turn` fails now and then on one frame in which a turned walk is put back a loop. The test is right and the frame is drawn wrong; no form of the put mends it, and what is left to try is a new layout of the walks, which is DEF-12's (`plan/deferred/12-a-rope-walk-first-played-outside-a-hold.md`).

### The trade in multiplayer

In `dedicated-hc-cba`, `p1` hangs at rest and turns 100 degrees to both sides and back, with the wait between two puts for a turn at three values, the mod as built otherwise. What `p1` sees of its feet, against how far below `p1` the server and the headless client draw it at worst (`r-20261228-165623-40`, and `r-20261228-165426-39`, whose readings are whole though the machine's frame rate ended it). The bars are 0.16 m for the feet and 0.12 m for the dip.

| Wait | Degrees a second | Frames with a foot over 0.16 m | Furthest off the wall | Drawn below by others |
| --- | --- | --- | --- | --- |
| 0.15 s, as built | 360 | 35 to 41 of 68 | 0.51 to 0.58 m | 0.04 to 0.10 m, once 0.22 m |
| 0.15 s, as built | 180 | 42, 47 of 136 | 0.32 m | 0.07 to 0.10 m |
| 0.15 s, as built | 90 | 47, 48 of 268 | 0.20 m | 0.09 to 0.10 m |
| 0.05 s | 360 | 11, 12 of 68 | 0.23 to 0.24 m | 0.60 to 1.34 m, once 2.9 m |
| none | 360 | 0 of 68 | 0.15 m | 0.59 to 0.69 m |
| none | 180 | 0 of 136 | 0.13 m | 1.2 to 1.3 m |
| none | 90 | 0 of 268 | 0.12 m | 0.83 to 1.1 m |

Every watcher drew `p1` where it hung again at the end of each turn. No value holds both bars. The user chose the wait as built, 2026-12-28 (`human:casvanluijtelaar`): "keep it as is. A", A being 0.15 s, so other players see a steady climber and the climber's own feet swing off the wall in a fast turn. CLB-03, US-008 criterion 2 and section 1 of `spec/04-functional-requirements.md` say so.

## Options

1. Fix both in the next update. For M06-016, put the pose in every frame where no other machine draws the climber, in singleplayer, where it costs nobody a dip. That is built; in multiplayer the wait is 0.15 s, by the user's decision.
2. Leave M06-017 to M14, which changes what a hook does without an edge. M14 keeps ROPE-03's bar for a hook that touches a face below a lip, so the fault would have to be fixed there all the same.
3. Change the promises to what the mod does.

## Recommendation

Option 1. What is left of this item is the frame at a loop put back (DEF-12), THR-01's check, and the test developer's verifying of both findings.

## Acceptance criteria

- `acceptance/m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn` and `acceptance/m01/US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet` pass, and the test developer has closed M06-016 and M06-017.
- `backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall` still passes in `dedicated-hc-cba`.
- `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` passes.
- The test developer has mended THR-01's check, and it passes in a session after the rest of M01.
