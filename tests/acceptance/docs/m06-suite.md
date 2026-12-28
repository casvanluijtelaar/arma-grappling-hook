---
type: Documentation
title: The acceptance suite of M06
description: "How the test developer's checks of M06 time a frame and a look, stall a server and a game, block one of the mod's calls to the server, lose a climber's leave, put a climber elsewhere, read what a machine runs, which texts the tester reads, which setups they run in, what goes to G7 and what building them learned."
---

# The acceptance suite of M06

The checks in `tests/acceptance/m06/` hold, of step 2 of M06, "The release's own work" (`plan/milestones/m06.md`), US-048 criteria 2 to 4, US-054 and US-065 criteria 1 and 4, with the requirements AUTH-07, CLB-10, DOC-01, MP-02, MP-05, PERF-02 and PERF-05 for a climb and its watcher, and PLAT-05. US-063, US-081 and US-082, GEN-04, ROPE-08, PERF-01, PERF-04, PERF-06 and CLB-15 at a low edge drop have no check until M14's test round (`tests/acceptance/coverage/index.md`). They are written from the stories, `spec/04-functional-requirements.md`, `spec/06-non-functional-requirements.md`, `spec/07-tech-stack.md`, section 6, `README.md`, `docs/multiplayer.md` and `docs/climbing.md`. The helpers are `tests/_lib/acceptance_m06.sqf`, `call skd_lib_acceptance_m06`; the checks also call those of M00 to M03 and M17 (the scenes, the throw, the climber's frame log, the second soldier). Every check is tagged `acceptance`, `acceptance-m06` and the IDs it holds.

## The cost of a frame

The display caps the game at 60 frames a second, so a cost under the cap does not show. `meter` holds each frame 18 ms and logs its length, so what the mod adds lengthens the frame. A cost is a difference between two spans on the same machine in the same scene. What runs every frame is read from the mean of the middle three quarters of the frames (`spread`), which leaves out the frames of what runs twice a second, and that is timed by itself.

The game's clock moves in steps of about 1 ms once a session has run a while, so no single reading is held, and no median either, only means. A median of frames is a whole step: the difference of four of them read a cost of 0.4 ms as 0, 1 or 2 ms, and failed a bar of 1.30 ms once in 12 runs. Over 20 runs of 8 s the mean of the middle frames puts the same cost at 0.44 ms, between -0.12 and 0.80 ms.

## The cost of one function

`time` puts a timer round a function the documents name and `giveBack` puts the function back. A function that runs in every frame needs no more: over some 660 frames the mean of readings of 0 and 1 ms lies within about 0.03 ms. With a second argument it runs the function that many times in each call and takes the mean. That is only right for a function that answers and changes nothing: `agh_fnc_landingDecide` puts up the rope or the missed hook itself, so 20 runs of it left 20 of them and their cost was read as the decision's. A landing's cost is therefore read from the edge check, `agh_fnc_findEdge`.

The server drops a landing report with no throw behind it (AUTH-03) and decides nothing, so a forged report times nothing: a decision is timed on real throws.

## A server and a game that stall

`stall` holds a frame 0.3 s about once a second on the machine it runs on, with nested `for` loops: the game ends an unscheduled `while` after 10,000 rounds, so a `while` stalls nothing. US-048-2 counts the long frames in p1's own log, so it fails when nothing stalled. A connection that loses or delays packets cannot be made on Shakedown.

## A blocked call

A whitelist or BattlEye stops a call before the server runs it. `block` has the server's function do nothing but count, which a climber's machine cannot tell from that. A call that was never made counts as none, and US-048-4 fails on it.

## Every way off a rope frees it

A leave the server never hears is a let go with `agh_fnc_srvLeave` blocked and given back 2 s later. `MP-02` then has p1 ask for the same rope, another, one out of reach and one another player holds, and reads both ropes' holders on the server. `MP-02-DOC-01` has p1 fall unconscious or get into a vehicle instead, and gives the rope 2 s to be free. The way off by a mission's hand, `CLB-10-MP-02`, puts p1 into a vehicle parked nearer than 5 m to it, so that the vehicle alone takes it off, and moves it 15 m and onto the top in one frame. For 3 s after it reads in every frame that p1 is off the rope and where it was put. A code passed to a machine as an argument arrives as no code, so that check passes its text.

A machine holds one climber, its player. A second soldier local to p1's machine who gets on a rope before p1 takes that place, and p1's own hold then never starts, though the server has p1 as the holder. So p1 gets on first, and the soldier's hold is the server's alone (as in US-048-3).

The other ways off with a check: let go is M00's, unconsciousness M02's (`CLB-05`), a respawn and leaving the game M03's (`US-053`, `PLAT-09`). Climb over, step off and solid ground have none until M14's test round.

## What a machine runs

`running` counts CBA's per-frame handlers, the mission's `EachFrame`, `Draw3D` and `Draw2D` handlers and the mod's scheduled scripts. No command reads the network traffic or the join queue.

## A second player in singleplayer

US-048-3 in `sp-cba` has a second soldier ask the server's functions itself. A machine moves only its own player's climb, so that soldier is the server's holder of its rope and has no climb state. `dedicated-two-cba` has a player there.

## The Workshop page, the change note and the README

No check reads a document. The tester reads the description, the change note and the list of pictures as `hemtt publish --dry-run` prints them, the pictures, `README.md` and `docs/releasing.md` against the stories and raises a finding for each defect. What the page and the note say the mod does has no check of its own until M14's test round (US-081, US-082).

`DOC-01` holds the README's table of settings: it reads each setting's title, category, default, range and that the server decides it from CBA's own store of defaults, `CBA_settings_default` (CBA_A3 3.20.0), and the names of all settings of the mod, so a setting the table leaves out fails it.

## Setups

- `sp-cba` for what the climber's machine or the server's code alone decides.
- `dedicated-hc-cba` for the blocked and the stalled server and the headless client.
- `dedicated-two-cba` for US-065-1, the watcher's drawing and AUTH-07 between players; US-065-1 also with ACE.

## What no check drives

- A mission that whitelists remote execution, and BattlEye: Shakedown plays a mission of its own, whose `CfgRemoteExec` a check cannot set, and starts every server with BattlEye off. The user does both by hand in G7 (`plan/milestones/m06.md`, "Exit criteria"). AUTH-07's checks hold the mod's own whitelist.
- GEN-03, DOC-01, DOC-02 and US-063's documents: what a document says has no check but where it states what the mod does (`DOC-01`, `MP-02-DOC-01`). The tester reads them against the requirements, and a gap is a finding. The release's files are held by `hemtt release` and `hemtt script check_release`, by hand in G6 and again in G8.
- That release name, logo and pictures do not read as another's product: the user's look in G7.
- What the player's own inventory key and scroll menu offer beside a missed hook, whose loose rope's end has no inventory (US-055 criterion 3, M06-005): a check cannot press the game's key. By hand, with a missed hook on the ground, the scroll menu and the key open that hook's holder and nothing else of the mod's.
- US-081 criteria 1 and 3, the pictures and the video: the tester looks at every picture, and at the video in a frame for each second, for the HUD, debug text, a body in a wall and a logo; that they show the release well, and that no asset is another's, is the user's look in G7.
- US-082 criteria 1 and 3, the update's note and its `.bikey`: the Workshop shows the note only once the user publishes. `hemtt publish` publishes without asking in a shell that is not interactive, so no check runs it, and a tester only with `--dry-run`, which connects to no Steam. That the build published is the one the gates passed is held by hand: `hemtt release`, `gated.py keep`, the dry run and `gated.py compare` in a clean checkout, then `compare` again with a file of the build altered, which it must refuse (`docs/releasing.md`). The release's `.bikey` is G8's.
