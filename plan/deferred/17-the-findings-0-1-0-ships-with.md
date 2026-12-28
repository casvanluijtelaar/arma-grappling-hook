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

G6 on `28a7c76` raised two findings against the mod, and the user ended that run as good enough. Release 0.1.0 was published with both, to be fixed in the next update; that is how the user's words were read, and they were told so. A third check, THR-01's, fails with no broken promise shown. M06 closed with all three open (`plan/milestones/m06.md`, "Close"). M14 takes them (`plan/milestones/m14.md`, "The order of the build"). The fix of M06-017 is on `main` (`005d7a4`) and waits on the test developer to verify it.

## Current behaviour

- **M06-016** (`tests/acceptance/findings/m06/016-a-climber-s-feet-leave-the-wall-while-they-turn-fast.md`): turning at 360 degrees a second at a wall, a climber sees their feet up to 0.56 m off it for up to 0.05 s at a time; at 90 degrees a second they stay on it.
- **M06-017** (`tests/acceptance/findings/m06/017-some-hooks-that-touch-the-front-of-a-balcony-s-floor-miss.md`): 71 of 78 hooks that touch the front of a balcony's floor catch, against ROPE-03's 95 in 100. The seven misses lie in a strip less than 0.01 m high.
- **THR-01's check**, `acceptance/m01/THR-01-a-throwable-with-the-launch-speed`: passed once, then failed 6 of 6 because the player looked up, why is not shown. The speed, fall and drag it measured were right (`tests/acceptance/coverage/m01.md`).

## The gap

US-008 criterion 2 and ROPE-03 do not hold whole, so G6 of M06 did not pass. The cause of neither finding is proven. For M06-016 the likely one is that a put for a turn comes at most once in 0.15 s, which keeps other players from seeing the climber dip at each put (`docs/animations.md`, "What other machines see of a put"). ROPE-03 says that a lip up to 1.05 m above the touch counts, which M06-017 asked.

## Options

1. Fix both in the next update. For M06-016, put the pose more often in a fast turn, first where no other machine draws the climber, as in singleplayer, where it costs nobody a dip.
2. Leave M06-017 to M14, which changes what a hook does without an edge. M14 keeps ROPE-03's bar for a hook that touches a face below a lip, so the fault would have to be fixed there all the same.
3. Change the promises to what the mod does.

## Recommendation

Option 1. For a climber others watch, a remedy that costs them more dips is a trade between CLB-03 and MP-06, and the user's to make.

## Acceptance criteria

- `acceptance/m05/US-008-2-5-my-feet-stay-on-the-wall-while-i-turn` and `acceptance/m01/US-025-6-2-the-edge-of-a-balcony-s-floor-below-its-parapet` pass, and the test developer has closed M06-016 and M06-017.
- `backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall` still passes in `dedicated-hc-cba`.
- `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` passes.
- The test developer has mended THR-01's check, and it passes in a session after the rest of M01.
