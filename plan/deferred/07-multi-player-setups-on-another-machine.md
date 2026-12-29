---
type: Deferred
title: The setups with two players
description: "Running the setups with two players, dedicated-two-* and dedicated-late-*, in G4 and G6 on the machine that holds the checkout, so the promises only they show are checked, and the looks with a second player that M00 to M05 and M17 carried here; M06 ran them before its own work, and they have not run on release 0.1.0."
id: DEF-07
state: open
milestone: null
generated: { by: "claude-code/writer", at: 2026-12-10T07:45:38+01:00 }
---

# The setups with two players

## Summary

The setups with more than one player, `dedicated-two-cba`, `dedicated-two-cba-ace`, `dedicated-late-cba` and `dedicated-late-cba-ace`, show the promises no other setup shows: a second player who watches, is refused or forges a request, a rope its placer left, and a player who joins in progress. The user decided on 2026-12-10 (`human:casvanluijtelaar`) that the machine the project then ran on could not carry them, and on 2026-12-22 that the machine that holds the checkout, 4 cores and 8 threads with 16 GB, runs them (`spec/07-tech-stack.md`, section 6.7, "The setups with two players run here"). M00 to M05 and M17 closed without their runs and their looks with a second player, which this item carries to M06; M06 runs them first, before its own work (`plan/milestones/m06.md`, "The order of the work").

## Current behaviour

The backend's checks that name these setups ran on 2026-12-22, one `shakedown run --setup` per setup, at `main` (`docs/milestones/m06.md`, "DEF-07 on this machine"):

- `dedicated-two-*`: `backend/climb/PR-07-get-on-climb-let-go`, `backend/rope/AUTH-03-forged-requests`, `backend/rope/PR-10-retrieve`, `backend/rope/US-031-placer-leaves` and `backend/rope/US-036-two-players-grab-at-once` pass in both setups.
- `dedicated-late-*`: `backend/rope/PR-12-late-joiner` and `backend/anims/PLAT-04-late-joiner-sees-no-rope-state-of-a-downed-climber` pass in both setups; `backend/climb/US-057-late-joiner-sees-a-smooth-climb` fails in both, the late joiner drawing the climber 1.4 m off in one frame.

The failure was not the late joiner's. A put of the climber's animation on their own machine had every other machine draw them falling until the engine's next update after it, and since the rope states of the turn on the wall (CLB-03) the climber's machine put it each loop of a walk; the server and the headless client drew it the same way (`docs/milestones/m06.md`, "A watcher on a dedicated server saw the climber jump"). The climber's machine now puts the climber as seldom as it can and kicks the unit at each put that is left (`docs/animations.md`, "What other machines see of a put"); every backend check that names a dedicated setup with a watcher or a late joiner passes with it, `US-057-late-joiner-sees-a-smooth-climb` in both `dedicated-late-*` setups with no move back down (`r-20261222-213200-44`, `r-20261222-213504-45`), and the five of `dedicated-two-*` pass in both (`r-20261222-212655-42`, `r-20261222-212916-43`). A climber walking turned more than 5.5° from the wall, or turning on it, is drawn up to about 0.1 m low for a few frames at each put, which the user took for release 0.1.0 on 2026-12-26 (the report, "What MP-06 leaves open"). The kick at a put lasts three frames more, as a kick in its frame alone now and then left every other machine drawing a climber at rest after a turn on the ground; `US-057-watchers-see-a-climber-turn-on-the-wall` passes `--repeat 5` in `dedicated-hc-cba` and `dedicated-hc-cba-ace` with it, and turning at rest is drawn at most 0.04 m back down. `SPK-08-watcher` shows a catch up of 0.101 to 0.109 m as a push off comes back to the wall when the watchers draw about 50 frames a second, against its 0.1 m bar, which stays open (the report, "MP-06's watchers").

The acceptance suite's checks in these setups ran on 2026-12-22 and raised M06-001 to M06-003: another player saw a hook fly metres ahead of its rope, a dedicated server's edge rays met the loose rope lying over the lip and missed throws they should have caught, and the server's rope of the contract, `[anchor] call agh_fnc_ropePose`, left out the hip. All three are fixed and their checks pass (`docs/milestones/m06.md`, "M06-001 to M06-003").

Every look with a second player below has its G7 hand over, which waits for the user, each run alone with `shakedown run --setup <setup> <id>`, `shakedown list --tag G7-m06` listing those of M06:

| Look (Recommendation) | Hand over | Setup |
|---|---|---|
| M01: a hook's cling about 50 m away | `backend/g7/FB-02-hooks-heard-by-a-second-player` | `dedicated-two-cba`; skipped by the user on 2026-12-26 (`human:casvanluijtelaar`), as Shakedown 0.2.1 starts every game client with `-noSound`, so nothing is heard; can be heard with `--sound p2` |
| M02: the swing, walking the wall, pushing off, letting go, from a watcher's seat | `backend/g7/MP-06-watch-a-swing-a-walk-and-a-push-off`; the swing onto a balcony is M17's below | `dedicated-two-cba` |
| M03: a climber seen by a second player and by a late joiner | `backend/g7/US-057-watch-a-climber`, `backend/g7/US-057-watch-a-climber-after-joining-late` | `dedicated-two-cba`, `dedicated-late-cba` |
| M03: the crash of a player who put a rope up | `backend/g7/US-031-a-placer-s-crash-leaves-the-rope-for-another-player`, the crash by hand (DEF-05) | `dedicated-two-cba` |
| M04: the grapple gun's shot heard by a second player | `backend/g7/SIG-01-the-gun-s-shot-heard-by-a-second-player` | `dedicated-two-cba`; skipped by the user on 2026-12-26 (`human:casvanluijtelaar`), as Shakedown 0.2.1 starts every game client with `-noSound`, so nothing is heard; can be heard with `--sound p2` |
| M05: every rope state, the hip and the turn on the wall from a second seat | `backend/g7/PLAT-04-watch-every-rope-state-from-a-second-seat` | `dedicated-two-cba` |
| M06: a turned climber walking and turning, and the dip MP-06 leaves open | `backend/g7/CLB-03-watch-a-turned-climber-walk-and-turn` | `dedicated-two-cba` |
| M17: a hook flying with its rope, seen by a second player | `backend/g7/US-076-watch-hooks-fly-from-a-second-seat` | `dedicated-two-cba` |
| M17: a climber stepping off the rope onto a balcony | `backend/g7/CLB-15-watch-a-step-off-onto-a-balcony` | `dedicated-two-cba` |
| M17: a climb by motor | `backend/g7/GUN-07-watch-a-motor-climb` | `dedicated-two-cba` |
| M17: a late joiner who sees missed hooks with their ropes | `backend/g7/US-076-a-late-joiner-sees-missed-hooks-with-their-ropes` | `dedicated-late-cba` |

M02's look named letting go into a doorway: the stack of containers has none, so `MP-06-watch-a-swing-a-walk-and-a-push-off` lets go 1 m above the ground, and the user judges a let go into a doorway on the release's server by hand (DEF-16).

The user (`human:casvanluijtelaar`) did every look of the table but the two by ear on 2026-12-26, on the build of `b71fa87`, playing `p2` (`docs/milestones/m06.md`, "The user's looks with a second player", with each session id):

- `US-076-watch-hooks-fly-from-a-second-seat`: "looks great, as expected"; the flight with its rope, the catch, the miss and the steps in flight all fine.
- `US-076-a-late-joiner-sees-missed-hooks-with-their-ropes`, `PLAT-04-watch-every-rope-state-from-a-second-seat`, `CLB-15-watch-a-step-off-onto-a-balcony`, `US-057-watch-a-climber` and `US-057-watch-a-climber-after-joining-late`: "looks good".
- `GUN-07-watch-a-motor-climb`: "looks good", the motor's sound not judged, as the clients run with `-noSound`.
- `MP-06-watch-a-swing-a-walk-and-a-push-off`: everything looks good, the swing, the walk, the push off with its catch up at the wall, the let go and the rope at the hip.
- `CLB-03-watch-a-turned-climber-walk-and-turn`: "I do see the dip, i think it is acceptable for now"; the feet stay on the wall, fine near and far. The user accepts the turned climber's dip, up to about 0.1 m, for release 0.1.0, which settles what MP-06 left open (`spec/04-functional-requirements.md`, section 1, "A smooth climb as another machine draws it").
- `US-031-a-placer-s-crash-leaves-the-rope-for-another-player`: the user ended `p1`'s game process; the rope stayed up, and the user climbed it, climbed over and retrieved it: "everything works".
- `FB-02-hooks-heard-by-a-second-player` and `SIG-01-the-gun-s-shot-heard-by-a-second-player`: skipped by the user, as Shakedown 0.2.1 starts every game client with `-noSound` (Shakedown issue #6). Both can be heard with `--sound p2`, from Shakedown 0.2.6.

**Release 0.1.0 has a part of this.** A short list of these checks ran on the source of `28a7c76`, the published build, in `dedicated-two-cba`, `dedicated-two-cba-ace` and `dedicated-late-cba`; PERF-05 and `ROPE-11-another-player-draws-the-hook-at-its-rope-s-end` fail and the user accepts both (`docs/milestones/m06-multiplayer.md`). The rest has not run on it, and nothing ran in `dedicated-late-cba-ace`. The runs and looks above are of earlier builds. Since the looks, the drawing of a held rope, the loose rope's segments and the hook in flight have changed (`docs/milestones/m06.md`, "Left for the machine that runs two clients", items 3, 5 and 6). `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` does not pass on 0.1.0: it ended `invalid` three times on 2026-12-26 (the report, "The performance run"), and with the cause fixed it fails on 0.1.0, 0.77 to 0.79 of the frame rate without ropes against the 0.85 it wants.

The user's decision of 2026-12-28 (`human:casvanluijtelaar`) deleted a part of the checks and scenes this item names, since the suites were too large: of the runs above `PR-10-retrieve`, `US-031-placer-leaves`, `US-036-two-players-grab-at-once`, `PR-12-late-joiner`, `US-057-late-joiner-sees-a-smooth-climb` and `ROPE-11-another-player-draws-the-hook-at-its-rope-s-end`, and of the looks `US-057-watch-a-climber`, `US-057-watch-a-climber-after-joining-late`, `CLB-15-watch-a-step-off-onto-a-balcony` and `US-076-a-late-joiner-sees-missed-hooks-with-their-ropes`. They are in git at `26bfd9d`. The checks the test developer writes in M14's step 5, about 10 of them for what needs more than one machine, hold those promises from then on (`plan/milestones/m14.md`).

**M14's laid rope ran in two of the four setups**, on 2026-12-29 (`docs/milestones/m14.md`, "Step 7, the full pass"): every backend test that names `dedicated-two-cba` or `dedicated-late-cba` passes in it, and PERF-05 with them, the server at 0.985 of its frame rate without ropes and both clients at all of theirs. The acceptance checks that name these setups passed in step 5 (`tests/acceptance/coverage/`). `dedicated-two-cba-ace` and `dedicated-late-cba-ace` have not run on it, and the user has not looked at it from a second player's seat.

## The gap

**The promises only these setups show** (`spec/07-tech-stack.md`, section 6.7, "Three games at most"):

- `dedicated-two-*`, two players at once: one climbs while the other watches and draws the rope through the hip it sees (MP-01 and MP-06 between two players); one is refused a rope the other holds (AUTH-04, AUTH-09); one sends forged requests for the other's unit (AUTH-02 and AUTH-03 for another player's unit); one retrieves a rope the other placed, and a rope stays when its placer leaves (MP-03, PLAT-09).
- `dedicated-late-*`, a player who joins in progress (PLAT-08, C5).

`dedicated-hc-*` shows MP-01 for one client against the server, and AUTH-02 for the headless client; neither shows a second player.

These were held by the backend's passing checks (`docs/milestones/m06.md`), MP-06 between two players with the turned climber's dip the user took for release 0.1.0 (Current behaviour), and the user has done the looks with a second player. What is left is the last criterion below that is about a commit: the run of every backend and acceptance check that names these setups, in each of the four setups, at a release's commit, which G8 asks for, with PERF-05 and the looks at what has changed since. 0.1.0 was published without it, so this item stays open.

The plan's later work leans on the same setups: M02's watcher and late joiner who see the swing smoothly (MP-06) and SPK-08's watcher on `dedicated-two-*` and `dedicated-late-*`; M03's two players asking for one rope in the same frame and a third who joined late; M17's second player who watches a hook fly with its rope, a climber step off the rope onto a balcony, and a climb by motor, and its late joiner who sees missed hooks with their loose ropes (`plan/milestones/m17.md`, "What only more machines show"); M06's release with two players climbing (G8); and M14 and SPK-07's held rope over a lower lip seen alike by a watcher and a late client.

**What the machine reads.** The machine that holds the checkout has 4 cores and 8 threads and 16 GB of memory, about 10.4 GB free with no game running. Three games left its free memory at no less than 4.1 GB, in `dedicated-two-cba-ace`, and no check ended `invalid` on the health watch (`docs/milestones/m06.md`). Claude Code can still stop a round's shell that waits on a run when free memory falls low, so each setup is its own run.

## Options

1. **This machine runs them** at the commit a milestone closes on, one `shakedown run --setup` per setup, when the user asks for the dedicated setups and at a release, and its results go into the milestone's report and the coverage file.
2. **This machine runs them before a milestone closes only**, with every other program closed.
3. **Shakedown lowers the cost.** A key for a game's launch options, or health thresholds per project (Shakedown issue #2). Not needed on this machine.
4. **Split the promises into one client and the server.** Not possible for these promises: each is about a second player, by its own words, or about a join in progress.

## Recommendation

Option 1, the user's decision of 2026-12-22 (`human:casvanluijtelaar`). M06 ran it first, on builds before 0.1.0, and closed on 2026-12-28 with it open (`plan/milestones/m06.md`, "Close"). No milestone has it yet: the next release takes it, whose G8 runs the acceptance suite on the dedicated setups.

M00 to M05 closed on 2026-12-18 and M17 on 2026-12-21 with these carried here, by the user's decision of 2026-12-16 that every test and check runs once and in singleplayer (`plan/milestones/m00.md` to `m05.md`, `m17.md`):

- **Runs.** Every backend and acceptance check of M00 to M05 and M17 that names `dedicated-two-*` or `dedicated-late-*`, those listed under "Current behaviour" and in each milestone's report among them.
- **M01's look:** the catch and miss sounds heard from a second client about 50 m away (FB-02, `plan/milestones/m01.md`, "G7 results").
- **M02's look:** the swing, walking the wall, pushing off, swinging to a balcony, letting go into a doorway and jumping off the wall from a watcher's seat (MP-06, `plan/milestones/m02.md`, "G7 results").
- **M03's looks:** a climber watched by a second player and by one who joined late (US-057, MP-06), done on 2026-12-26, and the crash of a player who put a rope up, which stays for another player (US-031 criterion 1, DEF-05).
- **M04's look:** the grapple gun's shot heard by a second player (SIG-01, US-013).
- **M17's runs and looks:** those its plan names under "What only more machines show", a second player who watches a hook fly with its rope, a climber step off the rope onto a balcony, and a climb by motor, and a late joiner who sees missed hooks with their ropes (`plan/milestones/m17.md`); the loose rope, the game's own rope that the thrower's machine makes and the engine puts on every machine (C18): that each machine has it once, with no copy, tied to the missed hook the server made, that a late joiner gets it lying with its hook, and what the server's and each client's frame pays for it, as the engine simulates every rope on every machine, and that no machine draws its free end shot off from the map origin, as the research saw a client do with a rope another machine made (`research/04-engine-ropes.md`, section 5).
- **M05's look:** every rope state, the hip and the turn on the wall seen from a second player's seat, which other machines draw from the states the server relays (PLAT-04, CLB-03, `docs/animations.md`, "Every machine shows the climber's state").

## Acceptance criteria

- On the machine that holds the checkout, at the commit a milestone closes on, every backend and acceptance check that names `dedicated-two-cba`, `dedicated-two-cba-ace`, `dedicated-late-cba` or `dedicated-late-cba-ace` runs in each setup it names, one `shakedown run --setup` per setup, and passes; a check `invalid` on the health watch is run again with `--repeat 3` and passes at least once with no `fail`.
- `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` passes in `dedicated-two-cba` and `dedicated-two-cba-ace`, two climbers among 20 ropes within 15% of the frame rate without them, and the user has confirmed PERF-05's targets on it.
- The user has looked again, from the second player's seat, at `backend/g7/PLAT-04-watch-every-rope-state-from-a-second-seat`, `backend/g7/MP-06-watch-a-swing-a-walk-and-a-push-off` and `backend/g7/US-076-watch-hooks-fly-from-a-second-seat`.
- The run records the machine's cores and memory, the lowest free memory in each setup, the run ids and the summary lines in the milestone's report or coverage file.
- MP-01 and MP-06 between two players, AUTH-04, AUTH-09, AUTH-02 and AUTH-03 for another player's unit, MP-03, PLAT-09, PLAT-08 and C5 are each held by a check that passed in those runs.
- `spec/07-tech-stack.md`, section 5's rows of G4 and G6 and section 6.7, `docs/testing.md` and ORD-09 name the machine that runs these setups and how its runs reach a milestone.
- The user has done the looks of M01 to M05 and M17 carried here (Recommendation) with a second player, on this machine or by hand on a dedicated server with two game clients, and each milestone's "G7 results" records them; a look the user skips is recorded as skipped with the user's reason, as FB-02's and SIG-01's by ear were on 2026-12-26.
