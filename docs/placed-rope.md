---
type: Documentation
title: The placed rope
description: "How a placed hook puts a rope up, how every machine draws it, how a player gets on, climbs, lets go and retrieves it, what the server checks, which state and events show it, the rope that lies over things, and what is not built yet."
---

# The placed rope

M00 builds the placed hook and the rope it leaves, through PR-05, PR-06, PR-07, PR-09 and PR-10 of `spec/03-processes.md`, under the server's authority. The rope, its state, who is on it, climbing it and taking it down, read the same on every machine, and every machine with a player draws the rope alike (MP-01, C4).

## The items and the actions

`agh_placed_short` and `agh_placed_long` are CBA miscellaneous items (`CBA_MiscItem`) with masses 35 and 66, the hook's model, `data/hook.p3d`, and pictures of their own, `data/ui/gear_placed_short_ca.paa` and `gear_placed_long_ca.paa` (`docs/assets.md`), and the version of the rope they leave in their config entry `agh_version` (`short`, `long`). The rope's length is the setting `agh_ropeLengthShort` (15 m) or `agh_ropeLengthLong` (30 m).

Each machine with a player adds the interaction-menu actions to its player's unit, and again to each new unit it controls, a respawned unit included, and again within a second when a mission removes them (C6, `docs/multiplayer.md`, "Actions"). The engine hands a respawned unit the variables of the unit that died, so the machine marks a unit that has the actions with the unit itself, sets a new unit's climb state to `OFF` unless it holds that unit on a rope, and the server clears the `agh_onRope` a respawned unit comes with (`EntityRespawned`):

| Action | Offered while | Calls |
|---|---|---|
| Place hook (15 m), Place hook (30 m) | the unit is off any rope and carries that placed hook | `agh_fnc_placeHook [unit, itemClass]` |
| Get on rope | the unit is off any rope and a rope is in reach, held or free (the server refuses a held one with `taken`) | `agh_fnc_getOn [unit, anchor]` |
| Retrieve rope | the unit is off any rope and a rope is in reach, held or free | `agh_fnc_retrieve [unit, anchor]` |
| Let go of the rope | the unit is on a rope | `agh_fnc_letGo [unit]`, as the let go key |

These are the game's scroll-menu actions (CTL-02); every action of the mod is in the scroll menu, and the actions of a player on a rope are in `docs/climbing.md`. A rope is in reach when the unit stands within 2.0 m of the nearest point of the rope's line, or on the top within 1.5 m of the anchor (`spec/04-functional-requirements.md`, section 1). The menu works the rope in reach out at most five times a second, from the ropes the machine has listed.

The keys are CBA keybinds under the mod name `Grappling hooks`, listed with their defaults in `docs/climbing.md`. A key acts only while the player is on a rope; otherwise it passes through to the game.

## Placing

`agh_fnc_placeHook` sends `agh_fnc_srvPlace [unit, itemClass]` to the server. After the request checks, the server checks that the item is a placed hook the unit carries, that the unit is alive and on no rope, and looks for an edge in front of the unit's feet with the placement scan, `agh_fnc_findEdgeTop` (PLC-01): it walks from the top under the feet, up to 1.5 m, the way the unit faces and 30° and 60° to each side, as the edge finder drags a thrown hook (`docs/thrown-hook.md`, "The edge finder"), and takes the first lip within the placing reach, from 0.5 m below the feet to 0.5 m or the catch height above them, whichever is higher, so the top of a railing, parapet or sill the unit stands behind counts. A top under the feet whose host is no edge's, such as a vehicle's bed, gives no lip. The rope faces the way that walk went. Without an edge the server refuses with `noEdge`, and the item stays.

With an edge, the server takes the item (the unit's machine removes it on the server's word), creates the anchor `agh_anchor` on the lip and writes the rope's state on it:

| Variable on the anchor (public) | Value |
|---|---|
| `agh_holder` | `objNull` |
| `agh_length` | the setting of the item's version |
| `agh_bottomASL` | where the rope ends: the ground below the rope's line, the lowest surface the line meets within its length, through any ledge, balcony or lower roof below the lip (ROPE-01), else the line's top less the length |
| `agh_item` | the item class |
| `agh_source` | `placed`; `thrown` and `gun` for the rope of a hook thrown or fired (`docs/thrown-hook.md`, `docs/grapple-gun.md`) |
| `agh_facing` | the direction out over the drop, the direction the scan found the lip in, 0 to 360 |

The rope's line runs straight down from 0.4 m out from the lip, in the facing direction, to the bottom. The server plays the catch sound `agh_snd_catch` once at the anchor (PR-05 step 4, `docs/thrown-hook.md`). The server raises `agh_ropeCount` by one (public) and queues the rope's one join entry, `agh_fnc_clRopeAppeared [anchor]`, tied to the anchor, to every machine. A machine with a player lists the rope once its state has arrived and raises `agh_ropeUp [anchor]`; a player who joins later gets the same entry, once, before their own scripts run, and an anchor that is gone sends nothing.

## How the rope is drawn

No machine shares a rope object: every machine with a player draws each rope it lists itself, from the rope's state, so the rope lies in the same place on every machine, a late joiner's included (ROPE-01, MP-01, C4). A dedicated server and a headless client draw nothing.

- **The pose.** `[anchor, hip] call agh_fnc_ropePose` gives the points the rope runs through, ASL, through the hip given, an ASL point or `[]` for none; `[anchor] call agh_fnc_ropePose`, the hip left out, poses it through the hip that machine sees, `[anchor] call agh_fnc_ropeHands`, as the contract has it (`spec/07-tech-stack.md`, section 6.5; finding M06-003): from the top of the rope's line straight down to its bottom, in pieces of at most 0.3 m; when someone holds it, from the top to the holder's hip and from the hip straight down, along the ground to the bottom where it reaches the ground; and, for a rope that reaches its bottom, the length left over as a flat coil there, a spiral from the bottom outward on the facing side, 4.5 cm further out each turn. A rope that ends above the ground hangs its whole length, from the hip when held. The coil's points (`agh_fnc_ropeCoil`) are computed once per rope on each machine. The pose depends on the state and the hip alone; on the server, with the hip of `[anchor] call agh_fnc_ropeHands`, it is the server's rope that MP-01 measures every machine against.
- **The hip.** `agh_fnc_ropeHands [anchor]` is where this machine draws the rope through its holder: 1 m straight above the holder as this machine draws them (`getPosASLVisual`), where every pose on a rope has the hip the rope is tied to, whichever way the holder faces, or `[]` when nobody holds it.
- **The objects.** Each point to the next is one local simple object of the game's own rope segment model, `\A3\Data_F\proxies\Rope\rope.p3d` (0.3 m along its model z axis from its origin), made with `createSimpleObject` on that machine alone by `agh_fnc_ropeObject`: at most 100 for the 30 m rope. A simple object is never moved once it is laid. The engine looks through every simple object in a square of the map each time one there is moved, up to 7 ms a move among 20 ropes at one lip, so while a rope is held the objects of its hanging part are hidden and the game's own `RopeSegment` of the same model, made with `createVehicleLocal` and its simulation off (`[pos, true] call agh_fnc_ropeObject`), stands in for them: it moves at no measurable cost. They go when the holder leaves the rope, and the objects at rest show again (`tests/backend/perf/PERF-05-a-climb-among-twenty-ropes-costs-no-more-than-the-held-rope.sqf`; `docs/milestones/m06.md`, "Why a climb among many ropes stalled the frame"). Each is drawn at the model's own size at every distance, so the rope is as thick as the game's own rope wherever it is seen from (ROPE-05). Each is made a feature with `setFeatureType 1`, and each object the engine refuses as a feature counts in `agh_rope_nearOnly`. The engine stops drawing an object by how small it shows on screen, a feature or not: a segment, 0.3 m across, comes into view about 20 m away, a bit farther in a zoomed view (the user's look of 2026-12-15), and from farther away the rope is not seen, which the user accepts (`plan/milestones/m05.md`, "G7 results"). Every rope has the bare hook on its lip as well, a local simple object of `data/hook_bare_fly.p3d` (`docs/assets.md`), with its prongs over the edge, tipped 11° out from straight down, where `[anchor] call agh_fnc_lipHook` puts it: its crown on the lip 0.06 m out from the anchor, and its eye 0.38 m down its shank. The rope's hanging part starts at that eye and goes on down the face from it (ROPE-05); the line's top 0.4 m out from the lip is what the server measures the rope's bottom from, and the drawn rope's length is measured from it too, the hook taking the drop from the top to its eye: a rope that ends above the ground hangs to its bottom, `agh_bottomASL`, with no coil, and one that reaches the ground lays the coil its length leaves there (ROPE-01, `agh_fnc_ropeParts`). The coil's objects are laid the first time the coil reaches them and shown as far as it reaches; the hanging part's objects are put where the pose says. The points drawn are in the anchor's local variable `agh_ropeDrawn`. The rope of a hook thrown or fired shows on each machine once the hook in flight that machine draws has come in (`docs/thrown-hook.md`, "The loose rope").
- **When it is drawn.** The join entry draws the rope as it lists it. A rope nobody is on is drawn once and costs no script after that (PERF-01). While some listed rope is held, one `EachFrame` handler on the machine draws each held rope again once its hip has moved 2 cm, in any frame within 50 m of the player's view (`AGH_ROPE_NEAR`) and at most 20 times a second further off (PERF-02); the rope this machine's own climber is on is drawn by their hold instead, once it has placed them; it goes once no listed rope is held, and the rope a holder left is drawn straight again. `agh_holderChanged` starts and ends it, and looks again a second later, in case the holder's public variable arrives after the event. `agh_ropeDown` deletes what the machine drew, and that of any rope whose anchor is gone.

## A rope that lies over things

With the server variable `agh_lay_live` on, which is false in every build until the climb by parts is in (`plan/milestones/m14.md`, "The order of the build"), every rope is a laid rope (ROPE-10). What this page says of a rope then holds but for this:

- **A placed rope** starts at the lip the placement scan found and is laid by the same trace as a thrown one (`agh_fnc_layFromLip`, `agh_fnc_layAdvance`): straight out over the drop, 3 m or to just short of what rises above the lip, then down onto what is under it, to the foot of its last drop. It goes through the server's queue, so it is up some frames after the placement is granted, and plays `agh_snd_cling`.
- **The count** `agh_ropeCount` goes up when the server takes a hook to leave a rope, before the rope is laid, and down again if the hook is lost while it falls (CFG-03).
- **The state** on the anchor is the table above with `agh_caught`, `agh_corners`, `agh_spare`, `agh_parts` and `agh_holderPart` (`spec/07-tech-stack.md`, section 6.4). `agh_bottomASL` is the last corner and `agh_facing` the way out over the first drop. One join entry a rope, as above.
- **The pose** (`agh_fnc_layPose`) is worked out once on each machine from that state alone: the rope through its corners, 2 cm off the face or floor it lies on, a coil of what is left over at its end, tilted to the surface there, and the hook, over the lip where it holds on an edge and flat on the surface where it lies with none. `agh_fnc_layDraw` draws it once and nothing runs for it after that. It is at most one object longer for each straight between two corners (PERF-01).
- **Retrieving** works within 2.0 m of any point of it, the coil included (RET-01). It gives back the item; one that does not fit lies at the player's feet as a missed hook does.
- **Broken**, it leaves its hook at its hook's place, and a hook that lay with no edge stays where it lay (ROPE-07).
- **Getting on** is not offered, and the server refuses it with `outOfReach`, until the climb by parts is built.

## Getting on, climbing and letting go

`agh_fnc_getOn` sends `agh_fnc_srvGetOn [unit, anchor]`, and nothing while the unit is on a rope. In one unscheduled step the server checks the anchor is a rope still up, the unit is alive and awake (`lifeState` `HEALTHY` or `INJURED`), frees a rope it still has the unit on (MP-02, `docs/multiplayer.md`, "Every way off a rope"), and checks the unit is in reach (else `outOfReach`), and the rope is free, a null or dead holder counting as free (else `taken`). It then writes `agh_holder` on the anchor and `agh_onRope` on the unit (both public), raises `agh_holderChanged [anchor, unit]` on every machine with a player, and answers the unit's machine. While the rope is held, the server checks the holder twice a second and frees the rope once the holder is gone, dead, down or in a vehicle.

Only on the answer does the unit's machine move the unit (AUTH-06): it hangs the unit on the rope as a weight and runs its swing, its climbing and its keys, as `docs/climbing.md` says. The unit's machine tells the server the height of the hip on the rope, `agh_fnc_srvHeight`, at most four times a second and on each change of climb state.

The hold ends:

- **Let go**, `agh_fnc_letGo [unit]`, by the key or the scroll menu: at once, with the swing's velocity, mid-swing included; the engine's fall and fall damage act. The machine sends `agh_fnc_srvLeave [unit, "letGo"]` and the server frees the rope.
- **Climb over**, at the top or onto a top beside the rope: the server frees the rope when it grants it (`docs/climbing.md`).
- **On the ground**: climbing down or sliding down a rope that reaches the ground ends the climb there, standing; `srvLeave` with `ground`. The frame that reaches the bottom puts the climber on it before the hold ends, so a long frame, which carries the step past where the last frame left them, never ends the hold with the climber in the air (`backend/climb/PR-07-ground-in-a-long-frame`).
- **Down**: the first frame the unit is dead or not awake, it is let go of so the engine takes the body; `srvLeave` with `down`.
- **The rope comes down** while held, removed by Zeus or broken, since nobody retrieves a held rope: the server sends `agh_fnc_clRelease [unit]` and the unit falls as if it let go (`docs/multiplayer.md`, "A broken rope").
- **The player leaves or crashes**: the server frees the rope once it learns of it (`docs/multiplayer.md`, "Disconnect").

Freeing the rope writes `agh_holder` and `agh_onRope` to `objNull` and raises `agh_holderChanged [anchor, objNull]`.

## Retrieving

`agh_fnc_retrieve` sends `agh_fnc_srvRetrieve [unit, anchor]`. The server checks reach (`outOfReach`) and that the rope is free (`taken`), then takes the rope down: it lowers `agh_ropeCount`, removes the join entry, raises `agh_ropeDown [anchor, "retrieved"]` on every machine with a player, and deletes the anchor 2 s later, once the event has gone out. The item goes to the unit's inventory if it fits, through the unit's machine; else the server lays it at the unit's feet in a ground weapon holder. A placed hook goes as an item, a thrown hook as a magazine, which is thrown again, and the gun hook the grapple gun put up as a magazine, which the gun loads (US-078).

## Requests and refusals

How the server's authority, the claim, join in progress, disconnect and respawn work for a squad on one rope is in `docs/multiplayer.md`.

Every server function above runs the request checks first (AUTH-02, AUTH-03): the arguments have the right count and types, the first is a unit, and in multiplayer the unit is local to the machine that sent the request. A headless client's request arrives with no sender and fails them, and the mod's client functions send nothing from a machine without a player. A request that fails, or names something that is not a rope, is dropped with no answer and one log line, `AGH|refused|<function>|<sender>`. A refusal for a rule answers the unit's machine, which raises `agh_refused [unit, reason]` and shows the reason's hint (FB-03). The server's answers and the join entry are whitelisted for clients, and a client function runs only when the server sent it (AUTH-07). On a player-hosted server the host's own request is accepted for the host's unit; M16 brings that setup (`plan/milestones/m16.md`).

## Not built yet

- With `agh_lay_live` off, the rope runs straight down through anything that sticks out below the lip. A laid rope cannot be climbed (`plan/milestones/m14.md`). A rope that sways or swings below the climber's hip is deferred (DEF-03).
- On `Land_Cargo_HQ_V1_F` and `Land_Cargo_Tower_V1_F` a few placements behind a railing find no lip within the placing reach. On the backend test's placements each kind still finds at least 85%, the bar of ROPE-03 by the user's choice of 2026-12-09, so no change of the scan is planned for them (`docs/milestones/m01.md`, "The user's answer to SPK-03"). Every item is switched on and there is no rope limit until M08.
