---
type: Finding
title: "M02-007 When a climber's game stutters mid-swing, other machines see them jump"
description: "On a dedicated server, one half-second frame on a swinging climber's machine makes the server and the headless client draw the climber with a change of a frame's step of 0.12 to 0.14 m, over the 0.1 m that reads as no jump."
id: M02-007
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-074-a-long-frame-does-not-fling-me]
stories: [US-074]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T00:30:00+01:00
    note: "In a frame longer than 0.05 s the helper carries the swing's velocity scaled to 0.05 s over the frame, so the game moves it no further than the swing goes and other machines do not draw the climber ahead and pull them back (docs/climbing.md, \"The swing\"). Test backend/climb/US-074-watchers-see-no-jump-in-a-long-frame. Pending its runs: neither the test nor the finding's check has run on this code yet."
  - by: claude-code/backend
    at: 2026-12-11T03:10:00+01:00
    note: "Ran on this code, and the first answer did not hold: with the scaled velocity the finding's check failed 3 of 3 in dedicated-hc-cba (0.107 to 0.258 m) and the test failed 4 of 4 (0.127 to 0.151 m). The helper now carries no velocity and is put where the swing has it each frame, so other machines do not run the climber on during a held frame (docs/climbing.md, \"The swing\"). In dedicated-hc-cba the finding's check passed 6 of 7 (1 at 0.119 m, r-20261211-014305-12; 5 of 5 in r-20261211-015412-14), and the test passed 2 of 2 (0.06 to 0.1 m). acceptance/m03/US-057-1-2-watchers-see-a-smooth-climb-and-stop, backend/climb/US-057-watchers-see-the-climber-stop and backend/spk/SPK-08-watcher passed (r-20261211-014611-13). The check also passed in sp-cba and sp-cba-ace. One run in seven over the bar remains."
  - by: claude-code/backend
    at: 2026-12-11T04:00:00+01:00
    note: "Deferred as DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md) after its two fix rounds. The verify round found 2 of 12 hitched swings drawn just over the bar, 0.100075 m and 0.119 m. DEF-08 holds the readings, the options and the acceptance criteria. The code is unchanged in this round."
verified:
  - by: claude-code/tester
    at: 2026-12-11T07:56:00+01:00
    note: "Closed as deferred to DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), not as held: the promise is not met in about one hitched swing in six. acceptance/m02/US-074-a-long-frame-does-not-fling-me holds criterion 3 alone, tagged DEF-08 and not acceptance-m02, so G6 leaves it out and --tag DEF-08 runs it for DEF-08's acceptance criterion 1 (spec/07-tech-stack.md, section 6.7, \"The filter\"). Criteria 1 and 2 are acceptance/m02/US-074-1-2-a-long-frame-moves-me-no-further, in G6."
---

# M02-007 When a climber's game stutters mid-swing, other machines see them jump

## The promise

US-074 criterion 3: "I stay on the rope through it, and another player sees no jump." MP-06 and `docs/climbing.md`, "The swing": "Every other machine draws the helper, a physics object, smoothly from its velocity, and the unit with it". "No jump" is read as SPK-08 reads "without jumps": no change of a frame's step over 0.1 m while the climber moves (`tests/acceptance/docs/m02-suite.md`, "Climbing and reading a swing").

## What the mod does

In `dedicated-hc-cba` and `dedicated-hc-cba-ace`, p1 hangs on M00's face with 6 m of rope above its hands, pushes off, and 0.4 s later, swinging out at 2.2 to 2.4 m/s, one frame on p1's machine is held 0.54 s. On p1's own machine the swing holds the promise: in that frame p1 moves 0.07 to 0.08 m, within 0.05 s of its swing, and swings on, on the rope. The server and hc1 log `getPosASLVisual` of p1's unit each frame, at about 46 frames a second:

| Run | Setup | server: largest change of a frame's step, largest step | hc1: the same |
|---|---|---|---|
| `r-20261210-213402-12` | `dedicated-hc-cba` | 0.069 m, 0.092 m | 0.116 m, 0.092 m |
| `r-20261210-214935-13` | `dedicated-hc-cba-ace` | 0.125 m, 0.112 m | 0.140 m, 0.227 m |

Without the long frame, the same push off and its swing back are drawn on both machines within the bar in both setups (`acceptance/m02/US-067-1-push-off-straight-out-and-back`, G6 runs above), so the jump comes with the climber's stutter.

## What it costs the player

Every other player sees a climber whose game hitches snap a hand's width or more mid-swing, which reads as a glitch and makes a climber under fire harder to track for friend and foe. Stutters are common on busy servers and slow machines, the case US-074 exists for.

## The checks

`acceptance/m02/US-074-a-long-frame-does-not-fling-me`, tagged `M02-007` and `DEF-08`, in `dedicated-hc-*`, waiting on DEF-08 and so out of G6: on a dedicated server the server and hc1 draw the hitched swing with no change of a frame's step over 0.1 m. It fails with "server draws the hitched swing without a jump" or "hc1 draws the hitched swing without a jump".

## What the mod does at the verify of 2026-12-11

On `main` at 90d000b, with the helper carrying no velocity, the watchers in `dedicated-hc-cba` mostly hold the bar, and not every time. Over the five runs of the check that reached a verdict, the largest change of a frame's step on the server and on hc1, each running at 44 to 46 frames a second:

| Run | server | hc1 |
|---|---|---|
| `r-20261211-024407-6`, repeat 1 | 0.082 m | **0.100 m** (0.100075), largest step 0.103 m |
| `r-20261211-024407-6`, repeats 2 and 3 | 0.033 m, 0.033 m | 0.050 m, 0.068 m |
| `r-20261211-024652-7`, repeats 1 and 3 | 0.037 m, 0.050 m | 0.058 m, 0.092 m |

A repeat ended `invalid` with p1 under 10 frames a second, in which the server drew 0.114 m. On p1's own machine the long frame moved p1 0.075 to 0.088 m, within 0.05 s of its 1.9 to 2.3 m/s swing, and p1 stayed on the rope every time; in `sp-cba` (three runs) and `sp-cba-ace` (one) the check passed. The bar is the spec's (`spec/04-functional-requirements.md`, section 1, "A smooth climb as another machine draws it") and the watchers ran above the 35 frames a second the suite watches at, so a step of 0.103 m in one of hc1's frames, twice the swing's 0.05 m, is the mod's. With the backend's own runs, two of twelve hitched swings are drawn over the bar.
