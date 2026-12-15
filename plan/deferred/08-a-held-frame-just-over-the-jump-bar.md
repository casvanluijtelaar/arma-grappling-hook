---
type: Deferred
title: A held frame just over the jump bar
description: "Keeping every watcher's drawing of a climber under MP-06's 0.1 m change of a frame's step where the climber's updates reach it unevenly: a held frame mid-swing, a slide in a swing (M02-012) and the frames right after a let go (M02-011), which pass the bar by up to 0.04 m in the check and by up to 0.4 m in a long fall."
id: DEF-08
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-11T04:00:00+01:00 }
---

# A held frame just over the jump bar

## Summary

US-074 criterion 3, US-070 criterion 5 and MP-06 promise that another player sees a climber swing, slide and let go without jumps, and SPK-08 holds "no jump" to a change of a frame's step of at most 0.1 m where another machine draws the climber. Finding M02-007 had two fix rounds, the cap. The helper the climber hangs from carries no velocity, and other machines draw it where the climber's machine last put it (`docs/climbing.md`, "The swing"). The coordinator deferred the rest on 2026-12-11. Findings M02-011 and M02-012 hit the same limit in `acceptance/m02/US-070-swing-in-through-an-opening`, and their first fix round, on 2026-12-15, found no change in the mod that holds every case under the bar.

## Current behaviour

On a dedicated server with a headless client, `dedicated-hc-cba`.

**A held frame.** One frame on the climber's machine is held 0.54 s while it swings at about 1.9 m/s:

| Build | Check `acceptance/m02/US-074-a-long-frame-does-not-fling-me` | Test `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` |
|---|---|---|
| The helper carries the swing's velocity | 0.12 to 0.14 m (M02-007); 3 of 4 over, 0.104 to 0.114 m (2026-12-15, `r-20261215-190418-29`) | 3 of 3 within, 0.04 to 0.06 m |
| The helper carries half the swing's velocity | 4 of 4 within (`r-20261215-190513-30`) | |
| The helper carries the velocity scaled to 0.05 s over a long frame | 3 of 3 over: 0.107 to 0.258 m | 4 of 4 over: 0.127 to 0.151 m |
| The helper carries no velocity (the build) | 6 of 7 within; the verify round, 10 of 12 within, with 0.100075 m and 0.119 m over | 2 of 2 within, 0.06 to 0.1 m |

**A slide in a swing (M02-012).** p1 hangs 6 m below the top, pushes off, and 0.3 s later slides at 3 m/s to 14 m while the swing carries it. The server and `hc1` draw p1's feet standing still for a few frames, then a step of up to 0.24 m (M02-012, in `dedicated-hc-cba-ace`), and in `dedicated-hc-cba`, 2026-12-15, the largest change of a frame's step is 0.106 to 0.167 m in 4 of 5 slides. With the helper carrying the swing's velocity, 3 of 3 slides are within, 0.035 to 0.055 m (`r-20261215-185713-24`); with half of it, 2 of 4 are within and 2 over, 0.107 and 0.122 m. Velocity on the helper helps the slide and hurts the held frame: the watcher carries the helper on at the velocity it last had, which fills a gap in updates that come late and overshoots a frame the climber's machine held.

**A let go (M02-011).** The finding saw the server and `hc1` draw the climber 0.57 to 0.61 m further into the gap in one frame at the let go. On 2026-12-15 the same check on the same mod draws the let go with the step-off pose (`LadderCivilTopOff`), which the server and `hc1` play from the hold's end, and the largest change at the let go is 0.100 to 0.104 m: the drawn feet stand still three frames after the unit is detached and then move at about 0.1 m a frame. The whole check passes 2 of 3 (`r-20261215-191328-34`) and fails the third with 0.104 m. On a let go 16 m up in open air the server draws the falling unit standing still about 0.19 s after the detach and catches it up in one step, 0.35 to 0.41 m (3 of 3), whatever the climber's machine does: a unit just detached from the helper has no updates of its own on the other machines yet.

These were tried on the climber's machine and do not hold every case under the bar:

- The fall carried on the helper until landing (no detach in the air): the fall is drawn within the bar, but an attached unit reads no velocity, the check reads it as landed where it let go, and the landing's shift is drawn as a 0.5 m jump.
- The let go's shift toward the face given as velocity over the step-off pose's 0.45 s instead of a move: the first frames after the detach are the same, 0.1 m, and the unit slides on along the floor.

With no hitch, an even swing or climb is drawn with a change of a frame's step of 0.03 to 0.05 m. On the climber's own machine the held frame moves the swing no more than 0.05 s of it, as US-074 criterion 1 asks, in every run.

## The gap

Where the updates the server and the headless client receive about the climber come late, bunched or not yet at all, as after a held frame, during a slide and right after the detach of a let go, one watcher frame takes up two or more frames of the move at once. Under the bar on one machine's view is at most 0.1 m; these cases pass it by up to 0.04 m in the check and up to 0.4 m in a long fall after a let go. The mod cannot foresee a held frame, cannot send the server a detached unit's first update sooner, and moving the climber further in a held frame would break US-074 criterion 1.

## Options

1. **Smooth on the watcher.** Each watcher draws the climber by its own easing toward the positions it receives, the helper while the climber hangs and the unit for a short while after a let go. It would hold any step change to a set rate, at the cost of a per-frame handler on every machine for every climber, and a lag behind the climber's own machine.
2. **Run the swing on every machine.** Send the swing's state (top, hands, velocity, length, input) a few times a second and step it locally on each machine, as the line of the grapple gun is posed. No network bunching would show while the climber hangs, at the cost of the swing and its keep-out rays on every machine (PERF-02). It does not cover the let go.
3. **Accept the bar as met within the network's jitter.** Hold these cases to 0.15 m in SPK-08's terms for the check's scenes, or count the bar over several runs, and hold a long fall's first catch up to a separate bar.
4. **Leave it.** A step up to 0.04 m over the bar in the scenes the checks use, after a short freeze on another player's machine, and a catch up of up to 0.4 m after a let go high above the ground.

## Recommendation

Option 1 if the user sees the jump in the G7 hand over of a hitched swing, a slide in a swing or a let go, otherwise option 4 for now. Option 2 only together with DEF-03's dynamic rope, which needs the swing on every machine anyway. Findings M02-011 and M02-012 stay open on this item until it is taken up.

## Acceptance criteria

1. `acceptance/m02/US-074-a-long-frame-does-not-fling-me` passes 20 of 20 in `dedicated-hc-cba`, with no change of a frame's step over 0.1 m on the server or the headless client.
2. `acceptance/m02/US-070-swing-in-through-an-opening` passes 20 of 20 in `dedicated-hc-cba` and `dedicated-hc-cba-ace`.
3. `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` passes 20 of 20 in `dedicated-hc-cba` and `dedicated-hc-cba-ace`.
4. A backend test of a slide in a swing (p1 6 m below the top pushes off and 0.3 s later slides to 14 m) and one of a let go 16 m up in open air, each logging every frame where the server and `hc1` draw p1's feet, the middle of the drawn `leftfoot` and `rightfoot`, find no change of a frame's step over 0.1 m on the frames moving faster than 0.3 m/s, 20 of 20 in both setups.
5. An even swing and climb are still drawn with a change of a frame's step of at most 0.05 m (`backend/spk/SPK-08-watcher`, `acceptance/m03/US-057-1-2-watchers-see-a-smooth-climb-and-stop`).
6. The climber's own machine moves no more than 0.05 s of the swing in a held frame (US-074 criterion 1).
