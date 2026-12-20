---
type: Deferred
title: The setups with two players, on another machine
description: "Running the setups with two players, dedicated-two-* and dedicated-late-*, in G4 and G6 on a machine that can carry them, so the promises only they show are checked; this machine runs sp-* and dedicated-hc-* only."
id: DEF-07
state: open
milestone: M06
generated: { by: "claude-code/writer", at: 2026-12-10T07:45:38+01:00 }
---

# The setups with two players, on another machine

## Summary

The user decided on 2026-12-10 (`human:casvanluijtelaar`) that the setups with more than one player, `dedicated-two-cba`, `dedicated-two-cba-ace`, `dedicated-late-cba` and `dedicated-late-cba-ace`, are too expensive for the project's machine, and are to be run on another machine. On this machine G4 and G6 run the singleplayer setups and `dedicated-hc-*` only (`spec/07-tech-stack.md`, section 5, and section 6.7, "Two players wait on another machine"). The setups stay in `shakedown.toml` and in section 6.7's table, and the checks that name them keep naming them.

## Current behaviour

G3 and G6 run each check once, in `sp-cba`, and in `sp-cba-ace` where it needs ACE; G4, G5 and G6's runs in `dedicated-hc-cba` and `dedicated-hc-cba-ace` run when the user asks for them (`spec/07-tech-stack.md`, section 5, "Once, in singleplayer"; `docs/testing.md`, "The gates"). A check that names none of a run's setup ends `not run`. No round starts `dedicated-two-*` or `dedicated-late-*` on this machine, so a check that names only those setups does not run at all, and a check that names them beside others runs only in the others. Among them:

- the backend's `backend/rope/AUTH-03-forged-requests` and `backend/rope/US-031-placer-leaves` (`dedicated-two-*` only) and `backend/rope/PR-12-late-joiner` (`dedicated-late-*` only); `backend/rope/PR-10-retrieve` and `backend/climb/PR-07-get-on-climb-let-go` run in singleplayer alone, where no second player retrieves the rope or is refused it (`docs/testing.md`, "The backend's checks");
- M03's backend checks `backend/rope/US-036-two-players-grab-at-once` (`dedicated-two-*`), two players' machines asking for one rope at the same server time, the other refused get on and retrieve, and `backend/climb/US-057-late-joiner-sees-a-smooth-climb` (`dedicated-late-*`), a player who joins late watching a climb and using the rope from the scroll menu; and M03's G7 hand overs `backend/g7/US-057-watch-a-climber` (`dedicated-two-cba`) and `backend/g7/US-057-watch-a-climber-after-joining-late` (`dedicated-late-cba`) (`docs/milestones/m03.md`);
- M04's backend check `backend/gun/US-030-late-joiner-sees-the-line` (`dedicated-late-*`), a player who joins while a player rides a grapple gun line drawing it with its rider, as the server has it, and nothing once it reels in (PLAT-08) (`docs/milestones/m04.md`), which M17's check of a holder on foot (US-030 2), a climber standing tied, replaces;
- the acceptance suite's checks of what every player sees with `p2` watching, which run in `sp-*` alone, and of a player who joins later, which do not run (`tests/acceptance/docs/m01-suite.md`, "Setups").

The setups with two players last ran whole in M00's G4 and G6 and in M01's first G6 pass, on 2026-12-08 and 2026-12-09 (`docs/milestones/m00.md`, "G3, G4 and G5 in three games at most"; `tests/acceptance/coverage/m00.md`; `tests/acceptance/coverage/m01.md`).

## The gap

**The promises only these setups show** (`spec/07-tech-stack.md`, section 6.7, "Three games at most"):

- `dedicated-two-*`, two players at once: one climbs while the other watches and draws the rope through the hip it sees (MP-01 and MP-06 between two players); one is refused a rope the other holds (AUTH-04, AUTH-09); one sends forged requests for the other's unit (AUTH-02 and AUTH-03 for another player's unit); one retrieves a rope the other placed, and a rope stays when its placer leaves (MP-03, PLAT-09).
- `dedicated-late-*`, a player who joins in progress (PLAT-08, C5).

`dedicated-hc-*` shows MP-01 for one client against the server, and AUTH-02 for the headless client; neither shows a second player. So on this machine no gate checks these promises, and a defect in them is not seen until another machine runs them.

The plan's later work leans on the same setups: M02's watcher and late joiner who see the swing smoothly (MP-06) and SPK-08's watcher on `dedicated-two-*` and `dedicated-late-*`; M03's two players asking for one rope in the same frame and a third who joined late; M17's second player who watches a hook fly with its rope, a climber standing tied on a balcony walk and be caught by the rope, and a climb by motor, and its late joiner who sees missed hooks with their loose ropes and a holder on foot (`plan/milestones/m17.md`, "What only more machines show"); M06's release with two players climbing (G8); and M14 and SPK-07's held rope over a lower lip seen alike by a watcher and a late client. Each of these waits on this deferral for its run in those setups.

**What the machine reads, as the spec and the reports hold them.** The machine has 4 cores and 15.8 GB of memory, about 11 GB free with no game running. A dedicated server and a headless client take about 2.5 GB each, a game client 3.0 to 3.4 GB, and a singleplayer setup about 3.2 GB; four games took 10.5 to 11.3 GB, left 0.2 to 0.6 GB free within a minute, paged, and ended checks `invalid` at 0.9 to 9.4 frames a second, so no setup runs more than three games (`spec/07-tech-stack.md`, section 6.7, "Three games at most"). In three games the lowest free memory was 3.2 to 3.5 GB in `dedicated-two-cba`, 1.5 to 2.1 GB in `dedicated-two-cba-ace`, 3.3 to 3.4 GB in `dedicated-late-cba` and 2.8 to 2.9 GB in `dedicated-late-cba-ace`, against 2.4 to 3.4 GB in `dedicated-hc-*` (`docs/milestones/m00.md`, "G3, G4 and G5 in three games at most"). The machine did not page, but its four cores are the limit: a client that loads, joins or comes back takes the other client under the health watch's floor of 10 frames a second, so about half the repeats of `US-031-placer-leaves` and `PR-12-late-joiner` ended `invalid` (the same section), and `PR-12-late-joiner` in `dedicated-late-cba-ace` passed 1 of 3 on its rerun in M01's G4 (`docs/milestones/m01.md`). Claude Code stops a round's shell that waits on a Shakedown run when free memory falls low, as it did to M01's G6 pass in `dedicated-hc-cba-ace` (`tests/acceptance/coverage/m01.md`).

## Options

1. **Another machine runs them.** A machine with more cores and memory than this one holds a checkout, Steam, the game and Shakedown at the version of `spec/07-tech-stack.md`, section 2, and runs G4 and G6 in `dedicated-two-*` and `dedicated-late-*`, one `shakedown run --setup` per setup, at the commit a milestone closes on. Its results go into the milestone's report and the coverage file like this machine's. It needs the machine and someone to start its runs.
2. **This machine runs them before a milestone closes only.** The setups stay off every fix and verify round, and one unattended pass of each runs at a milestone's close, with every other program closed. The readings above say it still ends a join or a leave `invalid` about half the time, and Claude Code may stop the shell that waits on it, so the pass is slow and its `invalid` results need reruns; it is what the user judged too expensive.
3. **Shakedown lowers the cost.** A key for a game's launch options would let a round cap each game's memory or lower its view distance (section 6.7 notes that Shakedown 0.2.1 has none), and health thresholds per project would let a client run below 10 frames a second while another loads (Shakedown issue #2). It does not add cores, and it changes what the health watch guards against, so it is a question for the user and Shakedown's project.
4. **Split the promises into one client and the server.** Not possible for these promises: each is about a second player, by its own words, or about a join in progress, so no `dedicated-hc-*` check shows it.

## Recommendation

Option 1, at the latest before G8 cuts release 0.1.0 at M06, since M06's demo promises two players climbing on one server and its G8 runs the acceptance suite of M00 to M06 on the dedicated setups. M06 owns this item (`milestone: M06`).

A milestone before M06 does not wait on it. Its gates run on the setups ORD-09 names, which leave out `dedicated-two-*` and `dedicated-late-*`, the stand-in of `plan/implementation-plan.md`, section 5 (ORD-03), and its runs and looks in those setups are carried here, by the user's decision of 2026-12-16 that every test and check runs once and in singleplayer. So M00 to M05 closed on 2026-12-18 with these carried here (`plan/milestones/m00.md` to `m05.md`), and M17, which comes before M06, closes the same way:

- **Runs.** Every backend and acceptance check of M00 to M05 that names `dedicated-two-*` or `dedicated-late-*`, those listed under "Current behaviour" and in each milestone's report under "What waits on another machine" among them.
- **M01's look:** the catch and miss sounds heard from a second client about 50 m away (FB-02, `plan/milestones/m01.md`, "G7 results").
- **M02's look:** the swing, walking the wall, pushing off, swinging to a balcony, letting go into a doorway and jumping off the wall from a watcher's seat (MP-06, `plan/milestones/m02.md`, "G7 results").
- **M03's looks:** `backend/g7/US-057-watch-a-climber` and `backend/g7/US-057-watch-a-climber-after-joining-late` (US-057, MP-06), and the crash of a player who put a rope up, which stays for another player (US-031 criterion 1, DEF-05).
- **M04's look:** the grapple gun's shot heard by a second player (SIG-01, US-013).
- **M17's runs and looks**, when it closes: those its plan names under "What only more machines show", a second player who watches a hook fly with its rope, a climber stand up tied on a balcony, walk and be caught, and a climb by motor, and a late joiner who sees missed hooks with their ropes and a holder on foot (`plan/milestones/m17.md`); the loose rope, the game's own rope that the thrower's machine makes and the engine puts on every machine (C18): that each machine has it once, with no copy, tied to the missed hook the server made, that a late joiner gets it lying with its hook, and what the server's and each client's frame pays for it, as the engine simulates every rope on every machine, and that no machine draws its free end shot off from the map origin, as the research saw a client do with a rope another machine made (`research/04-engine-ropes.md`, section 5); and a holder on foot whose player really leaves the game, the unit deleted or left to the server as an AI, which needs a dedicated session: no backend test holds it yet, `backend/rope/US-029-holder-leaves` holding it in `dedicated-hc-*` for a holder on the rope, and `backend/climb/CLB-16-a-holder-on-foot-down-or-gone` holding in singleplayer the server's part, `agh_fnc_onDisconnect`, which is the same for a holder on foot.
- **M05's look:** every rope state, the hip and the turn on the wall seen from a second player's seat, which other machines draw from the states the server relays (PLAT-04, CLB-03, `docs/animations.md`, "Every machine shows the climber's state"); the placeholder states of M00 to M04 were never seen from a second player's seat on a dedicated server after the relay was built.

## Acceptance criteria

- On another machine, at the commit a milestone closes on, every backend and acceptance check that names `dedicated-two-cba`, `dedicated-two-cba-ace`, `dedicated-late-cba` or `dedicated-late-cba-ace` runs in each setup it names, one `shakedown run --setup` per setup, and passes; a check `invalid` on the health watch is run again with `--repeat 3` and passes at least once with no `fail`.
- The run records the machine's cores and memory, the lowest free memory in each setup, the run ids and the summary lines in the milestone's report or coverage file.
- MP-01 and MP-06 between two players, AUTH-04, AUTH-09, AUTH-02 and AUTH-03 for another player's unit, MP-03, PLAT-09, PLAT-08 and C5 are each held by a check that passed in those runs.
- `spec/07-tech-stack.md`, section 5's rows of G4 and G6 and section 6.7, `docs/testing.md` and ORD-09 name the other machine and how its runs reach a milestone.
- The user has done the looks of M01 to M05 and M17 carried here (Recommendation) with a second player, on that machine or by hand on a dedicated server with two game clients, and each milestone's "G7 results" records them.
