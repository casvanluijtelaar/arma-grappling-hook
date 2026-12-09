---
type: Documentation
title: The thrown hook
description: "How a thrown hook is found in flight on the thrower's machine, how its first contact reaches the server, how the server decides catch or miss with the edge finder, what a catch and a miss leave, which state, events and sounds show it, and what is not built yet."
---

# The thrown hook

A player throws a grappling hook as any throwable. The thrower's machine follows it to its first contact and reports that contact to the server, and the server alone decides whether it caught (PR-01, PR-04; `spec/07-tech-stack.md`, P1 and C8). A catch hangs a rope from the lip toward the thrower, drawn as the placed rope is (`docs/placed-rope.md`). A miss leaves the hook on the ground in a holder that falls, for any player to take.

## The items

| Class | What it is |
|---|---|
| `agh_hook_short`, `agh_hook_long` | Magazines of the game's `Throw` weapon, children of the vanilla hand grenade, with masses 35 and 66 and the version of their rope in the config entry `agh_version` (`short`, `long`). Display names "Grappling hook (15 m)" and "Grappling hook (30 m)". A vanilla stand-in picture (the hand grenade's) and model, a coil of rope (`Rope_01_F`), which is what a missed hook shows on the ground, until M05. |
| `agh_muzzle_hook_short`, `agh_muzzle_hook_long` | The muzzles of `Throw` that throw them, so the game's own throwable selection picks them. |
| `agh_ammo_hook` | The hook in flight: an impact projectile of the 40mm grenade family (`shotShell`) with no damage, no explosion, no air friction, armed from the hand (`fuseDistance` 0) and a life of 60 s. It shows the hand grenade's thrown model. |
| `agh_hook_holder` | A missed hook: a child of the game's falling ground holder `WeaponHolderSimulated`, made by the server. |
| `agh_snd_catch`, `agh_snd_miss` | `CfgSounds` entries with vanilla files: a hand grenade dropping on metal for a catch, a hit on soft ground at a lower pitch for a miss, each heard to 50 m. |

## Finding the throw

`addons/throw` adds CBA's fired handler (`Extended_FiredBIS_EventHandlers`) to every man, on every machine. For a shot of `agh_ammo_hook`:

- **The server** notes each throw it sees: the time, where it has the thrower and the item, in the thrower's server-local variable `agh_throw_seen`, kept for 60 s. It notes a throw whether or not its fired event carries the hook: for a remote thrower whose hook touches within a frame or two of leaving the hand, a dedicated server's event has no projectile (finding M01-006). A landing report counts only for one of these throws (below).
- **The thrower's machine**, where the unit is local, records the item and where the hook left the hand on the projectile, and sets the hook's speed from the reach settings (`agh_fnc_throwSpeed`, THR-01): with `g` = 9.81 and the throw's elevation `θ`, `v² = g × agh_throwReachHorizontal` up to 45°, `v² = 2g × agh_throwReachVertical` straight up, and in between `v²` runs from the one to the other as `sin²θ` runs from 1/2 to 1. With no air friction a throw at 45° over flat ground lands the horizontal reach away, and one straight up rises the vertical reach above the hand. The magazines' `initSpeed`, 12.13 m/s, is that speed with the default 15 m, so every other machine draws a default throw where it flies.
- It then follows the hook with the projectile's own events. Its first `HitPart` is the contact: the point (ASL), the surface normal and the object hit, none for terrain. A hook that glances off the ground without a `HitPart` (`Deflected`) touched the ground there, with the terrain's normal; one that goes without touching anything (`Deleted`) lands where it was last. The first of these sends `[unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival]`, the arrival being the hook's velocity there, to `agh_fnc_srvLanding` on the server, once, and removes the hook in flight in the next frame (`agh_fnc_hookContact`).

Only the thrower's machine reports, as only it sees a hook hit a building (`research/tests/hook-projectile`).

## The server's decision

`agh_fnc_srvLanding` runs the request checks every server function runs (unit, sender, argument count and types; `docs/placed-rope.md`). It then drops, with one `AGH|refused|agh_fnc_srvLanding|<sender>` line and no decision, a report whose item is not a thrown hook or whose origin, touched point or normal is not three finite numbers. It then ties the report to its throw: the oldest throw of that item by that unit noted in the last 60 s, which the report takes off the list, so it answers that throw and no other report can. A report with no such throw waits up to 2 s for one, as the throw's own message may still be on its way, and is then dropped with the same line: a forged report, a repeated one, or one naming an item that was not thrown leaves neither a rope nor a missed hook. A report tied to a throw is decided by `agh_fnc_landingDecide`, in the order of PR-04:

1. **Switched on.** Every item is on until M08.
2. **Reach.** The origin is within 5 m of where the server has the thrower now, or of where it had them at the throw the report answers, since a player moves on while the hook flies. The touched point is within the rope's length of the origin, 15 m or 30 m by the settings `agh_ropeLengthShort` and `agh_ropeLengthLong`, in a straight line. Reason `outOfReach`.
3. **Edge.** The server's own edge check, `agh_fnc_findEdge` (below), at the touched point, finds a lip, and the lip is within the rope's length of the origin. Reasons `noEdge`, and `outOfReach` for a lip beyond reach.
4. **Rope limit.** There is no limit until M08.

A **catch** puts the rope up from the lip with `agh_fnc_ropeCreate`, facing out over the drop toward the rope's side, with source `thrown`, the thrown item and its length, so the rope hangs and is drawn on every machine with a player as `docs/placed-rope.md` describes, its spare length coiled on the ground out from the face, toward the thrower. The rope count goes up by one, and the server plays `agh_snd_catch` once at the anchor.

A **miss** plays `agh_snd_miss` once at the touched point and makes an `agh_hook_holder` with the item 0.15 m out from the touched surface (`agh_fnc_missedHook`). The engine lets it fall and it lies where it comes to rest, the same on every machine and for a player who joins later. Any player takes the hook back with the game's "Take", in the scroll menu or the inventory; an emptied holder goes. Nothing else removes it.

Either way the server raises `agh_decided`, `[unit, itemClass, "catch" | "miss", reason]`, the reason `""` on a catch. Each sound is played with one `playSound3D` from the server, which reaches every machine, and raises `agh_soundPlayed`, `[soundClass, positionASL]`, on the server. A placed hook's catch sound is played the same way.

## The edge finder

`agh_fnc_findEdge` is the landing decision of ROPE-03, moved into the mod from SPK-03 (`docs/milestones/m01.md`). Every ray is on the geometry LOD, with the view geometry where a model has none, and skips the thrower (`agh_fnc_edgeRay`). It reads the edge settings `agh_edgeTopNormal` (0.8), `agh_edgeTopDepth` (0.15 m), `agh_edgeDrop` (1.5 m), `agh_edgeCatchHeight` (1.0 m) and `agh_edgeCatchDepth` (3.0 m).

1. It finds the touched surface again with a ray along the hook's arrival, 0.25 m either side of the touched point (along the normal, into the surface, for a report without a usable arrival): of the surfaces on that ray that face the arrival, the one nearest the touched point. A hook that comes in low over a parapet or a railing and lands just behind it has that parapet on the ray, which may begin beyond it or inside it, so the ray is cast again from 0.05 m past each surface it meets. It checks the surface's host (`agh_fnc_isEdgeHost`): terrain or a static object, not a vehicle, person or animal, not a weapon holder, and not a tree, bush or fence by the map's type or the class and model path.
2. **On a top**, as level as the top normal, it drags the hook back toward the origin across it in 0.1 m steps, up to the catch depth (`agh_fnc_edgeWalk`). The hook lies on all of that top, so the level top behind it, up to the top depth, counts toward the floor a railing, parapet or sill needs (step 5): a hook that lands 0.1 m behind a parapet lies on the floor behind it. Each probe starts the catch height above the surface and reaches the drop below it, so the hook goes up and over what rises in its way and down any step. A railing or parapet thinner than a step is found by a ray along the walk at the hook's height, from each probe to the next, where the surface seems to fall away and where it goes on level, as it does when the probes either side of a parapet find the floor behind it and a ledge in front; the hook is dragged up onto its top where that top is level. Where the walk has gone the catch depth across the floor without a lip, it looks on to twice the catch depth, and there takes only the top of a railing, parapet or sill, more than 0.3 m and no more than the catch height above where the hook lay; it stops where the floor falls away first. So that the look costs little on the open floors where most such walks end, two level rays along the walk, 0.35 m and 0.9 m above the floor, find what rises from it; rays down every 0.3 m confirm the floor runs level up to it, and the walk goes on from 0.25 m before it. So a hook pulled at a slant across a railed platform, such as those of `Land_Cargo_Tower_V1_F`, meets the railing further than the catch depth along the pull.
3. **On a face**, a surface steeper than the top normal that faces at most 30° below level, it looks up the face to where it ends, up to the catch height, and the hook goes over it onto the first surface 0.05 m, 0.4 m or 1 m behind where it ended, from where it is dragged back out, past the face and on down a top that rounds over, up to 1.7 m beyond the face. A face that faces down leans out as it rises, and the look up it follows it out by the face's lean, so the rim of `Land_Cargo_HQ_V1_F`, which faces 15° down, is a face whose end is found. The rope's side is then out from the face. A surface that faces further down is an underside, with no edge.
4. **The surface ends** where nothing lies within the drop below, or where it falls more than 0.3 m in a step.
5. **There the lip is judged** (`agh_fnc_edgeJudge`): a level top the top depth deep behind it; or a level floor that deep within 0.6 m behind it that the hook crossed (a railing, a parapet, a sill); or a top that rounds over to the lip, a level top that deep within 1.2 m behind it, found by rays down every 0.1 m back from the lip, the surface rising to it with no gap and nowhere more than 0.3 m in a step, no higher than the catch height above the lip; the host; the drop, measured down the face; and nothing in front of the lip 0.12 m above it, out to 1 m. The drop is followed down from 0.05 m out from the lip with a ray toward the drop below the lip: a surface it meets that is steeper than the top normal is the face leaning out, and a level ledge narrower than the top depth is part of the face, so the ray goes on down from just out from either; a level surface the top depth deep is a top within the drop, and the lip a step. So a rounded or battered rock lip, whose face leans out below it, has its drop. A lip that fails the top or the drop is a step, and the walk goes on, judging at most three.

The placement scan of a placed hook, `agh_fnc_findEdgeTop` (PLC-01), takes nothing where the top under the placer's feet has a host that is no edge's, such as a vehicle's bed. Otherwise it walks the same way from that top, up to 1.5 m, the way they face and 30° and 60° to each side, and takes the first lip within the placing reach: from 0.5 m below the feet to 0.5 m or the catch height above them, whichever is higher, so the top of a railing, parapet or sill the placer stands behind counts.

## State and events a check reads

The anchor's public state is the placed rope's, with `agh_source` `thrown` and `agh_item` the thrown magazine (`docs/placed-rope.md`). The server raises `agh_decided` and `agh_soundPlayed`. A missed hook is an `agh_hook_holder` whose `magazineCargo` is the thrown item.

## Not built yet

- Landings at rock lips whose top rounds over in rough steps, or more than 1.2 m, before the surface falls away miss, and a few on the tower platforms: above a ledge, or under leaning plates. On the backend test's landings the rock cliff decides 76.7% right, under the bar of ROPE-03, and every other kind meets it; on the acceptance checks' throws the tower platform and the rock cliff fall short of it (`docs/milestones/m01.md`, "The user's answer to SPK-03"). The finder is changed only by the options the user took on 2026-12-09.
- ACE's advanced throw and "Pick up hook" are M10; Animated Grenade Throwing's throw is M11, and its throw without the admin's entry raises nothing the server sees, so its report has no throw to answer (`plan/deferred/04-a-throw-the-server-does-not-see.md`); the item switches and the rope limit are M08; the 40mm grapple round is M07.
- The hook's own model and picture are M05.
