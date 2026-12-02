---
type: Plan
title: Implementation plan
description: "The phases and releases of arma-grappling-hook, the order of its milestones, the rules behind that order, the spikes that come before unproven work, and what is stubbed until when."
status: stable
generated: { by: "claude-code/backend", at: 2026-11-01T23:30:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T22:19:10+01:00 }]
---

# Implementation plan

The plan is built from `spec/` and the user stories in `spec/stories/`. Each milestone is one `Milestone` concept in `milestones/`, with its goal, its demo, its stories, the requirements those stories name and its exit criteria. Its `requirements` key is exactly the union of its stories' `requirements`, so every requirement of the spec but CMP-03 (DEF-01) is covered by some milestone. M15, which changes how the mod is tested and builds no story, has no stories; its `requirements` are those whose text states how the checks run, edited in place by it. A milestone's detailed body is written when it starts. Deferred work is in `deferred/`; DEF-01 and DEF-02 stay deferred and no milestone takes them, and DEF-03 is M14.

## 1. Phases and releases

Each phase ends in a release, made by `hemtt release` once gate G8 passes in the phase's last milestone. Publishing a release is the user's call.

| Phase | Name | Milestones | Release | What a player gets |
|---|---|---|---|---|
| 1 | Up the wall | M00, M01, M15, M02–M06 | 0.1.0 | The thrown hook, the placed hook and the grapple gun; climbing with the mod's own animations; ropes shared by a squad on a Windows or Linux dedicated server, with CBA alone. |
| 2 | Every item, every mission | M07–M09 | 0.2.0 | The 40mm grapple round and every item as ordinary equipment; the server admin's settings, switches and rope limit; ropes placed in the editor. |
| 3 | The full first version | M10–M13 | 1.0.0 | ACE3, Animated Grenade Throwing, Zeus and Enhanced Movement Rework; every story of the spec but those of M14. |
| 4 | A rope that swings | M14 | 1.1.0 | A rope that swings below the climber's hands, settles, and lies over every lip that sticks out below its anchor, climbed past them. |

## 2. The order of the milestones

| Order | Milestone | Phase | Spike before it | Demo |
|---|---|---|---|---|
| 0 | [M00 Walking skeleton](milestones/m00.md) | 1 | SPK-01, SPK-02 | A player places a hook, a second player gets on, climbs and lets go, and the first retrieves the rope, while both clients and a late joiner see the same rope. |
| 1 | [M01 Throw a hook onto an edge](milestones/m01.md) | 1 | SPK-03 | A thrown hook catches on a roof edge and leaves a rope, and thrown at a wall face it falls as a missed hook. |
| 2 | [M15 Shakedown runs every check](milestones/m15.md) | 1 | SPK-09 | A change made in a round's worktree passes G1, G2 and `shakedown list` there, and one kept Shakedown session in the same worktree reloads it and reruns the checks a finding names, while `shakedown run --each-setup` runs every backend and acceptance check of M00 and M01 with no harness left in the repository. |
| 3 | [M02 Climb a rope](milestones/m02.md) | 1 | SPK-08 | A player places a hook, bounds down the wall with push offs, swings to a balcony to the side and steps onto it, slides down, climbs back up, hangs at the top and climbs over into a crouch. |
| 4 | [M03 Share a rope](milestones/m03.md) | 1 | SPK-04 | Two players race for one rope on a player-hosted server and on a dedicated server, and exactly one gets on while the other is told why. |
| 5 | [M04 Ride the grapple gun](milestones/m04.md) | 1 | — | A player fires the grapple gun at a roof, rides the line up, climbs over, and the line reels in. |
| 6 | [M05 The mod's own animations and models](milestones/m05.md) | 1 | SPK-05 | A player climbs, hangs, turns and fires a pistol on the rope, and climbs over, in the mod's own animation states. |
| 7 | [M06 First release on a real server](milestones/m06.md) | 1 | SPK-06 | Release 0.1.0 runs on a Linux dedicated server with 20 ropes up and two players climbing, at the frame rate of the same mission without ropes. |
| 8 | [M07 Fire a grapple round](milestones/m07.md) | 2 | — | A grapple round fired from an MX 3GL puts a rope on an edge beyond throwing reach. |
| 9 | [M08 Server admin controls](milestones/m08.md) | 2 | — | An admin switches the thrown hook off and sets the rope limit to 2, and players see both rules hold. |
| 10 | [M09 Ropes placed in the editor](milestones/m09.md) | 2 | — | A mission maker places ropes in the editor, is warned about one with no edge, and the mission starts with exactly one rope at each good one. |
| 11 | [M10 ACE3](milestones/m10.md) | 3 | — | With ACE loaded, a player throws a hook with ACE's advanced throw, gets on through ACE interaction, and falls off when ACE knocks them out. |
| 12 | [M11 Animated Grenade Throwing](milestones/m11.md) | 3 | — | With Animated Grenade Throwing loaded, a hook thrown with its animation catches, with and without the admin's entry. |
| 13 | [M12 Zeus places and removes ropes](milestones/m12.md) | 3 | — | Zeus puts a rope on a cliff mid-mission and takes another down with a player on it. |
| 14 | [M13 Enhanced Movement Rework](milestones/m13.md) | 3 | — | With Enhanced Movement Rework loaded, a player climbs a rope and cannot vault onto it, and release 1.0.0 is cut. |
| 15 | [M14 A rope that swings](milestones/m14.md) | 4 | SPK-07 | A rope thrown onto a roof with a lower roof below it lies over both edges, swings below a climber who pushes off and walks the wall, and settles, the same on two clients and a late joiner. |

## 3. Rules behind the order

- **ORD-01 Seen in game first.** Milestones are ordered by when the user can see and use the result in game. Throwing, climbing and the grapple gun come first, because they are the mod.
- **ORD-02 CBA alone until a later mod is needed.** ACE3, Animated Grenade Throwing, Enhanced Movement Rework, the Linux dedicated server and Zeus each come in the first milestone that needs them. Every milestone before that milestone can be demoed with CBA alone, in singleplayer and on a dedicated server. ACE3 is loaded in gates G3 to G5 from M00 on, so nothing built before M10 breaks with ACE present.
- **ORD-03 Stub, do not wait.** The order is not set by dependency depth. Where a feature looks like a dependency of another, it is stubbed (section 5) and the milestone that needs it goes ahead.
- **ORD-04 A spike before the unproven.** Each milestone that depends on something no test has proven starts with a spike (section 4). The milestone's build starts once the spike passes, or once its fallback is in place and, where the fallback changes what the spec promises, the user has agreed the change.
- **ORD-05 Infrastructure when first needed.** Folders, addons, settings, test setups, hints and docs pages are built in the first milestone that needs them (section 6), never ahead. M15 moves every check onto Shakedown and builds no setup Shakedown lacks: the player-hosted setup comes with SPK-04 before M03, the Linux dedicated setup with SPK-06 before M06, and no test or check uses either before then.
- **ORD-06 A story lands where all of it passes.** A story lands in the one milestone in which every one of its acceptance criteria passes. An earlier milestone that builds part of a story names the criteria it makes pass in its exit criteria, and those criteria are checked from then on.
- **ORD-07 Linux is first needed at the first release.** Gate G8 runs the acceptance suite on a Linux dedicated server. The first milestone that needs Linux is therefore the last milestone of phase 1, M06.
- **ORD-08 Own animations in the first release.** Placeholder vanilla states carry every milestone up to M05, which replaces them. Release 0.1.0 ships the mod's own animation states and models.
- **ORD-09 Gate scope grows with the setups.** Gate G4 runs the dedicated setups from M00, on Shakedown from M15, and adds the player-hosted setups from M03, on whatever setup SPK-04 settles, rerunning every earlier backend check that names a dedicated setup on it. G8 runs at M06, M09, M13 and M14, its Linux part on whatever setup SPK-06 settles.
- **ORD-10 The rope that swings comes last.** The user's decision of 2026-11-04 (`human:casvanluijtelaar`) puts the rope that swings in a milestone of its own after the last of the first version. The posed rope carries every milestone before it: the climber who hangs and swings on the rope as a weight, walks the wall, pushes off and steps off beside it (CLB-11, CLB-12, CLB-14, CLB-15) needs only a rope taut from the lip to their hands, which the posed rope draws through the hands every machine sees, so it lands in M02 after SPK-08; what needs the rope to swing or to lie over the lips below its anchor (ROPE-09, ROPE-10, CLB-13) waits for M14 and its spike.
- **ORD-11 One way to test before the next feature.** M15 makes Shakedown the only way the checks, the gates and the in-game checks run, after M01 closes and before M02 starts, the user's decision of 2026-11-26 (`human:casvanluijtelaar`). M02's swing and every later milestone are then tested on it from their first check, and no check is written twice, once for the harness and once for Shakedown.

## 4. Spikes

A spike is a set of Shakedown checks in `tests/spk/` of the backend's project, named and tagged by the spike's ID, and a result in the report of the milestone it comes before, `docs/milestones/mNN.md`; SPK-09 also proves steps outside the game: the build, the name check, the listing and the turns rounds take. Each polls for its outcome with a ceiling and stops every process it started. SPK-01 to SPK-03 ran as test missions on the runners of their time, the research runner `research/tests/run-test.ps1` and the PowerShell harness M15 retires; their results are in `docs/milestones/m00.md` and `m01.md`, and of their missions SPK-03's edge finder run lives on as Shakedown checks (M15).

### SPK-01 A rope held at both ends is drawn alike on every machine

- **Before:** M00. **Serves:** ROPE-01, MP-01, choice C4 of `spec/07-tech-stack.md`.
- **Unproven:** test `rope-mp-sync` showed a free rope end lying up to 26 m apart between machines. A rope from a simulated, invisible anchor on the lip to an invisible foot on the ground is untested.
- **Run:** a dedicated server, two clients, and a client that joins after the rope is up. The server hangs a 15 m and a 30 m rope from an anchor on a roof lip to a foot on the ground toward a thrower's position, with spare length to lie. A second run moves the rope's drawn point as the server does through a climber's hands (C4).
- **Pass:** once the rope settles, every segment end on each client and on the late joiner is within 0.5 m of the server's, the spare length lies within 0.5 m of the same place, and both still hold five minutes later and while the drawn point moves. No machine draws a segment at the map origin. The user sees the same rope from two clients in manual mode.
- **Fallback:** a static rope model posed from the anchor to the ground, with no sway and its spare length as a fixed coil (`spec/07-tech-stack.md`, section 8). It gives up what ROPE-01 says about a rope hanging as gravity pulls it, so it goes to the user as a spec change before M00 builds the rope.
- **Result:** failed; the follow-up of 2026-11-03 measured three ways of drawing against the user's bar of 1 m (MP-01), and the fallback, posed on every machine from the server's state and through the climber's hands, is the rope (C4; `docs/milestones/m00.md`). A rope that swings is M14, after SPK-07 (`deferred/03-dynamic-ropes.md`).

### SPK-02 Holding the climber with setVelocityTransformation

- **Before:** M00. **Serves:** CLB-01, CLB-02, CLB-05, CLB-10, MP-06, choice C3.
- **Unproven:** test `player-hold-methods` held and climbed with it, but only `attachTo` was shot at, and a fall unconscious, feet touching a ledge and a watcher who joined late were not tried with it.
- **Run:** singleplayer, and a dedicated server with two clients and a late joiner. The climber's own machine moves the player every frame along a rope's line toward a target point.
- **Pass:** held at 10 m for 60 s, the height stays within 0.05 m; climbing at 0.3 m/s and sliding at 3 m/s reach their targets; the player stays held when their feet touch a ledge on the way and when hit without falling unconscious; released while unconscious, the body falls whole on every machine; let go at 8 m, leg damage is within 0.05 of the 0.63 the research measured; a watcher's and a late joiner's sampled position of the climber never steps back by more than 0.1 m during a climb up. The user sees the climb as smooth from a second client in manual mode. Whether the held player can turn and keeps the scroll menu is recorded for M05.
- **Fallback:** `attachTo` a helper the climber's machine moves, with a detach before any unconscious or dead state takes effect (`spec/07-tech-stack.md`, section 8). C3 is rewritten to name it, which needs no change to a requirement.

### SPK-03 The reworked edge finder meets the bar of ROPE-03

- **Before:** M01. **Serves:** ROPE-03, PLC-01, CLB-08, PERF-06.
- **Unproven:** the finder proposed in research found 4 of 13 vanilla edges in test `edge-probe`.
- **Run:** the reworked finder on the vanilla objects of `research/tests/edge-probe/`: the catch targets of ROPE-03 (flat roof, balcony, window sill, wall top, container, tower platform, terrain or rock cliff) and the miss targets (flat wall face, open ground, slope, vehicle, person, tree, bush, wire fence), with landings spread along each edge and arriving from every side a hook can arrive, on every LOD the game offers, in singleplayer and on a dedicated server. The placement scan runs on the same targets from the top.
- **Pass:** every catch target catches and every miss target misses, with no exception; each landing decision costs under 1 ms and each placement scan under 5 ms on the machine the checks run on (PERF-06). The run names the class of each target, and confirms or replaces each value of `spec/04-functional-requirements.md` marked "finder rework", which is written into the spec with the run as its basis.
- **Fallback:** first, the server runs the placement scan at a landing where the short probe fails, if that keeps the decision under 1 ms. If a target still fails, the spec is not changed: the targets, the readings and the options go to the user, and M01 waits on the answer.
- **Result:** missed in part, 2026-11-04. Every miss target missed, and the balcony, the window sill, the wall top and the container caught every time, with the same decisions in singleplayer and on a dedicated server. The flat roof, the tower platform and the rock cliff caught 56 to 99 % of the landings on each of their objects. Behind a railing higher than the placing reach, the placement scan found about half the lips. A landing cost at most 0.90 ms in singleplayer, and at most 1.15 ms on the dedicated server, where the mean was 0.20 ms. The fallback's first step was not run on its own, because the reworked landing decision already walks the top the way the placement scan does. The failing targets, their readings and the options wait for the user (`docs/milestones/m01.md`). By the user's word of 2026-11-03 (`coordinator.md`), M01 is built on the targets that pass.

### SPK-04 A player-hosted session with no person, under Shakedown

- **Before:** M03. **Serves:** GEN-01, PLAT-01, gate G4.
- **Unproven:** research could not start a hosted server and its mission without a person in the lobby (`research/14-test-automation.md`), and Shakedown 0.2.0 has no player-hosted session: it is out of its scope until a spike shows an unattended way to start one (Shakedown 0.2.0, `spec/00-overview.md`, "Scope").
- **Run:** first, the setup is added to Shakedown: the spike gives Shakedown's project the way to start a game client with `-host` that loads and starts the session mission with no input, a server config that names the mission with `persistent` and `-autoInit` tried first, then the mission's `skipLobby` with a scripted host start, and a second client that joins it, and takes the Shakedown release that has it into section 2 of `spec/07-tech-stack.md`. The backend's project declares the setups `hosted-cba` and `hosted-cba-ace`, the host `p1` and one more client.
- **Pass:** every backend check of M00 to M02 that names a dedicated setup also passes on the hosted setups, run with `shakedown run --each-setup`; the result file names every machine and its mod versions; every process is stopped; and `--repeat 10` of M00's rope checks finishes within their ceilings with no hang and no `invalid`.
- **Fallback:** the other route, the smallest runner of the mod's own in `tools/` that starts the host and the joining client with no person, loads the mod and Shakedown's addon so the same check files run there, reports each check's outcome and script errors as Shakedown's result does, and stops every process it started. If neither route passes, hosted runs would need a person at each release, which changes GEN-01's promise that the checks run every setup by themselves, so it goes to the user before M03 starts.

### SPK-05 The animation toolchain run by script

- **Before:** M05. **Serves:** CLB-03, CLB-08, PLAT-04, and the own animations and models of `spec/07-tech-stack.md`, section 2.
- **Unproven:** nobody has driven Blender, the Arma 3 Object Builder add-on and Arma 3 Tools for this mod, headless or otherwise.
- **Run:** a script installs Blender and the add-on at versions looked up at that time, builds one hold pose on the game's man skeleton from a script, exports it to `.rtm` headless, and HEMTT binarizes it with Arma 3 Tools. A Shakedown check plays the state with `switchMove` in singleplayer and on a dedicated server. A step that needs a person, such as installing Arma 3 Tools through Steam, goes to the coordinator as numbered steps.
- **Pass:** the state plays on every machine, no RPT logs a skeleton, bone or animation error, and rerunning the script makes the same file. The same chain makes and binarizes one model.
- **Fallback:** first the ArmaRig and Armatoolbox route the research names (`research/05-engine-player-on-rope.md`). If neither runs by script, the mod's own states are defined in config over vanilla animation files: PLAT-04 holds, the look does not improve, and the gap goes to the user and into `deferred/`, since release 0.1.0 is to ship the mod's own animations.

### SPK-06 The Linux dedicated server in WSL2, under Shakedown

- **Before:** M06. **Serves:** GEN-01, PLAT-02, PLAT-03, PLAT-04, gate G8.
- **Unproven:** no test has run the Linux server. Research notes that SteamCMD needs an account logged in past Steam Guard. Shakedown 0.2.0 has no Linux dedicated server; its extension is written so it builds for Linux (Shakedown 0.2.0, `spec/00-overview.md`, "Scope").
- **Run:** a script installs the Linux dedicated server (Steam app 233780) with CBA and the mod in WSL2; the SteamCMD login goes to the coordinator as numbered steps. First, the setup is added to Shakedown: a dedicated mode whose server runs in WSL2 with the session's server config and the Linux build of Shakedown's extension, joined by Windows game clients and a headless client, taken into section 2 of `spec/07-tech-stack.md` with the release that has it. The backend's project declares the setups `linux-cba` and `linux-cba-ace`, shaped as `dedicated-cba`.
- **Pass:** every backend check of M00 to M05 that names a dedicated setup passes on the Linux setups with `shakedown run --each-setup`, M00's rope checks with the late client `p3` among them; the server's RPT has no missing-file or missing-addon error; and every process in WSL2 and on Windows is stopped.
- **Fallback:** the other route, the smallest runner of the mod's own in `tools/` that starts the server in WSL2 and the Windows clients, with Shakedown's addon loaded so the same check files run, and stops every process it started. If neither route passes, the Linux step of G8 waits on the user's choice of a Linux host, a change to what GEN-01 and PLAT-02 promise goes to the user, and M06 does not close without it.

### SPK-07 A rope that swings and lies over the lips below it, alike on every machine

- **Before:** M14. **Serves:** ROPE-09, ROPE-10, CLB-13, MP-01, PERF-01, PERF-02, PERF-05, choice C4.
- **Unproven:** SPK-01 and its follow-up found no rope that swings within the bar of MP-01 with a margin, at a cost every machine carries (`deferred/03-dynamic-ropes.md`): each machine simulates an engine rope apart, and the Verlet chain met the bar by 17 cm at 2.0 ms a frame for each held rope. Nothing that swings has yet collided with a building. An engine rope collides with terrain but hung straight through a cargo tower's roof and a concrete wall's top (`research/04-engine-ropes.md`, section 3), so a rope that lies over a lower roof needs collision of the mod's own, which no test has tried or costed.
- **Run:** DEF-03's options 5 and 4, in that order, each with collision. When a rope appears, every machine with a player and the server find once, from the rope's state, the surfaces below and beside the anchor that the rope can reach within its length, by rays on the geometry LOD as the edge finder looks (`research/tests/edge-probe/`), and keep them as a few planes and lips per rope; the rope then collides with that set at each step, with no ray cast per step. Option 5 lays the posed rope over those lips and swings its part below the hands as a damped pendulum; option 4 steps a chain of points 1 m apart at 20 Hz against them. The server steps the rope as every machine does, and its rope is the one MP-01 measures. Targets: ropes of 15 m and 30 m down a straight face, a face with a lower roof sticking out 2 m at 4 m below the lip, a balcony, a window sill, a step in a rock cliff and a tower platform, on the vanilla objects of ROPE-03. A climber on each, driven by `agh_fnc_setClimbInput`, `agh_fnc_setSideInput` and `agh_fnc_pushOff` on their own machine, at the default speeds, sliding at 3 m/s, walking the wall and pushing off, so the hands each machine sees are a real climber's and not a scripted marker. In singleplayer, and on a dedicated server with two clients, a late joiner and a client that joins while a rope swings; then a performance run with 20 ropes up and two climbers.
- **Pass:** on every machine every point of every rope lies within 0.5 m of the server's, half the bar of MP-01, still, while the climber moves and while the rope settles, the late joiner and the client joining while it swings included; every rope lies over the same lips on every machine, never runs through a top, and no point is ever at the map origin; it settles within the settling time of `spec/04-functional-requirements.md`, section 1. A held rope costs each machine with a player, and the server, under 0.4 ms a frame on the machine the checks run on, its collision included, so that two climbers stay inside PERF-05's 5 % at 60 frames a second. Finding a rope's surfaces costs each machine under 5 ms, once per rope, the budget of a placement scan (PERF-06). A settled rope nobody is on costs no per-frame script (PERF-01). With 20 ropes up and two climbers, PERF-05 holds. The user sees the swing and a rope over a lower roof from two clients, handed over by a G7 check.
- **Fallback:** first, option 5 with the lips of its collision set as the bends of a posed path: the rope lies over the lower lips as a pose found once from the rope's state, and swings only below the hands. It meets ROPE-10 by a traced path rather than by the rope's own collision, which is less than the user asked for, so it goes to the user before M14 builds it. If no option passes, the posed rope of ROPE-01 stays, ROPE-09, ROPE-10 and CLB-13 go back to the user with the readings, and M14 waits on the answer.

### SPK-08 The climber who swings

- **Before:** M02. **Serves:** CLB-02, CLB-11, CLB-12, CLB-14, CLB-15, MP-01, MP-06, AUTH-06, PERF-02, PERF-05, choice C3.
- **Unproven:** SPK-02 held a climber with `setVelocityTransformation` on a straight line at 0.3 m/s to 3 m/s; nothing has swung one. Four things are unmeasured. What the keep-out's rays cost each frame on the climber's machine: the edge finder's calls of 10 to 15 rays cost under 0.62 ms (`research/07-engine-edge-detection.md`), and nothing has costed rays every frame (`research/01-advanced-grappling.md`, open question 10). Whether a watcher and a late joiner see a swing that turns back and stops against a wall as smoothly as a straight climb, and whether the hands each machine sees, and so the rope each draws, stay within MP-01's bar at swing speeds of up to about 5 m/s, where SPK-01's follow-up moved the hands at 0.5 m/s. Whether a unit let go of mid-swing carries the swing's velocity into the engine's fall: test `player-leaves-rope` measured a downward velocity only (open question 12). And whether a step off onto a top that is not the anchor's, a balcony, a ledge or a window sill, finds the top and its room from the climber's feet.
- **Run:** Shakedown checks whose climber's own machine runs the swing of CLB-14 with the values of `spec/04-functional-requirements.md`, section 1, and moves the climber with `setVelocityTransformation`, on a placed rope's line down a straight face of `Land_Cargo_Tower_V1_F` and down the face of `Land_i_House_Big_01_V1_F` with its balcony and window sills, vanilla objects of ROPE-03. Driven by `agh_fnc_setClimbInput`, `agh_fnc_setSideInput`, `agh_fnc_pushOff`, `agh_fnc_climbOver` and `agh_fnc_letGo` on the climber's machine: holding on for 60 s; a push off straight out and to each side with 3 m, 10 m and 25 m of rope above the hands; walking the wall until gravity holds the climber, then releasing; a push off with slide held; a swing round the tower's corner; a let go mid-swing 6 m up, toward the house's balcony door and away from it; a step off onto the balcony and onto a sill from a swing, and under a low overhang the mission places; one frame of 0.5 s forced mid-swing; the same push off at 20 and at 60 frames a second. In singleplayer, and on a dedicated server with two clients and a late joiner who watch; then the climber's frame cost with the keep-out on and off, and PERF-05's mission with two climbers swinging.
- **Pass:**
  - The swing: with 10 m above the hands a push off goes 2.0 ± 0.3 m out and is back on the face within 3.5 ± 0.5 s; walking the wall holds the climber within 3° of 30° off straight below the top; released, they come to rest within 15 s; the hands are never further from the top than the length above them by more than 0.01 m.
  - The keep-out: no part of the body, sampled every frame at the feet, the hips and the hands, comes closer than 0.25 m to the face or the corner it swings into, nothing moves away from them faster than 0.1 m/s after it stops, and the climber passes the balcony door.
  - The cost: the swing with its keep-out costs the climber's machine under 0.3 ms a frame on the machine the checks run on, the look for a top to step off under 5 ms a look, the budget of a placement scan (PERF-06), and with two climbers swinging PERF-05 holds.
  - The watcher: on each other client and on the late joiner, the climber's drawn position (`getPosASLVisual`) changes from one frame to the next by no more than 0.1 m more or less than it changed the frame before, over more than 100 frames of each swing, and every point each machine draws the rope through lies within 0.5 m of the server's rope, half the bar of MP-01, while the climber swings.
  - Let go: in the frame after it, the unit's velocity is within 0.5 m/s of the swing's, and it lands where the fall takes it, through the balcony door when let go toward it.
  - Step off: from a swing to the balcony and to the sill the step off is granted and ends crouched on the top; under the overhang it is refused with the "no room" hint.
  - The long frame moves the climber no further than 0.05 s of swing does; 20 and 60 frames a second differ by under 0.1 m out and 0.2 s back.
  - The user sees the swing as smooth from a second client, and says how it feels from the climber's seat, each handed over by a G7 check.
- **Fallback,** part by part:
  - The cost: the keep-out casts its rays at most 20 times a second and keeps the surfaces it found as planes between them, or casts fewer rays, one along the step and one toward the face. A player sees no difference, so the spec does not change.
  - The watcher or MP-01: first the hold by `attachTo` a helper the swing moves, C3's fallback (`spec/07-tech-stack.md`, section 8); then a lower top speed for the swing, by a stronger damping or a softer push off, which changes values of section 1 and goes to the user with the readings before M02 builds on it.
  - Let go: the climber's machine sets the released unit's velocity to the swing's with `setVelocity`, on its own machine (P2), and the engine's fall takes it from there; CLB-02 holds as written.
  - Step off: the placement scan is fitted to look from the climber's feet, as SPK-03 fitted it to the placer's; if a target still fails, CLB-15, US-070 criterion 4 and US-071 go to the user with the readings and move to a later milestone, while the swing, walking the wall, pushing off and letting go into an opening stay in M02.

### SPK-09 One machine runs the whole loop

- **Before:** M15, first in it (ORD-04). **Serves:** gates G1 to G7 as section 5 of `spec/07-tech-stack.md` places them, its section 6.7, and CLAUDE.md's working rules.
- **Unproven:** nothing in this repository has run a HEMTT script, listed both Shakedown projects from one worktree, carried a round from its worktree through Shakedown's gates to `main`, or had two rounds take turns on one Shakedown session.
- **Run:**
  - In a worktree: HEMTT v1.23.1 runs `hemtt check` and `hemtt build --no-bin` on `main`; `hemtt script check_names` runs G2, once on `main` and once with a path in a config that names a file in another case and a folder with a capital letter, made in the worktree and thrown away. `shakedown version`, and `shakedown list` of the backend's project and of the test developer's, print every check with its setups; a Claude Code session started at the worktree's root gets both projects' agent tools from `.mcp.json`, and every tool answers.
  - In the same worktree: the round checks what the machine needs before a run (section 6.7), runs one check of each project in each of its setups and a G7 hand over with the user at the machine, and commits the outcomes on its branch. The coordinator fast-forwards `main` to it.
  - Turns: while one round keeps a Shakedown session up, a second round, in another worktree, finds it with `shakedown status`, waits by the rule of section 6.7, and starts once the first has stopped its session. With Steam closed, `shakedown session start` refuses and names Steam.
- **Pass:** G1 and G2 pass on `main`, and G2 fails on each planted name; `shakedown list` prints the checks and setups of both projects; the agent tools answer; the round's branch lands on `main` with no subagent pushing; the second round starts only after the first left the machine free, and `shakedown status` shows no session after each; the Steam refusal names Steam. The time from a commit in the round's worktree to its first outcome is recorded.
- **Fallback,** part by part, none of which changes what the spec promises:
  - `.mcp.json` with `--project` does not start a project's tools: a session that needs them starts in that project's folder, beside a `.mcp.json` of its own.

## 5. Stubs

| Stubbed | Stand-in | Until |
|---|---|---|
| The mod's animation states | Vanilla placeholder states; climb over as a scripted move ending in a vanilla crouch | M05 |
| Slide (`agh_fnc_setClimbInput` with `slide`) | Holds still, as `none` does | M02 |
| The default key of push off (CLB-12) | Unbound; the user binds it in the addon controls for M02's in-game check and picks the default there | M02's in-game check |
| Item models and pictures | Vanilla models and pictures | M05 for hooks and the gun, M07 for the round |
| The item switches (CFG-02) | Every item on | M08 |
| The rope limit (CFG-03) | No limit; the rope count is kept from M00 | M08 |
| ACE interaction, unconscious state and throw | The interaction menu and the game's own life state and throw | M10 |
| The player-hosted setups in G4 | Dedicated and singleplayer only | M03, on the setup SPK-04 settles |
| The Linux dedicated setups | Windows dedicated only | M06, on the setup SPK-06 settles |

## 6. Infrastructure, by the milestone that first needs it

| Milestone | Built |
|---|---|
| M00 | The source folders of `spec/07-tech-stack.md`, section 3: `addons/` with `main`, `common`, `items`, `rope` and `climb`, `include/`, `tests/`, `.hemtt/`. The HEMTT build and gates G1 to G5, run by a test runner of the mod's own in singleplayer and on a dedicated server with clients, late clients, headless clients and the mod sets `cba` and `cba,ace`, and by a name check, which M15 replaces with Shakedown and a HEMTT script. The GPL-2.0-or-later notice on every source file. The remote-execution whitelist, the request checks of AUTH-02 and AUTH-03, the rope state and its join-in-progress entry, the rope count, the hint display, the settings for rope lengths and hand climb speeds, the keybinds climb up, climb down and let go, and let go in the scroll menu. |
| M01 | `addons/throw`, the catch and miss sounds, the missed hook's ground holder, the edge and thrown-reach settings. |
| M15 | The backend's Shakedown project in `tests/`: `shakedown.toml` with the mods and setups of `spec/07-tech-stack.md`, section 6.7, the version pins, the reload's `source`, `prefix` and rebuild, the library folder, and every backend test ported to Shakedown checks; the in-game checks in `tests/g7/`; G2's `.hemtt/scripts/check_names.rhai`; the root `.mcp.json`. The test developer's project in `acceptance/`, with every acceptance check of M00 and M01, by its owner. `harness/` and `acceptance/run.ps1` removed. |
| M02 | The keybinds slide, climb over, move left, move right and push off and their scroll-menu actions, with those of climb up and climb down, the key hint, stamina, the room check, the slide, the climber's swing with its keep-out and the step off (CLB-14, CLB-15), the sideways speed, load-floor and room settings, the player documentation in `docs/`. |
| M03 | The player-hosted setups SPK-04 settles, the disconnect handler, re-adding the player's actions on every unit change. |
| M04 | `addons/gun`, the grapple gun's settings. |
| M05 | `addons/anims`; `tools/` with the Blender and Object Builder scripts. |
| M06 | The Linux dedicated setups SPK-06 settles, the performance run, the release contents of GEN-03, the signing key, the server admin documentation. |
| M08 | The item switches and the rope limit. |
| M09 | `addons/eden`. |
| M10 | `addons/compat_ace`. |
| M11 | Mod `agt` and its setups in the backend's Shakedown project, and in the test developer's by its owner. |
| M12 | `addons/zeus`. |
| M13 | Mod `emr` and its setups in the backend's Shakedown project, and in the test developer's by its owner. |
| M14 | The rope that swings and its collision set in `addons/rope`; the performance run with held ropes swinging. |

## 7. What every milestone's exit criteria hold

Besides its own criteria, a milestone closes when gates G1 to G5 pass for what it touched, on the setups ORD-09 names; the test developer's acceptance suite for it passes with its findings closed (G6); the user has signed off its in-game checks (G7); and `docs/milestones/mNN.md` reports what it built, with the docs of `docs/` and their indexes brought up to date. The last milestone of a phase also passes G8 and cuts the release.
