---
type: Research
title: "Engine: multiplayer, locality and authority"
description: "How Arma 3 decides which machine runs what, how a client asks the server and is identified, how rope state reaches join-in-progress players, how disconnects and Zeus are detected, and how a server-authoritative design settles two players grabbing one rope."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mps, resource: "https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)", read: 2026-10-30 }
  - { id: rex, resource: "https://web.archive.org/web/20241203184748/https://community.bistudio.com/wiki/Arma_3:_Remote_Execution (oldid 352065)", read: 2026-10-30 }
  - { id: cfgrex, resource: "https://web.archive.org/web/20250320023336/https://community.bistudio.com/wiki/Arma_3:_CfgRemoteExec (oldid 369492)", read: 2026-10-30 }
  - { id: remoteexec, resource: "https://web.archive.org/web/20250318134202/https://community.bistudio.com/wiki/remoteExec (oldid 370655)", read: 2026-10-30 }
  - { id: remoteexeccall, resource: "https://web.archive.org/web/20241212034218/https://community.bistudio.com/wiki/remoteExecCall (oldid 369336)", read: 2026-10-30 }
  - { id: reowner, resource: "https://web.archive.org/web/20250325211255/https://community.bistudio.com/wiki/remoteExecutedOwner (oldid 365035)", read: 2026-10-30 }
  - { id: isre, resource: "https://web.archive.org/web/20250315205655/https://community.bistudio.com/wiki/isRemoteExecuted (oldid 365039)", read: 2026-10-30 }
  - { id: isrejip, resource: "https://web.archive.org/web/20250325212648/https://community.bistudio.com/wiki/isRemoteExecutedJIP (oldid 365041)", read: 2026-10-30 }
  - { id: pubvar, resource: "https://web.archive.org/web/20250313004055/https://community.bistudio.com/wiki/publicVariable (oldid 343848)", read: 2026-10-30 }
  - { id: setvar, resource: "https://web.archive.org/web/20250325020647/https://community.bistudio.com/wiki/setVariable (oldid 369355)", read: 2026-10-30 }
  - { id: addaction, resource: "https://web.archive.org/web/20250418105930/https://community.bistudio.com/wiki/addAction (oldid 370885)", read: 2026-10-30 }
  - { id: meh, resource: "https://web.archive.org/web/20250327162537/https://community.bistudio.com/wiki/Arma_3:_Mission_Event_Handlers (oldid 373075)", read: 2026-10-30 }
  - { id: eh, resource: "https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)", read: 2026-10-30 }
  - { id: owner, resource: "https://web.archive.org/web/20231217102620/https://community.bistudio.com/wiki/owner (oldid 310826)", read: 2026-10-30 }
  - { id: clientowner, resource: "https://web.archive.org/web/20250115151111/https://community.bistudio.com/wiki/clientOwner (oldid 353110)", read: 2026-10-30 }
  - { id: setowner, resource: "https://web.archive.org/web/20250317055555/https://community.bistudio.com/wiki/setOwner (oldid 351991)", read: 2026-10-30 }
  - { id: isserver, resource: "https://web.archive.org/web/20250115092426/https://community.bistudio.com/wiki/isServer (oldid 369339)", read: 2026-10-30 }
  - { id: hasinterface, resource: "https://web.archive.org/web/20250317081947/https://community.bistudio.com/wiki/hasInterface (oldid 369395)", read: 2026-10-30 }
  - { id: isdedicated, resource: "https://web.archive.org/web/20250118043647/https://community.bistudio.com/wiki/isDedicated (oldid 337566)", read: 2026-10-30 }
  - { id: ismp, resource: "https://web.archive.org/web/20250420135329/https://community.bistudio.com/wiki/isMultiplayer (oldid 369356)", read: 2026-10-30 }
  - { id: allcurators, resource: "https://web.archive.org/web/20250317054522/https://community.bistudio.com/wiki/allCurators (oldid 310757)", read: 2026-10-30 }
  - { id: curunit, resource: "https://web.archive.org/web/20250117220209/https://community.bistudio.com/wiki/getAssignedCuratorUnit (oldid 369128)", read: 2026-10-30 }
  - { id: curlogic, resource: "https://web.archive.org/web/20250115153547/https://community.bistudio.com/wiki/getAssignedCuratorLogic (oldid 340929)", read: 2026-10-30 }
  - { id: curator, resource: "https://web.archive.org/web/20250326210947/https://community.bistudio.com/wiki/Arma_3:_Curator (oldid 369849)", read: 2026-10-30 }
  - { id: curfeedback, resource: "https://web.archive.org/web/20250326135425/https://community.bistudio.com/wiki/BIS_fnc_showCuratorFeedbackMessage (oldid 338635)", read: 2026-10-30 }
  - { id: sched, resource: "https://web.archive.org/web/20250304231745/https://community.bistudio.com/wiki/Scheduler (oldid 351907)", read: 2026-10-30 }
  - { id: initorder, resource: "https://web.archive.org/web/20250115124132/https://community.bistudio.com/wiki/Initialisation_Order (oldid 364304)", read: 2026-10-30 }
  - { id: attrs, resource: "https://web.archive.org/web/20250117224337/https://community.bistudio.com/wiki/Eden_Editor:_Configuring_Attributes (oldid 364851)", read: 2026-10-30 }
  - { id: edenobj, resource: "https://web.archive.org/web/20250409200743/https://community.bistudio.com/wiki/Eden_Editor:_Object (oldid 364948)", read: 2026-10-30 }
  - { id: aur, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (commit b58e701, MIT)", read: 2026-10-30 }
  - { id: ag, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling/blob/54fcf86819f7220c3f55dd362ff3f648a6295767/addons/grappling/XEH_postInitClient.sqf (commit 54fcf86)", read: 2026-10-30 }
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: stories, resource: "spec/stories/", read: 2026-10-30 }
  - { id: t-race, resource: "research/tests/mp-claim-race/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)", read: 2026-10-31 }
  - { id: t-owner, resource: "research/tests/mp-remote-owner/README.md (run 2026-10-31: singleplayer and dedicated; player-hosted not run)", read: 2026-10-31 }
  - { id: t-jip, resource: "research/tests/mp-jip-state/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)", read: 2026-10-31 }
  - { id: t-dc, resource: "research/tests/mp-disconnect/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)", read: 2026-10-31 }
  - { id: t-zeus, resource: "research/tests/mp-zeus-identity/README.md (run 2026-10-31 on a dedicated server; manual run 2026-11-01 observed by human:casvanluijtelaar; player-hosted not run)", read: 2026-11-01 }
  - { id: t-action, resource: "research/tests/mp-action-presence/README.md (run 2026-10-31 on a dedicated server; manual run 2026-11-01 observed by human:casvanluijtelaar; player-hosted not run)", read: 2026-11-01 }
  - { id: t-eden, resource: "research/tests/eden-edge-warning/README.md (manual run 2026-11-01 of Zeus on a dedicated server, observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-sync, resource: "research/tests/rope-mp-sync/README.md (run 2026-10-31, dedicated, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
---

# Engine: multiplayer, locality and authority

This file answers topic 6 of the research plan for MP-01 to MP-04, CTL-03, GEN-01, ROPE-04, MSN-02 and the stories US-030, US-034, US-036, US-045 and US-046[^req][^stories].

**How the wiki was read.** On 2026-10-30 the live Bohemia wiki answered every request from this machine with HTTP 403 (a bot check). Every wiki page below is therefore cited by its most recent Wayback Machine snapshot, with the wiki's own revision id (`oldid`) printed on that snapshot. The newest snapshot is from April 2025; a page edited after its snapshot may say more. Locality flags are the wiki's: **LA**/**GA** local or global argument, **LE**/**GE** local or global effect, **SE** server execution[^mps]. Community notes on a page are marked `(unconfirmed)`.

## The commands this file relies on

| Command or handler | Since (Arma 3) | Locality | What it does |
|---|---|---|---|
| `remoteExec` | 1.50 | — | Asks the server to run a function or command on target machines; functions run scheduled, commands unscheduled[^remoteexec] |
| `remoteExecCall` | 1.50 | — | Same, but functions run unscheduled[^remoteexeccall] |
| `remoteExecutedOwner` | 1.70 | — | Machine ID of the client that started the remote execution[^reowner] |
| `isRemoteExecuted` | 1.66 | — | True inside a remote-executed context; false in singleplayer[^isre] |
| `isRemoteExecutedJIP` | 1.68 | — | True when run from the JIP queue[^isrejip] |
| `CfgRemoteExec` | 1.50 (mission `import` since 2.14) | — | Whitelist of what clients may remote-execute[^cfgrex] |
| `publicVariable` | 0.50 | LA GE | Broadcasts a mission variable, JIP-persistent[^pubvar] |
| `setVariable` (public flag) | 0.50 | GA LE; GE with `public = true` | Object or namespace variable; with the flag, broadcast and JIP-persistent[^setvar] |
| `addAction` | 0.50 | GA LE | Adds an action menu entry on this machine only[^addaction] |
| `owner` | 0.50 | GA SE | On the server, machine ID an object is local to; 0 elsewhere[^owner] |
| `clientOwner` | 1.56 | — | Machine ID of the machine running it[^clientowner] |
| `setOwner` | 0.50 | GA SE | Server moves an object's locality to a client[^setowner] |
| `isServer`, `isDedicated`, `hasInterface` | 0.50 | — | Machine role[^isserver][^isdedicated][^hasinterface] |
| `isMultiplayer` | 0.50 | — | True in multiplayer[^ismp] |
| `allCurators`, `getAssignedCuratorUnit`, `getAssignedCuratorLogic` | 1.16 | `getAssignedCuratorLogic` GA | Curator (Zeus) logics and their units[^allcurators][^curunit][^curlogic] |
| Curator event handlers (`CuratorObjectPlaced`, `CuratorObjectDeleted`, …) | 1.16 | LA LE | Run where the curator logic is local[^eh] |
| `HandleDisconnect` | 1.32 | SE | Server-only; gives the unit the player left[^meh] |
| `PlayerConnected`, `PlayerDisconnected` | 1.58 | SE | Server; client joins or leaves, with its owner ID[^meh] |
| `OnUserConnected`, `OnUserDisconnected` | 2.06 | SE | Server; user network ID[^meh] |
| `EntityKilled`, `EntityRespawned` | 1.56 | — | Mission-wide kill and respawn[^meh] |
| `EntityDeleted` | 2.18 | — | Mission-wide deletion of entities that support the `Deleted` handler[^meh] |

## 1. Which machine owns what, and how the server checks a request

### What the engine fixes

- A player's unit is always local to that player's machine. A dedicated server has no player unit[^mps].
- Objects made with `createVehicle` are local to the machine that made them; editor-placed objects and empty vehicles are local to the server; terrain objects (buildings, trees) are local everywhere[^mps].
- The wiki's own model for multiplayer code: the server is "the one ruler of the mission … all the decisions should come from it"; a client "can leave the game at any moment" and "no decisions must be taken client-side"[^mps].
- Commands with a local argument (LA) act only on objects local to the machine running them; commands with a local effect (LE) change only that machine[^mps].

### Ownership the mod should use

- **The rope and its state belong to the server** `(inference)`. The server creates every rope object, so it is local to the server and survives any client leaving (MP-03). The rope's state (anchor, length, item it came from, who is on it) is held in public variables on that object, written only by the server.
- **The player stays local to the player.** The engine keeps a player's unit on the player's machine[^mps], so moving the player along the rope runs there (topic 5 says how). The server decides *whether* the player is on the rope; the client moves the player only after the server has granted it `(inference)`.
- **Every action is a request to the server.** The client runs no rule of its own beyond hiding actions that cannot apply. It sends the request with `remoteExecCall` to target `2` (the server, dedicated or hosted[^remoteexec]); the server checks it, writes the new state and answers the sender.

### Identifying the sender

`remoteExecutedOwner` returns the machine ID of the client that started the remote execution; `owner` on the server returns the machine ID an object is local to[^reowner][^owner]. A request names the unit it acts for; the server accepts it only when `owner _unit == remoteExecutedOwner` `(inference)`. Because a player's unit is local to the player's machine[^mps], a modified client that names another player's unit fails this check (US-034). On a dedicated server the check holds for each client's own request and fails for a client naming another player's unit, with and without CBA[^t-owner].

Limits the check must respect:

- `remoteExecutedOwner` returns **0** in singleplayer, outside a remote-executed context, and for requests from a headless client[^reowner]; on a dedicated server a headless client's request arrives with `isRemoteExecuted` false and `remoteExecutedOwner` 0, and in singleplayer `owner` of the player's unit is 0 as well[^t-owner]. `isRemoteExecuted` is always false in singleplayer[^isre]. So the check applies only when `isMultiplayer`[^ismp], and a 0 sender in multiplayer is refused `(inference)`. A community note warns that answering to owner 0 sends to everyone[^reowner] `(unconfirmed)`.
- A request "initialized directly from the server" skips the client-side validity step; this includes a hosted server[^rex]. What `remoteExecutedOwner` returns when the **host** of a player-hosted server asks the server is not stated `(unconfirmed)`; a community note says `clientOwner`, `owner` and the creator ID can disagree on a hosted server[^clientowner] `(unconfirmed)`. Test `mp-remote-owner` records it[^t-owner].

### Locking down what a client can call

- `CfgRemoteExec` rules "only apply to clients. The server is not subject to any limitations"[^cfgrex]. `mode = 1` allows only whitelisted functions and commands; `allowedTargets = 2` lets a function reach only the server; `jip = 0` forbids the JIP flag[^cfgrex].
- A mod can ship its own `CfgRemoteExec` to allow its own functions. If a mission defines one too, the mission's overrides it unless the mission imports the mod's with `import CfgRemoteExec as CfgRemoteExecMod;` (since 2.14)[^cfgrex]. The page also says that where several definitions exist, `mode` comes from the last parsed and whitelists merge[^cfgrex]; the two statements are not reconciled on the page `(unconfirmed)`.
- The wiki advises against remote-executing `call` or `spawn` and recommends remote-executing a named function instead[^remoteexec].
- Community notes on `remoteExec` and `CfgRemoteExec` say BattlEye's `remoteexec.txt` filters remote execution on the string `format ["%1 %2", functionName, str params]`, and that servers commonly allow `*_fnc_*` functions taking an array; mod makers should remote-execute such functions rather than raw commands[^remoteexec][^cfgrex] `(unconfirmed)`.

So the mod's client-to-server calls are all `TAG_fnc_*` functions that take one array, each whitelisted in the mod's `CfgRemoteExec` with `allowedTargets = 2`, and its server-to-client calls are `TAG_fnc_*` functions with `allowedTargets = 1` `(inference)`. Server admins with a locked-down mission `CfgRemoteExec` need the mod's entries imported; the docs must say so `(inference)`.

## 2. Actions on every client, after join in progress and respawn

### What the wiki says

- `addAction` has a global argument and a **local effect**: the action exists only on the machine that added it. It "will be ignored on dedicated servers"[^addaction].
- The condition of an action on the player is evaluated every frame; on another object only within about 50 m and while the player looks at it; never while a dialog is open[^addaction].
- An action added to a unit "stays on corpse after kill. So this action is lost for the new body after respawn"; it has to be added again on respawn[^addaction] (community note); on a dedicated server the respawned unit indeed had no such action[^t-action].
- If the server blocks `execVM` in `CfgRemoteExec`, an action whose script is a file path does not run; code or a function does[^addaction] `(unconfirmed, community note)`.
- The wiki's own example for an object action seen by every player: the server remote-executes `addAction` to all machines[^addaction].
- Remote executions are executed on remote clients in the order they were sent; JIP-queued ones are not ordered[^remoteexec].

### Why Advanced Grappling's climb action went missing

Advanced Grappling added "Climb rope" and "Pick up rope" once, as `player addAction [...]`, from a CBA client post-init handler[^ag]. No code adds it again on respawn. An action added once to the player is gone from the respawned unit, on a dedicated server for a client present from the start and for one that joined in progress; an action re-added from a `Respawn` handler, and actions on an object, stay[^t-action]. The scroll menu shows the same: after respawn the user saw the re-added action ("B is always visible in the menu") and not the one added once; the two actions on the object (a can) showed only with the crosshair on it and "disappear at the same time" at about 4 m by eye, which is their own distance condition; the client who joined in progress saw all three from 1–2 m[^t-action]. In missions without respawn the action stays, which fits players seeing it in some missions and not in others `(inference)`. The plan treats this repository as a source for what the mod offered, not how it worked[^req]; here it is read only to name the cause the test confirms.

Advanced Urban Rappelling, which Advanced Grappling's repository describes itself as extending, installs its actions differently: the server `publicVariable`s its install code and sends it to all clients with `remoteExecCall [..., -2, true]`, and each client re-adds actions whenever its player has none, checking every 5 s[^aur]. The wiki says the `CfgRemoteExec` rules apply only to clients[^cfgrex]: a server-issued `remoteExecCall [..., -2, true]` of a function missing from a mission's whitelist (`mode = 1`) reached a client present from the start and one that joined in progress, with BattlEye off, and its action showed in their scroll menus[^t-action]. In that mission (`mode = 1`) the debug console's Local Exec ran nothing on either client, with no error in the RPT; the whitelist is the likely cause `(inference)`[^t-action]. A mission that locks down `CfgRemoteExec` may so take the debug console away from its admins and testers `(inference)`.

### What the mod should do

- Put rope actions on the **rope object**, not on the player, added on every machine with `hasInterface` when that rope first appears there (see section 3), with conditions that read the server's state `(inference)`. They then do not depend on respawn, and a JIP client gets them through the same path that gives it the rope. An action on an object shows only while the player looks at that object[^addaction][^t-action]; which object carries a rope's actions, so that a player aims at something drawn, is open, since a rope's free end lies in a different place on each machine[^t-sync] `(inference)`.
- Actions that belong to the player (place a hook at an edge, let go) are added for the current unit and again after every respawn and every unit switch — through a `Respawn` handler or CBA's player events (topic 9) `(inference)`.
- The action's script is a function call, never a file path[^addaction].
- ACE interactions are added the same way on every client; topic 9 covers the ACE API.

## 3. How a player who joins in progress gets the ropes

### What the wiki guarantees

- Variables broadcast with `publicVariable` reach JIP clients "with the value they held at the time", before client event scripts such as `init.sqf` run[^pubvar]. Too frequent or too large broadcasts "can cause other aspects of the game to experience bandwidth problems"[^pubvar].
- `setVariable` with `public = true` broadcasts the variable and it is "persistent (JIP compatible)"[^setvar]; the Multiplayer Scripting JIP table marks public `setVariable` and JIP-flagged remote executions as synchronised in Arma 3[^mps]. Setting a public variable to `nil` removes it everywhere[^mps].
- A `remoteExec` with the JIP flag is stored in the server's JIP queue and run on every joining client[^rex]. A custom JIP ID replaces an earlier entry with the same ID; `remoteExec ["", id]` removes it[^rex]. When the JIP parameter is an object, the entry is tied to that object and removed from the queue when the object is deleted[^remoteexec]. The JIP flag needs a target of 0 or a negative number[^remoteexec].
- "The order of persistent remote execution for JIP players is not guaranteed"[^remoteexec].
- On a joining client, "persistent functions are called" (the JIP queue) before `initPlayerLocal.sqf` and before functions with the `postInit` attribute[^initorder].
- Object init fields run again on every machine for every JIP player, so global-effect code in them runs again[^mps][^edenobj].

### Proposed sync `(inference)`

1. **State on the rope object.** The server keeps each rope's state in public variables on the server-created rope object: anchor position, length, item class, holder. A JIP client receives them with the object[^setvar]; deleting the object removes them with it.
2. **One JIP entry per rope, tied to the object.** When the server creates a rope it sends `[_rope] remoteExecCall ["TAG_fnc_ropeAppeared", 0, _rope]`. Every machine with an interface, now and later, runs it: it adds the actions and any local visuals. Deleting the rope drops its entry from the queue[^remoteexec]. The entry carries only the object; the function reads the current state from the object's variables, so the queue never holds stale state.
3. **No reliance on order.** Each entry stands alone, since JIP order is not guaranteed[^remoteexec].
4. **Functions exist before the queue runs.** Because the JIP queue runs before `postInit`[^initorder], the functions it calls are compiled at `preInit` (CfgFunctions or CBA's `PREP`), never defined in a `postInit` script.
5. **Who is on the rope** is the holder variable. How the moving player looks to a JIP client is the engine's normal unit sync plus topic 5's method; how the rope itself is seen by a JIP client is topic 4.

On a dedicated server with CBA, a client joining in progress ran each object-tied JIP entry with the object's public variables already at their current values, in the frame before its postInit functions, and got no entry for an object deleted before it joined[^t-jip]. A server push on `PlayerConnected`[^meh] arrived in the same frame with the same values[^t-jip], so it stays a fallback only. A single `publicVariable` holding every rope is avoided: it resends the whole value on every change[^pubvar] `(inference)`.

The rope object itself reaches a client who joins in progress, but its free end does not follow the server's: on a dedicated server the joining client drew a server rope from its anchor with the free end about 26 m out, the client present from the start about 25 m out in another direction, and the server about 1–3 m from the anchor[^t-sync]. State the mod needs alike on every machine (where a rope ends, how long it is) is therefore sent as the server's variables, not read from each machine's rope `(inference)`; topic 4 covers how the rope is drawn.

## 4. Disconnects and what a leaving player owned

- `HandleDisconnect` (1.32) "must be added on the server and triggers only on the server"; it passes the unit the player occupied, the player's ID, UID and name. Returning `true` keeps that unit alive as server-side AI "even with `disabledAI = 1`"[^meh].
- `PlayerDisconnected` (1.58) and `OnUserDisconnected` (2.06) fire on the server with the leaving client's owner ID or network ID, not its unit[^meh].
- `EntityKilled` (1.56) reports any kill[^meh]; `EntityDeleted` (2.18) any deletion of an entity that supports the `Deleted` handler[^meh].

**Freeing the rope (MP-02).** The server clears the holder of any rope held by the unit in `HandleDisconnect` and returns `false` (or nothing) so the unit is not kept as AI `(inference)`. As a second line, the claim handler treats a holder that is null or dead as free, so a missed event never blocks a rope for good `(inference)`.

**Objects a leaving player owned (MP-03).** The wiki says nothing about what happens to objects a client created with `createVehicle` or `ropeCreate` when that client leaves `(unconfirmed)`. On a dedicated server, objects a client created with `createVehicle` stay when it leaves or crashes and pass to the server (`owner` 2)[^t-dc]. The mod still creates every rope on the server, which stays when any client leaves `(inference)`. When a client leaves the mission, `PlayerDisconnected` then `HandleDisconnect` fire at once, and `OnUserDisconnected` only when the client's connection ends; when its game crashes, all three fire about 15 s later, `HandleDisconnect` last. In both cases `HandleDisconnect` cleared the holder[^t-dc].

`setOwner` can hand a server object to a client and back, but since 1.40 must not be used on units with AI[^setowner]; the mod has no need for it `(inference)`.

## 5. Two players grab one rope at the same moment (US-036)

### What the wiki states about scheduling

- `remoteExecCall` runs functions in the **unscheduled** environment; `remoteExec` runs them scheduled[^remoteexeccall][^rex].
- In the unscheduled environment "the executing instance waits until the called function is finished. This ensures the execution order"[^sched].
- Scheduled scripts share 3 ms a frame; a script that reaches that budget "will be paused in the middle of its execution" and resumes in a later frame, possibly after other scripts[^sched]. Code inside `isNil { }` runs unscheduled[^sched].
- Remote executions "are queued and are therefore executed in the same order on remote clients"[^remoteexec].
- The "Call" in `remoteExecCall` does not mean "right away"; the call still goes through the network queue[^remoteexeccall].

### The race and how the server settles it

Two clients each see a free rope and each send "get on". Without a single referee, both clients could put their player on the rope, or a check on one machine and a write on another could cross.

In the proposed design only the server writes the holder. The claim handler reads the holder and, if it is free, writes the new holder, in one unscheduled function run through `remoteExecCall`. Because unscheduled code runs to its end before anything else on that machine continues[^sched], the second request's handler cannot run between the first one's read and write; it sees the holder already set and is refused, and the refused client gets the "someone is on the rope" hint (US-019) `(inference)`. Which of the two wins is the order the server handles them in, not who pressed first on their screen `(inference)`.

The trap is a scheduled handler: with `remoteExec` (or `spawn`) the scheduler may pause the handler between its read and its write and run the other request in between, so both are granted[^sched] `(inference)`. If a handler must be scheduled, the read and write go inside one `isNil { }` block[^sched] `(inference)`.

The client never puts its player on the rope before the server's grant comes back `(inference)`. The wiki does not state outright that the server processes incoming remote executions one at a time on one thread; it is implied by the unscheduled guarantee and the queue `(unconfirmed)`. On a dedicated server the unscheduled handler granted exactly one of two claims in each of 50 rounds, 29 of them with both claims in the same server frame[^t-race]. A scheduled handler with `uiSleep 0` between check and write did not double-grant in 50 rounds either[^t-race]; that shows no race in those rounds, not that the scheduled form is safe.

## 6. Telling Zeus from a player (MSN-02, US-045)

- `allCurators` returns every curator logic (Game Master module); `getAssignedCuratorUnit` returns the unit assigned to a logic; `getAssignedCuratorLogic` returns the logic a unit has access to, and takes a global argument[^allcurators][^curunit][^curlogic].
- Community notes on both say they return `objNull` right after the assignment, including at mission time 0[^curunit][^curlogic] `(unconfirmed)`.
- A Game Master module's curator can be a specific unit, a player with a given UID, or the server admin[^curator]; there can be several[^curator].
- Curator event handlers are added to the curator logic, not the player, and "are executed only where the curator is local - on the machine that is in control of it"[^eh]. `CuratorObjectPlaced` and `CuratorObjectDeleted` pass the curator and the entity[^eh].
- An addon's objects are available to Zeus only when they are listed in `units[]` of their `CfgPatches` and the addon is active[^curator]. `BIS_fnc_showCuratorFeedbackMessage` (1.16) shows the curator a refusal message[^curfeedback].

**Proposed gate `(inference)`.** A Zeus request (place or remove a rope) goes to the server like any other request and names the Zeus player's unit. The server accepts it only when `owner _unit == remoteExecutedOwner` (in multiplayer) **and** `!isNull getAssignedCuratorLogic _unit` at the moment of the request. A player who is not Zeus fails the second check; a client naming the Zeus player's unit fails the first. The Zeus-only functions are whitelisted with `allowedTargets = 2` so they cannot be aimed at clients.

**How Zeus places and removes ropes `(inference)`.** Zeus places a helper object of the mod's class (listed in `units[]` so it can be unlocked[^curator]). `CuratorObjectPlaced` fires on the Zeus machine[^eh], which sends the place request with the helper's position and facing; the server checks the sender and the edge (topic 7), creates the rope and deletes the helper. To remove a rope, the server makes rope objects editable for curators (the wiki's own example remote-executes `addCuratorEditableObjects` to the server[^remoteexec]); `CuratorObjectDeleted` on the Zeus machine, or the server's `EntityDeleted`[^meh], triggers the server to drop the holder (US-041). On a dedicated server, a curator logic the server creates and assigns to a remote player is local to that player's machine, and the server sees the assignment through `getAssignedCuratorLogic` within a quarter second; the gate accepted the Zeus player's own request and refused a non-Zeus player's and a forged one[^t-zeus]. A placement through the Zeus interface fired `CuratorObjectPlaced` on the Zeus client only: not on the server, whose handler sat on the same logic, and not on the other client[^t-zeus].

What a Zeus placement of a helper showed on a dedicated server[^t-eden]:

- The helper's config `init` handler ran on all three machines at placement, and the server removed a helper with no edge before the Zeus client's `CuratorObjectPlaced` check ran. So the server can check and remove a Zeus-placed helper by itself, without a request from the Zeus client `(inference)`; the Zeus request still carries who placed it, which the `init` handler does not `(inference)`.
- Zeus put the helper on the ground under the cursor, facing 0°, every time, also when the user aimed at a cargo container's roof (4 tries, roof about 2.6 m up). A Zeus-placed helper therefore does not land on a roof by itself; how Zeus marks a roof lip is open.
- The helper was listed in Zeus only once its editor category was one the game defines; with a missing category (`EdObjects`), Zeus did not list it and showed a config error.

## 7. Singleplayer, hosted and dedicated

| Machine | `isServer` | `hasInterface` | `isDedicated` | `isMultiplayer` |
|---|---|---|---|---|
| Singleplayer | true | true | false | false |
| Player-hosted server (host) | true | true | false | true |
| Client of either server | false | true | false | true |
| Dedicated server | true | false | true | true |
| Headless client | false | false | false | true |

From the Multiplayer Scripting tables and each command's page[^mps][^isserver][^isdedicated][^hasinterface][^ismp]. In singleplayer the game "acts as a player-hosted server"[^mps], and `remoteExec`/`remoteExecCall` behave there as in multiplayer[^rex].

What breaks when a mod forgets a case:

- **`isDedicated` used for "server"**: server code never runs on a hosted server or in singleplayer. The wiki lists this as the case a dedicated-only test misses[^mps].
- **`if (isServer) … else …` for "client"**: the host of a hosted server is both, so client code never runs for the host; the wiki calls this pattern wrong and says to use `hasInterface` for player code[^mps].
- **Target `-2` for "all players"**: `-2` excludes the server, "also not hosted server", so the host gets nothing[^remoteexec]. The wiki's pattern is `[0, -2] select isDedicated`[^remoteexec].
- **`player` on a dedicated server**: it has no player unit (`player` is null)[^mps]; server code must not use `player`.
- **`addAction` on a dedicated server**: ignored[^addaction]; harmless but it must not be the way actions reach clients.
- **Identity check in singleplayer**: `remoteExecutedOwner` is 0 and `isRemoteExecuted` false[^reowner][^isre]; a check that demands a matching owner refuses every singleplayer action unless it is limited to `isMultiplayer` `(inference)`.
- **Eden attribute expressions** run only on the server in multiplayer[^attrs]; object init fields run on every machine and again for every JIP player[^edenobj].

The wiki recommends testing every mission in singleplayer, on a player-hosted server and on a dedicated server, and describes running a local dedicated server with two clients (`loopback = true`, `kickDuplicate = 0`, BattlEye off)[^mps]. The engine tests in `research/tests/mp-*` use that setup.

## What this means for the spec

- **MP-04**: every rule is checked in a server function reached by `remoteExecCall` to target 2, whitelisted in the mod's `CfgRemoteExec` with `allowedTargets = 2`; the server checks `owner _unit == remoteExecutedOwner` in multiplayer. Only the server writes rope state.
- **MP-01**: rope state is public variables on a server-created rope object; each rope has one JIP queue entry tied to that object; the spec can require that a JIP player sees ropes and holders "as the server holds them", except for where a rope's free end is drawn, which each machine simulates itself[^t-sync].
- **MP-02**: the server frees ropes in `HandleDisconnect` and treats a null or dead holder as free.
- **MP-03**: ropes are always created by the server, never by the throwing client.
- **ROPE-04**: one holder per rope, set only by the server's unscheduled claim handler.
- **CTL-03**: rope actions are added on every machine with an interface when the rope appears there, including through the JIP queue; player actions are re-added after respawn. Actions call functions, never file paths.
- **GEN-01**: the mod uses `isServer` for server code and `hasInterface` for player code, never `isDedicated`, never `-2` alone as "all players"; the checks run in singleplayer and on a dedicated server, and on a player-hosted server from M16.
- **MSN-02**: Zeus requests are accepted only when the sender owns a unit with an assigned curator logic; Zeus places a helper object that the server turns into a rope. `CuratorObjectPlaced` fires only on the Zeus machine, while the helper's `init` handler also runs on the server[^t-zeus][^t-eden]. Zeus drops the helper on the ground under the cursor, so the spec must say how Zeus picks a roof lip (US-040)[^t-eden].
- **US-030**: covered by the JIP sync above; test `mp-jip-state`.
- **US-034**: a forged unit fails the owner check; occupied and retrieve-while-occupied are refused by server state.
- **US-036**: the claim is one unscheduled server function; test `mp-claim-race`.
- **US-045**: covered by the Zeus gate; test `mp-zeus-identity`.
- **US-046**: covered by object actions added through the rope's JIP entry; test `mp-action-presence`, whose actions on an object and re-added player action showed in the scroll menu after respawn and after join in progress[^t-action].
- **CFG-03 (related)**: the rope limit is counted and enforced on the server, in the same handler that creates ropes `(inference)`.
- **Docs (spec gap)**: the spec should say that a server whose mission defines its own `CfgRemoteExec` must import the mod's entries, and which BattlEye `remoteexec.txt` exclusion the mod needs. A server-issued call is not held back by the mission's whitelist[^t-action], so only client-to-server calls need the entries `(inference)`.

## Open questions

- Player-hosted servers: every multiplayer test above ran on a dedicated server only, because no runner then started a hosted server unattended (`research/14-test-automation.md`); SPK-04 adds that setup to Shakedown before M16. What `remoteExecutedOwner` and `owner` return for the host, the claim race with the host as a claimer, a client leaving a hosted server, the host as Zeus, and actions on the host stay open.
- Test `mp-claim-race`: the unscheduled handler held in 50 rounds and so did the scheduled one; the run does not show when the scheduler resumes a suspended script, so the scheduling argument in section 5 stays `(inference)` for the scheduled form.
- Test `mp-zeus-identity`: the curator was assigned by script, not by an Eden Game Master module, and ZEN was not loaded; either may change where the logic is local.
- How does Zeus place a rope on a roof lip? Zeus put the helper on the ground under the cursor, facing 0°[^t-eden]. Whether ZEN, a placement mode, or a server search upward from the placed point gives a lip is open (US-040).
- Why did the debug console's Local Exec run nothing in the mission with a `CfgRemoteExec` whitelist[^t-action]? The whitelist is the likely cause `(inference)`; a run with and without the whitelist would settle it.
- Test `mp-disconnect`: `ropeCreate` between two client-created cans, one with simulation off, returned `objNull` on the client, so the fate of a client-created rope is not recorded.
- `CfgRemoteExec` merge rules: the page both says a mission's definition overrides a mod's and that whitelists from several definitions merge. Which holds decides what admins must do.
- BattlEye `remoteexec.txt` behaviour is known only from community notes; the filter text a server needs for the mod is open.
- The live wiki could not be read (HTTP 403); pages edited after their April 2025 snapshots should be re-read when the wiki is reachable.

[^mps]: https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)
[^rex]: https://web.archive.org/web/20241203184748/https://community.bistudio.com/wiki/Arma_3:_Remote_Execution (oldid 352065)
[^cfgrex]: https://web.archive.org/web/20250320023336/https://community.bistudio.com/wiki/Arma_3:_CfgRemoteExec (oldid 369492)
[^remoteexec]: https://web.archive.org/web/20250318134202/https://community.bistudio.com/wiki/remoteExec (oldid 370655)
[^remoteexeccall]: https://web.archive.org/web/20241212034218/https://community.bistudio.com/wiki/remoteExecCall (oldid 369336)
[^reowner]: https://web.archive.org/web/20250325211255/https://community.bistudio.com/wiki/remoteExecutedOwner (oldid 365035)
[^isre]: https://web.archive.org/web/20250315205655/https://community.bistudio.com/wiki/isRemoteExecuted (oldid 365039)
[^isrejip]: https://web.archive.org/web/20250325212648/https://community.bistudio.com/wiki/isRemoteExecutedJIP (oldid 365041)
[^pubvar]: https://web.archive.org/web/20250313004055/https://community.bistudio.com/wiki/publicVariable (oldid 343848)
[^setvar]: https://web.archive.org/web/20250325020647/https://community.bistudio.com/wiki/setVariable (oldid 369355)
[^addaction]: https://web.archive.org/web/20250418105930/https://community.bistudio.com/wiki/addAction (oldid 370885)
[^meh]: https://web.archive.org/web/20250327162537/https://community.bistudio.com/wiki/Arma_3:_Mission_Event_Handlers (oldid 373075)
[^eh]: https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)
[^owner]: https://web.archive.org/web/20231217102620/https://community.bistudio.com/wiki/owner (oldid 310826)
[^clientowner]: https://web.archive.org/web/20250115151111/https://community.bistudio.com/wiki/clientOwner (oldid 353110)
[^setowner]: https://web.archive.org/web/20250317055555/https://community.bistudio.com/wiki/setOwner (oldid 351991)
[^isserver]: https://web.archive.org/web/20250115092426/https://community.bistudio.com/wiki/isServer (oldid 369339)
[^hasinterface]: https://web.archive.org/web/20250317081947/https://community.bistudio.com/wiki/hasInterface (oldid 369395)
[^isdedicated]: https://web.archive.org/web/20250118043647/https://community.bistudio.com/wiki/isDedicated (oldid 337566)
[^ismp]: https://web.archive.org/web/20250420135329/https://community.bistudio.com/wiki/isMultiplayer (oldid 369356)
[^allcurators]: https://web.archive.org/web/20250317054522/https://community.bistudio.com/wiki/allCurators (oldid 310757)
[^curunit]: https://web.archive.org/web/20250117220209/https://community.bistudio.com/wiki/getAssignedCuratorUnit (oldid 369128)
[^curlogic]: https://web.archive.org/web/20250115153547/https://community.bistudio.com/wiki/getAssignedCuratorLogic (oldid 340929)
[^curator]: https://web.archive.org/web/20250326210947/https://community.bistudio.com/wiki/Arma_3:_Curator (oldid 369849)
[^curfeedback]: https://web.archive.org/web/20250326135425/https://community.bistudio.com/wiki/BIS_fnc_showCuratorFeedbackMessage (oldid 338635)
[^sched]: https://web.archive.org/web/20250304231745/https://community.bistudio.com/wiki/Scheduler (oldid 351907)
[^initorder]: https://web.archive.org/web/20250115124132/https://community.bistudio.com/wiki/Initialisation_Order (oldid 364304)
[^attrs]: https://web.archive.org/web/20250117224337/https://community.bistudio.com/wiki/Eden_Editor:_Configuring_Attributes (oldid 364851)
[^edenobj]: https://web.archive.org/web/20250409200743/https://community.bistudio.com/wiki/Eden_Editor:_Object (oldid 364948)
[^aur]: https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (commit b58e701, MIT)
[^ag]: https://github.com/casvanluijtelaar/Advanced-Grappling/blob/54fcf86819f7220c3f55dd362ff3f648a6295767/addons/grappling/XEH_postInitClient.sqf (commit 54fcf86)
[^req]: spec/client-requirements.md
[^stories]: spec/stories/
[^t-race]: research/tests/mp-claim-race/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)
[^t-owner]: research/tests/mp-remote-owner/README.md (run 2026-10-31: singleplayer and dedicated; player-hosted not run)
[^t-jip]: research/tests/mp-jip-state/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)
[^t-dc]: research/tests/mp-disconnect/README.md (run 2026-10-31 on a dedicated server; player-hosted not run)
[^t-zeus]: research/tests/mp-zeus-identity/README.md (run 2026-10-31 on a dedicated server; manual run 2026-11-01 observed by human:casvanluijtelaar; player-hosted not run)
[^t-action]: research/tests/mp-action-presence/README.md (run 2026-10-31 on a dedicated server; manual run 2026-11-01 observed by human:casvanluijtelaar; player-hosted not run)
[^t-eden]: research/tests/eden-edge-warning/README.md (manual run 2026-11-01 of Zeus on a dedicated server, observed by human:casvanluijtelaar)
[^t-sync]: research/tests/rope-mp-sync/README.md (run 2026-10-31, dedicated, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)
