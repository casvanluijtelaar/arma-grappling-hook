---
type: Specification
title: Non-functional requirements
description: "The non-functional requirements of arma-grappling-hook: server authority and anti-cheat, multiplayer performance and the cost of a rope, and the platforms it runs on, Linux dedicated servers included."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Non-functional requirements

These requirements have their own IDs: AUTH for server authority and anti-cheat, PERF for performance, PLAT for platforms. The functional requirement each one serves is named beside it.

## 1. Server authority and anti-cheat

The threat is a player with a modified client who can run any script on their own machine and send any remote call the server allows. The mod must hold every rule in `04-functional-requirements.md` against such a player, and must never let them act for another player.

- **AUTH-01** Every rule is decided on the server: who is on a rope, catch or miss, the rope count, whether an item is switched on, retrieve, place, climb over, Zeus place and remove. Only the server writes the state of a rope or a missed hook (MP-04). A loose rope has no state: no rule reads it (ROPE-11).
- **AUTH-02** Every request names the unit it acts for. In multiplayer the server accepts it only when that unit is local to the machine that sent it. A request from a headless client, or with no sender, is refused. In singleplayer, where there is no sender, the check is not made.
- **AUTH-03** The server checks every value a client reports before using it: types and counts of the arguments; that a named rope exists; that a height on the rope a holder reports lies within the rope, from its lowest point to its top; that a reported landing belongs to a throw of that item the server saw that player make and that no landing report has answered yet, so a forged or repeated report is dropped and leaves neither a rope nor a missed hook; that a reported origin is within the report tolerance of where the server has the player; that a touched point is within the item's reach of that origin; and it reruns the edge check and the room check itself. A request that fails is dropped without a script error and logged once.
- **AUTH-04** The holder of a rope is read and written in one unscheduled step on the server, so two requests can never both be granted (ROPE-04, US-036).
- **AUTH-05** A Zeus request is accepted only when, at that moment, the sending unit has a Zeus (curator) assigned to it. A client that is not Zeus, or that names the Zeus player's unit from another machine, is refused with no effect (MSN-02, US-045).
- **AUTH-06** A client moves its player onto a rope only after the server's grant arrives, and only within the range the server granted: from the rope's bottom to its anchor, no further from the rope's top than the length of rope above the holder's hip that the server has, plus the range tolerance of `04-functional-requirements.md`, section 1, and not above the rope's top. That is the reach of the swing (CLB-14): wherever the rope lets the climber swing, walk the wall or push off (CLB-11, CLB-12), and no further. Every machine, the server included, draws a rope through its holder's hip only within that range, and through the nearest point within it when the hip it sees is outside; the server shares the length of rope above the holder's hip it has on the rope's anchor each time it moves 0.25 m, well inside the range tolerance, so every machine knows the range. A step off onto a top beside the rope is granted only where the server's own edge and room checks find that top within the reach to step off of the holder's feet as the server has them (CLB-15, AUTH-03). A client that moves its player elsewhere does not change any rope's state on any other machine.
- **AUTH-07** Every function a client may call on the server is listed in the mod's remote-execution whitelist with the server as its only target, and takes one array of arguments, so a server's BattlEye remote-execution filter can name it. No client may call any of the mod's functions on another client. Calls from the server to clients are listed with clients as their only target (MP-05).
- **AUTH-08** A switched-off item is refused on the server, whatever the client shows (CFG-02).
- **AUTH-09** Nothing a client sends can make the server create more ropes than the limit (CFG-03), delete a rope another player is on (RET-02), or put a second player on a rope (ROPE-04).

## 2. Multiplayer performance and the cost of a rope

Frame rates and costs are measured on the machine the checks run on and compared with each other, not with players' machines. The targets in PERF-03 and PERF-06 are set without a source; the user confirms them on the first performance run.

- **PERF-01** A rope nobody is on costs no per-frame script on any machine and sends nothing over the network. A rope costs its anchor object and, on each machine with a player, the local simple objects it is drawn with: one for every 0.3 m of rope, at most 100 for the long 30 m rope and never more than 334 for a rope of 100 m, each the game's rope segment at its own size (ROPE-05), and the hook on the lip. The loose rope of a missed hook costs the same once it lies still: no per-frame script and nothing over the network on any machine (ROPE-11).
- **PERF-02** A rope someone is on costs per-frame script on the climber's machine for the climb, its swing and its keep-out (CLB-14) and its look for a top to step off onto at most twice a second (CLB-15), within the cost SPK-08 allows, and on each machine with a player for drawing the rope through the climber's hip, which poses the rope again in each frame the hip has moved 2 cm within 50 m of the player's view, so that it stays at the hip of a swinging climber, and at most 20 times a second further off: under 1.30 ms a frame for each held rope, the budget the user allowed on 2026-12-18 (`human:casvanluijtelaar`). That cost holds however many ropes hang beside it: the machine moves no simple object to pose a held rope, since the engine looks through every simple object near one it moves (C4). It sends nothing over the network beyond the engine's own sync of the climber, the climber's report of their height on the rope at most four times a second and the server's share of it (AUTH-06). The loose rope of a hook in flight or falling (ROPE-11), the game's own rope, costs each machine that makes it under 2.0 ms a frame, the engine's work and the mod's handler together, the user's allowance of 2026-12-18 for a rope in flight (`human:casvanluijtelaar`), for the few seconds until its hook lies still or has caught, with the 20 ropes of PERF-05 up where it flies too, and the mod sends nothing for it; once its hook lies still the mod runs nothing for it. The rope's physics, which SPK-10 measured at 4.4 ms to 17 ms a frame for a held rope and 5.2 ms upward for a rope in flight, comes after release 0.1.0 and is held to these budgets when it does (DEF-03). Once still, a rope nobody is on costs nothing per frame (PERF-01).
- **PERF-03** Rope state is sent only when it changes: a rope going up, coming down, or its holder changing. The climber's movement reaches others through the engine's own sync of the unit, not through the mod's broadcasts. The server sends a climber's height to other machines no more than 10 times a second.
- **PERF-04** A player who joins in progress receives each rope as one entry, with its state; there is no broadcast of all ropes at once, and a removed rope leaves nothing in the join queue.
- **PERF-05** With the rope limit's 20 ropes up and two players climbing, the server's and a client's average frame rate stay within 15% of the same mission with no ropes. The user set 15% on 2026-12-18 (`human:casvanluijtelaar`) so that two climbers fit: two held ropes at the 1.30 ms a frame PERF-02 allows each take a frame of 16.7 ms at 60 frames a second to 19.3 ms, 13.5% fewer frames.
- **PERF-06** Deciding one catch or miss costs the server under 1 ms on average over the decisions of a run, on the machine the checks run on, and a placement under 5 ms on average. The mean is the target, by the user's choice of 2026-12-09 (`human:casvanluijtelaar`) on SPK-03: on a dedicated server the slowest landing cost 1.15 ms and the mean 0.20 ms, and the game's clock resolves a single decision only to about 1 ms (`docs/milestones/m01.md`). The edge finder measured in research cost under 0.62 ms per call.
- **PERF-07** The rope limit (CFG-03) bounds the total cost; its default is 20 and an admin can lower or raise it.

## 3. Platforms

- **PLAT-01** The mod runs in singleplayer, on a player-hosted server (the host is a client and the server at once) and on a dedicated server with game clients and headless clients. Server code runs wherever the mission's server is; player code runs wherever there is a player. No code relies on a dedicated server to tell server from client (GEN-01).
- **PLAT-02** A Linux dedicated server starts with the mod and runs every process in `03-processes.md`. Every file and folder name in the mod is lower case and matches, in case, every path that refers to it.
- **PLAT-03** The mod ships no extension (DLL or shared library); everything is script and config, so the same build runs on Windows and Linux servers.
- **PLAT-04** The animation states the mod adds are new states of the mod's own. They change no state that AI or the game's own moves use, and log no skeleton or bone errors on start, on Windows or Linux.
- **PLAT-05** A headless client runs none of the mod's player code and sends no request.
- **PLAT-06** The mod requires Arma 3 2.22 or later and CBA_A3 v3.19.0 or later, and runs with ACE3 v3.21.2 or without ACE3.
- **PLAT-07** Each machine's log shows no error from the mod on any supported setup: no script error, no missing file, no missing addon, no config error (CMP-05).

## 4. What join in progress and disconnect must preserve

- **PLAT-08** A player who joins in progress sees, before they can act: every rope up, with its anchor, length, bottom, item and holder; every missed hook on the ground, with its loose rope; and the server's settings (MP-01, US-030).
- **PLAT-09** A player who disconnects or crashes leaves: every rope they put up, unchanged; any rope they held, free, the grapple gun's included; any missed hook of theirs, on the ground. Nothing waits for them to come back (MP-02, MP-03).
