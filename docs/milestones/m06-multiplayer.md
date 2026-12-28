---
type: Milestone Report
title: "M06 The multiplayer checks of 0.1.0"
description: "The checks with two players, a headless client and a late joiner run against the published release 0.1.0: each check with its setup, run id and result, PERF-05's frame rates with and without ropes, the three checks that fail and the user's word on each, the user's looks with a second player, and what was not run."
milestone: M06
status: stable
generated: { by: "claude-code/backend", at: 2026-12-28T11:30:00+01:00 }
---

# M06 The multiplayer checks of 0.1.0

The runs of 2026-12-28 against release 0.1.0, at `5bf021a`, whose `addons/` is that of the published `28a7c76` (`git diff --quiet 28a7c76 5bf021a -- addons` exits 0). The mod was built from it by `tests\backend\rebuild.cmd`; the copy the Workshop delivers was not what these runs loaded. Shakedown 0.2.6, HEMTT 1.25.0, game 2.22.154089, CBA_A3 3.20.0.261124, ACE3 3.21.4.117. `hemtt check` and `hemtt script check_names` pass. No mod code and no check was changed.

Of the 21 pairs of a check and a setup, 17 pass and 4 fail, each of the 4 in every run. The 4 are three checks, as PERF-05 fails in both its setups. No run ended `invalid`, no script error was raised on any machine, and no check read a climber dropped from a rope they should have stayed on. The user takes the three failures as they are for 0.1.0; the spec and the checks stay as they stand.

## The runs

| Setup | Run | Summary |
|---|---|---|
| `dedicated-two-cba` | `r-20261228-091122-1` | PERF-05: 0 passed, 1 failed |
| `dedicated-two-cba` | `r-20261228-091544-2` | PERF-05, `--repeat 3`: 0 passed, 3 failed |
| `dedicated-two-cba-ace` | `r-20261228-092304-3` | PERF-05: 0 passed, 1 failed |
| `dedicated-two-cba-ace` | `r-20261228-092727-4` | PERF-05, `--repeat 3`: 0 passed, 3 failed |
| `dedicated-two-cba` | `r-20261228-093504-5` | 6 passed, 1 failed |
| `dedicated-two-cba` | `r-20261228-093959-6` | ROPE-11, `--repeat 3`: 0 passed, 3 failed |
| `dedicated-hc-cba` | `r-20261228-094314-7` | 9 passed, 1 failed |
| `dedicated-hc-cba` | `r-20261228-095024-8` | CLB-10-MP-02, `--repeat 3`: 0 passed, 3 failed |
| `dedicated-late-cba` | `r-20261228-095316-9` | 2 passed, 0 failed |

## Each check

| Check | Setup | Run | Result |
|---|---|---|---|
| `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` | `dedicated-two-cba` | `-1`, `-2` | **fail**, 4 of 4 |
| the same | `dedicated-two-cba-ace` | `-3`, `-4` | **fail**, 4 of 4 |
| `backend/throw/ROPE-11-another-player-draws-the-hook-at-its-rope-s-end` | `dedicated-two-cba` | `-5`, `-6` | **fail**, 4 of 4 |
| `acceptance/m17/US-076-2-4-another-player-sees-a-hook-that-catches-fly-in-and-its-rope-take-the-loose-rope-s-place` | `dedicated-two-cba` | `-5` | pass |
| `acceptance/m17/US-076-4-another-player-sees-each-hook-fly-with-one-rope-and-lie-where-it-lies` | `dedicated-two-cba` | `-5` | pass |
| `acceptance/m02/MP-06-another-player-sees-the-walk-and-the-push-off` | `dedicated-two-cba` | `-5` | pass |
| `acceptance/m06/PERF-02-a-watcher-draws-a-climber-s-rope-within-its-budget` | `dedicated-two-cba` | `-5` | pass |
| `acceptance/m06/US-048-3-another-player-on-another-rope-leaves-me-on-mine` | `dedicated-two-cba` | `-5` | pass |
| `acceptance/m06/AUTH-07-a-player-cannot-call-the-mod-s-functions-on-another-player` | `dedicated-two-cba` | `-5` | pass |
| `backend/start/G5-start` | `dedicated-hc-cba` | `-7` | pass |
| `backend/rope/CTL-02-actions-after-respawn` | `dedicated-hc-cba` | `-7` | pass |
| `backend/rope/US-029-holder-leaves` | `dedicated-hc-cba` | `-7` | pass |
| `backend/rope/ROPE-03-a-dedicated-server-s-edge-rays-look-past-a-loose-rope` | `dedicated-hc-cba` | `-7` | pass |
| `backend/climb/CLB-10-a-climber-stays-on-through-a-stalling-server-and-long-frames` | `dedicated-hc-cba` | `-7` | pass |
| `acceptance/m02/US-073-a-modified-client-swings-beyond-the-rope` | `dedicated-hc-cba` | `-7` | pass |
| `acceptance/m06/CLB-10-MP-02-put-elsewhere-a-climber-stays-there-and-the-rope-is-free` | `dedicated-hc-cba` | `-7`, `-8` | **fail**, 4 of 4 |
| `acceptance/m06/MP-02-a-leave-the-server-never-heard-frees-the-rope-when-that-player-next-asks` | `dedicated-hc-cba` | `-7` | pass |
| `acceptance/m06/US-048-2-i-stay-on-through-a-stalling-server-and-a-stuttering-game` | `dedicated-hc-cba` | `-7` | pass |
| `acceptance/m06/US-048-4-US-054-3-a-blocked-call-drops-nobody` | `dedicated-hc-cba` | `-7` | pass |
| `acceptance/m17/US-030-2-US-076-4-a-late-joiner-sees-each-missed-hook-with-its-one-rope` | `dedicated-late-cba` | `-9` | pass |
| `acceptance/m04/US-030-1-3-a-late-joiner-sees-every-rope-as-it-is-and-can-use-it` | `dedicated-late-cba` | `-9` | pass |

The slow steps are the joins, 62 to 66 s each; the readings of PERF-05, about 30 s each; and the steps that stall a machine, hold frames, watch a walk or play a scene through, 11 to 50 s each.

## What fails

### PERF-05

Frames a second. Without ropes is the mean of the readings before and after; the bar is a ratio of 0.85. The check stops at p1, so p2's ratio is worked out here from its readings.

| Setup | Execution | Server without, with | p1 without, with, ratio | p2 without, with, ratio |
|---|---|---|---|---|
| `dedicated-two-cba` | `-1` | 48.0, 47.9 | 152.5, 119.8, 0.786 | 152.0, 119.7, 0.788 |
| `dedicated-two-cba` | `-2` #1 | 47.9, 47.9 | 150.9, 119.6, 0.793 | 150.2, 119.3, 0.795 |
| `dedicated-two-cba` | `-2` #2 | 48.0, 47.9 | 151.9, 119.7, 0.788 | 151.1, 119.8, 0.793 |
| `dedicated-two-cba` | `-2` #3 | 48.0, 47.9 | 150.8, 119.7, 0.794 | 151.5, 119.4, 0.788 |
| `dedicated-two-cba-ace` | `-3` | 47.8, 47.9 | 154.0, 118.7, 0.771 | 152.3, 118.7, 0.779 |
| `dedicated-two-cba-ace` | `-4` #1 | 47.9, 47.9 | 151.7, 119.1, 0.785 | 152.3, 119.0, 0.781 |
| `dedicated-two-cba-ace` | `-4` #2 | 47.9, 47.9 | 152.0, 118.8, 0.782 | 152.6, 118.8, 0.779 |
| `dedicated-two-cba-ace` | `-4` #3 | 47.9, 47.9 | 152.6, 119.5, 0.783 | 152.5, 119.7, 0.785 |

The server pays nothing. A client's frame goes from about 6.6 ms to 8.4 ms, 1.7 to 1.9 ms more. PERF-05 derives its 15 % from a frame of 16.7 ms and two held ropes at PERF-02's 1.30 ms each, 2.6 ms: the added time is within that, and on a frame of 16.7 ms it would be 9 to 10 %. On a frame this short the same time is more than 15 %, so the promise as written does not hold here. **The user finds it acceptable.**

### ROPE-11, the gun's hook seen by another player

p2 sees a hook thrown onto open ground for most of its flight: shown for 108, 100, 120 and 110 frames, hidden for 24, 24, 23 and 32. The grapple gun's hook fired low into the face beside it is shown for 14, 12, 16 and 18 frames and hidden for 30, 32, 30 and 23, where the check wants fewer hidden than shown. In every frame a hook shows it is on its rope, 0 m off. **The user finds it acceptable.**

### CLB-10 and MP-02, a climber put into a vehicle

The check wants p1 in the vehicle in every frame after a script puts them there from the rope. p1 is in no vehicle for 4, 4, 5 and 5 frames, of 443, 443, 466 and 487. The mod has them off the rope after 0.03 to 0.04 s and never on it again, and the rope is free within a second. The check ends at this step, so what it holds after the vehicle was not reached. **The user approved it with the looks below.**

## The user's looks with a second player

The user looked at 0.1.0 with a second player, and reported to this round. This round set up a Shakedown session for it, `s-20261228-102007`, `dedicated-two-cba`: a dedicated server and two game clients on one machine, with two stacks of containers and a crate of hooks. No script error was raised in it.

| Look | The user's answer |
|---|---|
| A hook that catches: the other sees it fly and the rope hang | good |
| A hook that misses: the other sees it lying there | good |
| A hook that misses: the other can pick it up | **no**: p1 cannot pick up p2's missed hook, nor p2 p1's; not a blocker |
| Fire the grapple gun, get on and ride the motor up | good |
| Climb, slide, push off and swing look smooth to the other | good |
| A rope someone is on is refused, and works after they let go | good |
| One disconnects on a rope and the other can use it | good |
| Climb over at the top and retrieve the rope | good |
| Nobody kicked or shown an error | good |
| The Workshop version of the mod on a dedicated server, with its key | checked by the user |
| BattlEye on, with the README's exception | checked by the user |
| Two players over the internet | checked by the user |

The last three rows are the user's word. The user did them outside this round, which did not run them and holds no log of them; its own session loaded the build above with no key and no BattlEye.

### Another player's missed hook cannot be picked up

THR-03 and US-016 criterion 3 promise that any player can take a missed hook. The user could not take the other player's, in either direction. The cause is not shown, and two things bear on it:

- **The players' inventories were full.** This round gave each player three of each hook, and only one of six gun hooks fitted. The game offers no Take for an item that does not fit (THR-03). A player's own hook fits in the room its throw left, and the other player's may not, which looks the same as what the user met.
- **The server refused `agh_fnc_srvTaken`**, the report that a hook was taken, two times over, two lines each, all from one client (`AGH|refused|agh_fnc_srvTaken|4`). That client's game had by then emptied a missed hook's holder. Whose hook it was, and why the server refused, is not shown.

To settle it, take the other player's missed hook again with room in the inventory. If that fails too, THR-03 is broken for a second player and needs a finding. No check of this round has one player take another's missed hook.

## What was not run

- What `CLB-10-MP-02` holds after its vehicle step.
- The pick-up of another player's missed hook with room in the inventory.
- Every check the round was not asked for, the other checks in `dedicated-hc-cba-ace` and `dedicated-late-cba-ace` among them.
- A measure of the lowest free memory in each setup.
