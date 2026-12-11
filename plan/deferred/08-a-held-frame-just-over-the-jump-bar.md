---
type: Deferred
title: A held frame just over the jump bar
description: "Keeping every watcher's drawing of a swinging climber under MP-06's 0.1 m change of a frame's step when the climber's game holds one frame half a second, which about one hitched swing in six still passes by up to 0.02 m."
id: DEF-08
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-11T04:00:00+01:00 }
---

# A held frame just over the jump bar

## Summary

US-074 criterion 3 and MP-06 promise that another player sees no jump when a swinging climber's game holds one frame half a second, and SPK-08 holds "no jump" to a change of a frame's step of at most 0.1 m where another machine draws the climber. Finding M02-007 had two fix rounds, the cap. After the second round the helper the climber hangs from carries no velocity, and other machines draw it where the climber's machine last put it (`docs/climbing.md`, "The swing"). The coordinator deferred the rest on 2026-12-11.

## Current behaviour

On a dedicated server with a headless client, `dedicated-hc-cba`, one frame on the climber's machine is held 0.54 s while it swings at about 1.9 m/s:

| Build | Check `acceptance/m02/US-074-a-long-frame-does-not-fling-me` | Test `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` |
|---|---|---|
| The helper carries the swing's velocity (finding M02-007) | 0.12 to 0.14 m | |
| The helper carries the velocity scaled to 0.05 s over a long frame | 3 of 3 over: 0.107 to 0.258 m | 4 of 4 over: 0.127 to 0.151 m |
| The helper carries no velocity | 6 of 7 within (`r-20261211-014305-12`, `r-20261211-015412-14`); the verify round, 10 of 12 within, with 0.100075 m (one step of 0.103 m) and 0.119 m over | 2 of 2 within, 0.06 to 0.1 m |

With no hitch, an even swing or climb is drawn with a change of a frame's step of 0.03 to 0.05 m. On the climber's own machine the held frame moves the swing no more than 0.05 s of it, as criterion 1 asks, in every run.

## The gap

About one hitched swing in six is drawn with a step change 0.0001 m to 0.02 m over the bar. The likely reading, not a proven one, is that the climber's machine sends nothing during the held frame. After it, the updates the server and the headless client receive come bunched, so one watcher frame takes up two frames' worth of the swing at once. The mod cannot foresee a held frame, and moving the climber further in it would break criterion 1.

## Options

1. **Smooth on the watcher.** Each watcher draws the climber by its own easing toward the positions it receives. It would hold any step change to a set rate, at the cost of a per-frame handler on every machine for every climber, and a lag behind the climber's own machine.
2. **Run the swing on every machine.** Send the swing's state (top, hands, velocity, length, input) a few times a second and step it locally on each machine, as the line of the grapple gun is posed. No network bunching would show, at the cost of the swing and its keep-out rays on every machine (PERF-02).
3. **Accept the bar as met within the network's jitter.** Hold a hitched swing to 0.12 m in SPK-08's terms, or count the bar over several runs.
4. **Leave it.** A step 0.02 m over the bar at most, after a half-second freeze on another player's machine.

## Recommendation

Option 4 for now, and option 1 if the user sees the jump in the G7 hand over of a hitched swing. Option 2 only together with DEF-03's dynamic rope, which needs the swing on every machine anyway.

## Acceptance criteria

1. `acceptance/m02/US-074-a-long-frame-does-not-fling-me` passes 20 of 20 in `dedicated-hc-cba`, with no change of a frame's step over 0.1 m on the server or the headless client.
2. `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` passes 20 of 20 in `dedicated-hc-cba` and `dedicated-hc-cba-ace`.
3. An even swing and climb are still drawn with a change of a frame's step of at most 0.05 m (`backend/spk/SPK-08-watcher`, `acceptance/m03/US-057-1-2-watchers-see-a-smooth-climb-and-stop`).
4. The climber's own machine moves no more than 0.05 s of the swing in a held frame (US-074 criterion 1).
