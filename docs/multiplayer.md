---
type: Documentation
title: The rope in multiplayer
description: "How the server holds authority over a shared rope, how two requests at once give one holder, how a player who joins late, leaves, crashes or respawns finds the ropes, how actions survive a mission's scripts, what goes over the network for a climber, what a watcher sees, and what a broken rope leaves."
---

# The rope in multiplayer

M03 makes one rope hold up for a whole squad on a dedicated server. Everything here runs alike in singleplayer, where the one machine is the server and the player's at once, and on a dedicated server with game clients and headless clients: server code is chosen by `isServer` and player code by `hasInterface`, never by `isDedicated` (PLAT-01, P2). The player-hosted server and the Linux dedicated server are M16's (`plan/milestones/m16.md`).

## Authority

The server decides every rule and writes all of a rope's state (P1, AUTH-01): the anchor and its public variables (`spec/07-tech-stack.md`, section 6.4), the holder, the count. A player's machine asks with `remoteExecCall` to one of the server functions of section 6.5, whitelisted for the server alone (AUTH-07), and moves its player only on the server's answer (AUTH-06).

### Requests

Every server function runs the request checks first (`agh_fnc_requestOk`, AUTH-02, AUTH-03): the arguments are an array with the right count and types, the first a unit, and in multiplayer that unit is local to the machine that sent the request. A request from a headless client arrives with sender 0 and fails, as does one that names a unit of the server, of the headless client or of another player. A request that fails, or names an anchor that is no rope, is dropped without a script error and logged once on the server, `AGH|refused|<function>|<sender>`, and gets no answer and no hint (FB-03). A request the rules refuse, such as a retrieve of a rope someone is on, answers the asking machine with the reason.

### The claim

`agh_fnc_srvGetOn` reads the holder and writes it in one unscheduled step (AUTH-04, C2): a `remoteExecCall` runs it unscheduled, so nothing runs between the read and the write. Two requests that reach the server together, from one machine or two, give the rope to the first; the second finds it taken and its machine hears `taken`, raises `agh_refused` and shows "Someone is on this rope.". The refused unit is never moved, since only the grant moves a unit (AUTH-06).

A null or dead holder counts as free when the next request comes (`agh_fnc_ropeIsFree`, C7), so a holder the server missed never blocks the rope (MP-02, US-029 2).

### Any player of any side

Nothing of the rope reads a unit's side: any player of any side lists, draws, gets on, climbs over and retrieves any rope (ROPE-04, ROPE-05, US-011).

## Refusals

"Get on rope" and "Retrieve rope" are offered while any rope is in reach, held or free (RET-01, CTL-02): only the server knows for sure who holds it, so the player who chooses either at a held rope is refused and told why. Each refusal shows the reason's hint (FB-03), among them `taken`, "Someone is on this rope.", and `outOfReach`, "Too far from the rope.", the server judging the reach from where it has the unit.

## Actions

Every action is an `addAction` on the player's own unit (C6), never in the commanding menu, so a mission that hides the commanding menu leaves them be (US-052 2). Each machine with a player adds them on every unit change, a respawn included (`docs/placed-rope.md`, "The items and the actions"), and, since a mission's `removeAllActions` or `removeAction` takes them away without any event, looks once a second whether its player's unit still carries each of them and adds them again, the ones still there removed first so none shows twice (US-052 1, CTL-03). The unit's marks `agh_rope_actions` and `agh_climb_actions` hold `[unit, action ids]`. The keys are CBA keybinds and need nothing on a unit change.

## Join in progress

A rope's one join entry, `agh_fnc_clRopeAppeared`, tied to its anchor, reaches a player who joins before their own scripts run (C5, PR-12, PERF-04); the joining machine lists the rope once its state has arrived, draws it, and offers its actions. A removed rope's entry goes with it. A player who leaves and joins again is a joining player like any other.

## Disconnect

When a player leaves or crashes, the server's `HandleDisconnect` frees every rope the player's unit holds at once (`agh_fnc_onDisconnect`, MP-02, PLAT-09); nothing moves the unit any more, so whether it goes or stays behind as an AI, it drops off the rope. The ropes the player put up stay, unchanged, for anyone (MP-03). A crash reaches the server only at its own timeout for a player who stops answering; from then on it is the same disconnect. While a rope is held, the server also checks the holder twice a second and frees the rope once the holder is gone, dead, down or in a vehicle.

## Every way off a rope

Every way a climber comes off a rope frees it on the server (MP-02). The climber's machine ends the hold, `agh_fnc_holdEnd`, with a reason, and tells the server with `agh_fnc_srvLeave`; the server frees the rope with `agh_fnc_setHolder`.

| How the climber comes off | What frees the rope | Held by |
|---|---|---|
| Lets go, by key or menu, swinging or still, and falls | `srvLeave`, `letGo` | `backend/climb/PR-07-get-on-climb-let-go`, `backend/climb/CLB-02-let-go-as-the-game-fall`, `backend/climb/CTL-02-let-go-scroll-menu` |
| Climbs over at the top | the server's own grant, `agh_fnc_srvClimbOver` | `backend/climb/PR-08-slide-end-top-climb-over` |
| Steps off onto a top beside the rope | the same | `backend/spk/SPK-08-step-off` |
| Climbs or slides down to the ground | `srvLeave`, `ground` | `backend/climb/PR-07-get-on-climb-let-go`, `backend/climb/PR-07-ground-in-a-long-frame` |
| Their feet come down on solid ground elsewhere | `srvLeave`, `ground` | `backend/climb/CLB-16-a-swing-onto-a-balcony-takes-the-climber-off-the-rope` |
| Goes unconscious, by the game or by ACE | `srvLeave`, `down`, or the server's look twice a second, whichever is first | `backend/climb/CLB-05-unconscious-drops-at-the-foot`, `backend/climb/CLB-05-unconscious-after-a-slide` |
| Dies | the same | `backend/rope/MP-02-every-other-way-off-a-rope-frees-it` |
| Respawns after dying on it | the death; the new unit is on no rope | `backend/rope/CTL-02-actions-after-respawn`, on a dedicated server |
| Is put into a vehicle | `srvLeave`, `moved`, or the server's look | `backend/rope/MP-02-every-other-way-off-a-rope-frees-it` |
| Is moved by a mission, an admin or another mod, more than 5 m in a frame (`AGH_MOVED_FAR`) | `srvLeave`, `moved` | the same |
| Leaves the game or crashes | `HandleDisconnect`, `agh_fnc_onDisconnect` | the same, for the server's part; `backend/rope/US-029-holder-leaves`, on a dedicated server |
| The rope is removed or breaks | the rope goes with its holder | `backend/rope/ROPE-07-anchor-deleted` |
| Any of them, and the server never hears of it | the climber's next request to get on a rope | `backend/rope/MP-02-every-other-way-off-a-rope-frees-it` |

A climber put into a vehicle or moved away stays there: the hold ends in the next frame and puts them nowhere. A move of 5 m or less in one frame is taken back by the hold, which puts the climber on the rope again. A modified client that moves its own climber further in a frame so takes them off the rope, and frees no other (US-073).

The last row is the server's answer to a lost leave (M06-007, the user's decision of 2026-12-27). Only a player who is on no rope is offered "Get on rope", by their own machine's state, so when a unit the server has on a rope asks for one, `agh_fnc_srvGetOn` frees the rope it had them on first, whatever becomes of the request. One request is not such a one: a second, sent before the answer to the first arrived. A machine's calls arrive in the order it sent them, and it reports its climber's height in the first frame of the hold (`agh_fnc_srvHeight`), so a request that comes before the first report was sent before the hold and changes nothing, for 5 s at most (`AGH_ASK_TWICE`), in case the reports are blocked too. The request acts on the sender's own unit alone (AUTH-02), so nobody frees a rope another player is on; a client that forges one while it is on a rope only loses its own hold on that rope.

## Respawn

The engine hands a respawned unit the variables of the unit that died. The server clears the `agh_onRope` a respawned unit comes with; the player's machine sets the new unit's climb state to `OFF` and adds its actions (`docs/placed-rope.md`). A player who died on a rope freed it at the death: the climber's machine lets go the first frame the unit is dead or down, and the server's watch frees the rope within half a second, a dead holder counting as free meanwhile (US-053 3).

## What goes over the network

A rope's state goes out only when it changes: up, down, or a new holder (PERF-03). Nothing goes out for a rope nobody is on (PERF-01). For a held rope, the climber's machine reports the height of the hip on the rope at most four times a second (`agh_fnc_srvHeight`), and the server shares the length of rope above the hip, `agh_rope_above` on the anchor, each time it has moved 0.25 m, and no more than 10 times a second however often a client reports: a report within 0.1 s of the last share is shared once that 0.1 s is up, with the newest height (`agh_fnc_ropeSetHeight`). The climber's movement reaches every other machine through the engine's own sync of the unit (C3).

## Remote execution, whitelists and BattlEye

A player's machine reaches the server only by `remoteExecCall` of the server functions of `spec/07-tech-stack.md`, section 6.5, each with one array, and the server reaches players only by the client functions there; the mod's `CfgRemoteExec` (`addons/main/cfgremoteexec.hpp`) lists each server function with `allowedTargets = 2` and `jip = 0`, and each client function with `allowedTargets = 1`, and sets no `mode`, which stays the game's or the mission's (AUTH-07). No player's machine remote-executes a command of the game: a missed hook a player takes with the game's Take is hidden on every machine by the server, which the taker's machine asks with `agh_fnc_srvTaken`, and the server hides only a holder of the mod's within 6 m of the taker once its own copy is empty, waiting at most 2 s for that (THR-03). `backend/rope/AUTH-07-every-remote-call-is-a-whitelisted-function` reads the whitelist and every remote call in the mod's scripts. A mission that sets its own `CfgRemoteExec` replaces the mod's and lists these entries itself, and a server with BattlEye adds an exception for the server functions to `remoteexec.txt`; the README says how, for server admins (DOC-01). Both are looked at by hand on the release's server in M06's G7, since Shakedown starts every server with BattlEye off and plays a mission of its own.

A blocked call drops nobody (MP-05): no machine waits on an answer to stay on a rope. A climber's height reports and rope states go unanswered; a climb over, a get on or a retrieve the server never hears does nothing, and a climber whose climb over goes unanswered stays on the rope. A let go releases the climber at once, on their own machine, whether or not the server hears it (PR-09), and so does a fall or the ground. Where the server never hears that the climber left (`agh_fnc_srvLeave` blocked), it keeps them as the rope's holder until they next ask to get on a rope, that one or any other, go down, get into a vehicle, leave the game or the rope is removed ("Every way off a rope"): until then nobody else gets on that rope and nobody retrieves it. So an admin who sets a whitelist of their own lists every entry (DOC-01).

## A climber through lag

The climber's machine moves its climber each frame by its own swing and asks the server for nothing to stay on (C3), and the server frees a hold only on a let go, a climb over, the ground, a removed or broken rope, unconsciousness or death, a vehicle, a move their own machine reports, their own next request to get on or a disconnect, never on a late or missing report (CLB-10). A frame of 0.05 s or longer counts as 0.05 s in the swing (US-074). `backend/climb/CLB-10-a-climber-stays-on-through-a-stalling-server-and-long-frames` climbs a climber up and down while the server and the climber's own game each hold a frame 0.3 s in every second, so every report and update arrives late and in bursts: the climber is on the rope in every frame.

## What ropes cost

A rope nobody is on runs no per-frame script and sends nothing (PERF-01); a held rope runs the climber's swing on their machine and, on each machine with a player, one handler that poses held ropes through the hip it sees (PERF-02), at a cost that does not grow with the ropes beside it, since it moves no simple object (`docs/placed-rope.md`, "How the rope is drawn"). `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` reads the frame rate of a dedicated server and two clients with 20 ropes up and two climbing against the same mission without ropes (PERF-05); `docs/testing.md`, "The performance run", lists the run of a release, and `docs/milestones/m06.md` its readings.

## What a watcher sees

The climber's machine moves the unit itself each frame where the swing has it, with half the swing's velocity and attached to nothing (C3, `docs/climbing.md`), and every other machine draws the unit from the engine's updates of it and stops it where the climber's machine stops it (MP-06, US-057; SPK-08, `docs/milestones/m05.md`). Between updates, about once a second while the climber moves, every other machine draws them on by the velocity they carry. A put of the climber's animation on their own machine, the game's `switchMove`, reaches every other machine with the next update, and from it to the one after every other machine draws the climber falling, so the climber's machine puts the animation as seldom as it can and kicks the unit for four frames from each put, which brings the update after within a few frames: a watcher sees the climber some 3 cm lower for those frames, at most about 0.1 m (`docs/animations.md`, "What other machines see of a put"; `docs/milestones/m06.md`, "A watcher on a dedicated server sees the climber jump").

## A broken rope

The rope is drawn from local objects that nothing in the engine breaks (ROPE-06), so a rope breaks only when its anchor goes without the mod taking it down: deleted by the engine, a mission script or another mod, from any machine, or destroyed. The server's `Deleted` and `Killed` handlers on the anchor then take the rope down as broken (`agh_fnc_ropeBroken`, ROPE-07, C15): the holder is released and falls as on a let go, the count drops, `agh_ropeDown` with `broken` reaches every machine with a player, whose rope and actions go, and a missed hook of the rope's item falls from 0.55 m out over the drop from the lip and lies at the foot of the face, where anyone takes it with the game's "Take" (US-050). Where a missed hook already lies below within 1.5 m across the ground, the new one is laid on the ground instead, 1.5 m to either side along the face or 1.2 m further out, the first of those 1.5 m clear of every missed hook there, so it still lies within 2 m of the anchor's foot: the engine throws a holder that lands or is laid within about 1.5 m of another off it, as far as into the face (M03-001). The event's anchor is `objNull` on a machine it reaches after the anchor is gone. The climber's own machine also lets go the first frame its anchor is gone.
