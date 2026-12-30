---
type: Documentation
title: The placed rope
description: "How a hook is placed and puts a rope up, how every machine draws it, how a player gets on, climbs, lets go and retrieves it, what the server checks, which state and events show it, and what is not built yet."
---

# The placed rope

A grappling hook is placed at an edge and leaves a rope, through PR-05, PR-06, PR-07, PR-09 and PR-10 of `spec/03-processes.md`, under the server's authority. The rope, its state, who is on it, climbing it and taking it down, read the same on every machine, and every machine with a player draws the rope alike (MP-01, C4).

## The items and the actions

The hook placed is the hook thrown, `agh_hook_short` or `agh_hook_long`, one item (ITM-01; `docs/thrown-hook.md`), chosen for the throw or not. Every hook's class names in its config entries what its rope is: `agh_length`, the setting that holds the rope's length, and `agh_gives`, the item a retrieval or a missed hook gives back. `agh_fnc_hookItem [itemClass]` reads both, for a throw, a shot and a placement alike.

Three classes of release 0.1.0 are none of the items and still work, for the missions, crates and saved kits that name them (`spec/07-tech-stack.md`, section 6.1). They are hidden (`scope` 1, `scopeArsenal` 0, `scopeCurator` 0), so the Arsenal, the editor's crates and Zeus list none of them, and have the name, weight, picture and rope of the item they became. The game's Arsenal loads a saved kit that names one and gives it, and a loadout set by script or a mission does too:

| Class | What the player can do with it | Gives back |
|---|---|---|
| `agh_placed_short`, `agh_placed_long` | Place it: an inventory item (`CBA_MiscItem`), so it cannot be thrown. "Place hook" places it before a hook of the same length. | `agh_hook_short`, `agh_hook_long` |
| `agh_gunhook_short` | Load it into the grapple gun and fire it (`docs/grapple-gun.md`). | `agh_gunhook_long` |

Each machine with a player adds the interaction-menu actions to its player's unit, and again to each new unit it controls, a respawned unit included, and again within a second when a mission removes them (C6, `docs/multiplayer.md`, "Actions"). The engine hands a respawned unit the variables of the unit that died, so the machine marks a unit that has the actions with the unit itself, sets a new unit's climb state to `OFF` unless it holds that unit on a rope, and the server clears the `agh_onRope` a respawned unit comes with (`EntityRespawned`):

| Action | Offered while | Calls |
|---|---|---|
| Place hook (15 m), Place hook (30 m) | the unit is off any rope, carries that hook, chosen for the throw or not, and its machine last found an edge at its feet (`agh_place_edge`; "Where it is offered") | `agh_fnc_placeHook [unit, itemClass]` |
| Get on rope | the unit is off any rope and a rope is in reach, held or free (the server refuses a held one with `taken`) | `agh_fnc_getOn [unit, anchor]` |
| Retrieve rope | the unit is off any rope and a rope is in reach, held or free | `agh_fnc_retrieve [unit, anchor]` |
| Let go of the rope | the unit is on a rope | `agh_fnc_letGo [unit]`, as the let go key |

These are the game's scroll-menu actions (CTL-02); every action of the mod is in the scroll menu, and the actions of a player on a rope are in `docs/climbing.md`. To retrieve, a rope is in reach within 2.0 m of any point of it, its coil included (RET-01); to get on, when a part of it that can be climbed is (`docs/climbing.md`, "The parts of a rope"). The menu works the rope in reach out at most five times a second, from the ropes the machine has listed.

The keys are CBA keybinds under the mod name `Grappling hooks`, listed with their defaults in `docs/climbing.md`. A key acts only while the player is on a rope; otherwise it passes through to the game.

## Where it is offered

"Place hook" shows only where a hook can be placed (PLC-01, CTL-02). `agh_fnc_placeLook` keeps the answer on each machine with a player, in `agh_place_edge`, the unit an edge was found for or `objNull`, and the action's condition reads that alone in the frame.

It runs every 0.5 s, and looks only for a unit that is alive, on foot, off a rope and carries a hook to place, and only once that unit has moved 0.1 m or turned 10° from where it last looked, `agh_place_at`. So a player who stands still causes no look. One look answers for both lengths.

- **First the ground.** A lip has the drop setting free below it and lies at most the catch height over the feet, and nothing stands lower than the ground. So where the ground is nowhere far enough below the feet, read at 16 points up to 3.6 m round them, there is no edge, and the look ends: on level ground, in streets and on ground floors.
- **Else the server's own placement scan** (below), `agh_fnc_findEdgeTop`, a part of it a frame: five steps of its walk, or one place where the walk judges a lip. What the menu offers and what the server grants so come from one rule. The scan is of where the player was as it began, and takes 13 frames on average where it finds nothing, up to 26, and fewer where the player faces the edge.

The menu follows a player within about half a second. A request sent as they leave the edge, or after the place changed under a player who stands still, is the server's to refuse with `noEdge`.

What it costs, read in `sp-cba` on the machine the checks run on (PERF-08):

| What | Reading |
|---|---|
| The condition in the menu, each frame | 0.6 µs |
| The tick each 0.5 s, player standing still | 0.02 ms |
| The tick with the ground's heights, which ends the look on open ground and in a street: every one of 500 places | 0.04 ms |
| A whole scan, on floors, roofs, walls and towers, and on rocks | 4.4 and 4.7 ms |
| A part of it, one a frame | 0.39 and 0.42 ms; over 1 ms in 5 of 15,708 parts on buildings, the longest 4.6 ms, and in 12 of 5,202 on rocks, the longest 2.0 ms |
| Walking 8 s along the edge of a deck of containers | 171 of 482 frames with a part, about 0.14 ms a frame over all; the longest frame 18 ms, as with no look |
| Running 8 s on open ground | 15 ticks with the heights, no scan |

Whole and in parts the scan gives the same answer as one that is not made to pause: at 3,700 places, 391 of them with an edge, none differed, and the ground ruled out none with an edge.

## Placing

`agh_fnc_placeHook` sends `agh_fnc_srvPlace [unit, itemClass]` to the server. After the request checks, the server checks that the item is a grappling hook or a hidden hook to place, and that the unit carries one, that the unit is alive and on no rope, and looks for an edge in front of the unit's feet with the placement scan, `agh_fnc_findEdgeTop` (PLC-01), whatever the player's machine offered: it walks from the top under the feet, up to 1.5 m, the way the unit faces and 30° and 60° to each side, as the edge finder drags a thrown hook (`docs/thrown-hook.md`, "The edge finder"), and takes the first lip within the placing reach, from 0.5 m below the feet to 0.5 m or the catch height above them, whichever is higher, so the top of a railing, parapet or sill the unit stands behind counts. A top under the feet whose host is no edge's, such as a vehicle's bed, gives no lip. The rope faces the way that walk went. Without an edge the server refuses with `noEdge`, and the item stays.

With an edge, the server takes the item from the unit itself (`removeMagazineGlobal`, and `removeItem` for a hidden class) and lays the rope from the lip by the same trace as a thrown one's (`agh_fnc_layFromLip`, `agh_fnc_layAdvance`; `docs/thrown-hook.md`, "The queue"): straight down the drop to the first thing a player can stand on, where it ends (ROPE-10). The trace looks at what lies out over the drop, as far as the rope is long or to just short of what rises above the lip, and the taut rope ends at the foot of the first drop after which it runs no steeper than a climbed part for 0.6 m; over a sill or a slanted rock it goes on. So the rope is up some frames after the placement is granted. A throwable leaves the server's own copy of another machine's inventory a few frames later, so until the server sees it gone it takes no other placement of that unit (`agh_placing` on the unit, 60 s at most), and a request sent meanwhile is dropped: one hook pays for one rope (AUTH-01). The server then creates the anchor `agh_anchor` on the lip and writes the rope's state on it, the same for every rope:

| Variable on the anchor (public) | Value |
|---|---|
| `agh_holder` | `objNull` |
| `agh_length` | the setting the item names |
| `agh_bottomASL` | the rope's last corner |
| `agh_caught` | whether the hook holds on an edge; a placed hook always does |
| `agh_corners` | the points the rope runs through, ASL, from the hook to its end |
| `agh_spare` | the length left over, which lies as a coil at the end |
| `agh_parts` | each part that can be climbed: its top, its bottom and its facing (CLB-13) |
| `agh_holderPart` | the index of the part the holder is on, `-1` with no holder |
| `agh_rope_hangs` | whether the rope ends in the air |
| `agh_item` | the item class |
| `agh_source` | `placed`; `thrown` and `gun` for the rope of a hook thrown or fired (`docs/thrown-hook.md`, `docs/grapple-gun.md`) |
| `agh_facing` | the way out over the first drop, 0 to 360 |

The server plays `agh_snd_cling` once at the anchor (PR-05 step 4). The count `agh_ropeCount` (public) goes up when the server takes a hook to leave a rope, before the rope is laid, and down again if the hook is lost while it falls (CFG-03). The server queues the rope's one join entry, `agh_fnc_clRopeAppeared [anchor]`, tied to the anchor, to every machine. A machine with a player lists and draws the rope once its state has arrived, one rope a frame so that the many entries of a player who joins do not hold up one frame, and raises `agh_ropeUp [anchor]`; a player who joins later gets the same entry, once, before their own scripts run, and an anchor that is gone sends nothing.

## How the rope is drawn

No machine shares a rope object: every machine with a player draws each rope it lists itself, from the rope's state, so the rope lies in the same place on every machine, a late joiner's included (ROPE-01, MP-01, C4). A dedicated server and a headless client draw nothing.

- **The rope as laid.** `[anchor] call agh_fnc_layPose` works it out once on each machine from the state alone: the points from the hook's eye through the corners, 2 cm off the face or floor it lies on, at points at most 0.3 m apart; the coil of the length left over at its end, a spiral tilted to the surface there; and the bare hook, over the lip with its prongs over the edge where it holds on one (`agh_fnc_lipHook`: tipped 11 degrees out, its crown on the lip, its eye 0.38 m down its shank), and flat on the surface where it lies with none.
- **The pose.** `[anchor, hip] call agh_fnc_ropePose` gives the points the rope runs through, ASL, through the hip given, an ASL point or `[]` for none; the hip left out, through the hip that machine sees, as the contract has it (`spec/07-tech-stack.md`, section 6.5; finding M06-003). With somebody on it, the part they are on runs over what it lies over above their hip, straight to the hip, and hangs down from there to the part's bottom, or for the rest of its length where it ends in the air (`agh_fnc_ropeHeld`). The parts above and below lie as they lay (ROPE-01). The pose depends on the state and the hip alone; on the server, with the hip of `agh_fnc_ropeHands`, it is the server's rope that MP-01 measures every machine against.
- **The hip.** `agh_fnc_ropeHands [anchor]` is where this machine draws the rope through its holder: 1 m straight above the holder as this machine draws them (`getPosASLVisual`), where every pose on a rope has the hip the rope is tied to, whichever way the holder faces, or `[]` when nobody holds it.
- **The objects.** An object costs the same whatever its length, so the rope is drawn in as few as it can be: `agh_fnc_ropePieces` gives each straight between two corners pieces of 9, 3, 0.9 or 0.3 m, the longest that fit, and the last one ends on the corner and lies back over the one before it. A ready-made piece of the coil runs through 30 of its points, 9 m of rope, and starts at the rope's end; what is left of the coil is 0.3 m pieces. A rope of 100 m that hangs straight is 14 to 18 objects. The pieces are models of the mod's own that look as the game's rope segment does, on its own textures (`docs/assets.md`, "The rope's pieces"). `agh_fnc_ropeObject` makes one, with `createSimpleObject` on that machine alone.
- **While it is held.** A simple object is never moved once it is laid: the engine looks through every simple object in a square of the map each time one there is moved or deleted. So the objects of the part the holder is on are hidden, and the mod's `agh_rope_*` classes of the same pieces, made from the game's `RopeSegment` with `createVehicleLocal` and their simulation off, stand in for them: they move at no such cost. They go when the holder leaves the rope, and the objects at rest show again (`tests/backend/perf/PERF-05-a-climb-among-twenty-ropes-costs-no-more-than-the-held-rope.sqf`; `docs/milestones/m06.md`, "Why a climb among many ropes stalled the frame"). The pieces of one straight share one turn about the rope (`agh_fnc_pieceTurn`), the least from how they lay, so the braid does not spin as the climber moves.
- **What it looks like, and from how far.** Each piece is at its model's own size at every distance, so the rope is as thick as the game's own rope wherever it is seen from (ROPE-05). The engine stops drawing an object by how small its bounds show on screen, a feature or not, and every piece has the same bounds, 9 m across, so a rope is never seen with gaps: in the clear air of the empty map every piece still showed at 400 m, one pixel wide. Each is made a feature with `setFeatureType 1`, and each object the engine refuses as a feature counts in `agh_rope_nearOnly`.
- **What a ray makes of it.** A ray meets a straight piece as it meets the game's own rope, so every look for a surface passes over what is only drawn, by one rule: `AGH_IS_ROPE` for a piece of any rope and `AGH_IS_DRAWN` for that or a bare hook (`addons/main/script_macros.hpp`), by the models' names in `agh_rope_models` and `agh_drawn_models`. A piece added to `agh_rope_pieces` is known to all of them.
- **The rest.** The bare hook is a local simple object of `data/hook_bare_fly.p3d` (`docs/assets.md`). The points drawn are in the anchor's local variable `agh_ropeDrawn`. The rope of a hook thrown or fired shows on each machine once the hook in flight that machine draws has come in (`docs/thrown-hook.md`, "The loose rope").
- **When it is drawn.** The join entry draws the rope as it lists it. A rope nobody is on is drawn once and costs no script after that (PERF-01). While some listed rope is held, one `EachFrame` handler on the machine draws each held rope again once its hip has moved 2 cm, in any frame within 50 m of the player's view (`AGH_ROPE_NEAR`) and at most 20 times a second further off (PERF-02); the rope this machine's own climber is on is drawn by their hold instead, once it has placed them; it goes once no listed rope is held, and the rope a holder left lies again as it was laid. `agh_holderChanged` starts and ends it, and looks again a second later, in case the holder's public variable arrives after the event. `agh_ropeDown` deletes what the machine drew, and that of any rope whose anchor is gone.

## Getting on, climbing and letting go

`agh_fnc_getOn` sends `agh_fnc_srvGetOn [unit, anchor]`, and nothing while the unit is on a rope. In one unscheduled step the server checks the anchor is a rope still up, the unit is alive and awake (`lifeState` `HEALTHY` or `INJURED`), frees a rope it still has the unit on (MP-02, `docs/multiplayer.md`, "Every way off a rope"), and checks a part of the rope is in reach (else `outOfReach`), and the rope is free, a null or dead holder counting as free (else `taken`). It picks the part the unit faces (`agh_fnc_ropeWayOn`; `docs/climbing.md`, "The parts of a rope"). It then writes `agh_holderPart` and `agh_holder` on the anchor and `agh_onRope` on the unit (both public), raises `agh_holderChanged [anchor, unit]` on every machine with a player, and answers the unit's machine. While the rope is held, the server checks the holder twice a second and frees the rope once the holder is gone, dead, down or in a vehicle.

Only on the answer does the unit's machine move the unit (AUTH-06): it hangs the unit on the rope as a weight and runs its swing, its climbing and its keys, as `docs/climbing.md` says. The unit's machine tells the server the height of the hip on the rope, `agh_fnc_srvHeight`, at most four times a second and on each change of climb state.

The hold ends:

- **Let go**, `agh_fnc_letGo [unit]`, by the key or the scroll menu: at once, with the swing's velocity, mid-swing included; the engine's fall and fall damage act. The machine sends `agh_fnc_srvLeave [unit, "letGo"]` and the server frees the rope.
- **Climb over**, at the top of any part or onto a top beside the rope: the server frees the rope when it grants it (`docs/climbing.md`).
- **On the ground**: climbing down or sliding down a rope that reaches the ground ends the climb there, standing; `srvLeave` with `ground`. The frame that reaches the bottom puts the climber on it before the hold ends, so a long frame, which carries the step past where the last frame left them, never ends the hold with the climber in the air (`backend/climb/PR-07-ground-in-a-long-frame`).
- **Down**: the first frame the unit is dead or not awake, it is let go of so the engine takes the body; `srvLeave` with `down`.
- **The rope comes down** while held, removed by Zeus or broken, since nobody retrieves a held rope: the server sends `agh_fnc_clRelease [unit]` and the unit falls as if it let go (`docs/multiplayer.md`, "A broken rope"). A broken rope leaves its hook at its hook's place, and a hook that lay with no edge stays where it lay (ROPE-07).
- **The player leaves or crashes**: the server frees the rope once it learns of it (`docs/multiplayer.md`, "Disconnect").

Freeing the rope writes `agh_holder` and `agh_onRope` to `objNull` and raises `agh_holderChanged [anchor, objNull]`.

## Retrieving

`agh_fnc_retrieve` sends `agh_fnc_srvRetrieve [unit, anchor]`. The server checks reach, 2.0 m from any point of the rope (`outOfReach`), and that the rope is free (`taken`), then takes the rope down: it lowers `agh_ropeCount`, removes the join entry, raises `agh_ropeDown [anchor, "retrieved"]` on every machine with a player, and deletes the anchor 2 s later, once the event has gone out. The server puts the item into the first of the unit's uniform, vest and backpack that has room for it, by its own copy of them, and else lays it at the unit's feet in a ground weapon holder, one path for every item. So it is never lost, also where the player's inventory fills up in the same moment. A hook thrown or placed comes back as the hook, to throw or place again, and the gun's as its round, which the gun loads (US-078).

## Requests and refusals

How the server's authority, the claim, join in progress, disconnect and respawn work for a squad on one rope is in `docs/multiplayer.md`.

Every server function above runs the request checks first (AUTH-02, AUTH-03): the arguments have the right count and types, the first is a unit, and in multiplayer the unit is local to the machine that sent the request. A headless client's request arrives with no sender and fails them, and the mod's client functions send nothing from a machine without a player. A request that fails, or names something that is not a rope, is dropped with no answer and one log line, `AGH|refused|<function>|<sender>`. A refusal for a rule answers the unit's machine, which raises `agh_refused [unit, reason]` and shows the reason's hint (FB-03). The server's answers and the join entry are whitelisted for clients, and a client function runs only when the server sent it (AUTH-07). On a player-hosted server the host's own request is accepted for the host's unit; M16 brings that setup (`plan/milestones/m16.md`).

## Not built yet

- A rope that sways or swings below the climber's hip is deferred (DEF-03).
- On `Land_Cargo_HQ_V1_F` and `Land_Cargo_Tower_V1_F` a few placements behind a railing find no lip within the placing reach. On the backend test's placements each kind still finds at least 85%, the bar of ROPE-03 by the user's choice of 2026-12-09, so no change of the scan is planned for them (`docs/milestones/m01.md`, "The user's answer to SPK-03"). Every item is switched on and there is no rope limit until M08.
