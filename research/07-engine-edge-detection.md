---
type: Research
title: "Engine: edge detection"
description: "Which Arma 3 commands find surfaces and with which LODs and limits, how two public mods find ledges, a proposed definition of an edge and of room to climb over, how terrain and rocks differ from buildings, and how an editor or Zeus rope can snap to an edge or warn."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: s120, resource: "https://dev.arma3.com/post/spotrep-00120", read: 2026-12-22 }
  - { id: lis, resource: "https://web.archive.org/web/20250321061948/https://community.bistudio.com/wiki/lineIntersectsSurfaces (oldid 373028)", read: 2026-10-30 }
  - { id: lio, resource: "https://web.archive.org/web/20250120090751/https://community.bistudio.com/wiki/lineIntersectsObjs (oldid 370337)", read: 2026-10-30 }
  - { id: liw, resource: "https://web.archive.org/web/20250214234322/https://community.bistudio.com/wiki/lineIntersectsWith (oldid 370336)", read: 2026-10-30 }
  - { id: intersect, resource: "https://web.archive.org/web/20250326140900/https://community.bistudio.com/wiki/intersect (oldid 369155)", read: 2026-10-30 }
  - { id: tia, resource: "https://web.archive.org/web/20250316131150/https://community.bistudio.com/wiki/terrainIntersectASL (oldid 320655)", read: 2026-10-30 }
  - { id: tiat, resource: "https://web.archive.org/web/20250326203756/https://community.bistudio.com/wiki/terrainIntersectAtASL (oldid 351605)", read: 2026-10-30 }
  - { id: gth, resource: "https://web.archive.org/web/20250316232459/https://community.bistudio.com/wiki/getTerrainHeightASL (oldid 336254)", read: 2026-10-30 }
  - { id: sn, resource: "https://web.archive.org/web/20250119061241/https://community.bistudio.com/wiki/surfaceNormal (oldid 348553)", read: 2026-10-30 }
  - { id: bbr, resource: "https://web.archive.org/web/20250326140454/https://community.bistudio.com/wiki/boundingBoxReal (oldid 351325)", read: 2026-10-30 }
  - { id: cv, resource: "https://web.archive.org/web/20250122015028/https://community.bistudio.com/wiki/checkVisibility (oldid 338833)", read: 2026-10-30 }
  - { id: lod, resource: "https://web.archive.org/web/20250214142253/https://community.bistudio.com/wiki/LOD_Resolutions (oldid 257744)", read: 2026-10-30 }
  - { id: nto, resource: "https://web.archive.org/web/20250321012743/https://community.bistudio.com/wiki/nearestTerrainObjects (oldid 369564)", read: 2026-10-30 }
  - { id: gmi, resource: "https://web.archive.org/web/20250322022247/https://community.bistudio.com/wiki/getModelInfo (oldid 352365)", read: 2026-10-30 }
  - { id: iskindof, resource: "https://web.archive.org/web/20250420185021/https://community.bistudio.com/wiki/isKindOf (oldid 341247)", read: 2026-10-30 }
  - { id: edeneh, resource: "https://web.archive.org/web/20250419154559/https://community.bistudio.com/wiki/Arma_3:_Eden_Editor_Event_Handlers (oldid 373226)", read: 2026-10-30 }
  - { id: attrs, resource: "https://web.archive.org/web/20250117224337/https://community.bistudio.com/wiki/Eden_Editor:_Configuring_Attributes (oldid 364851)", read: 2026-10-30 }
  - { id: notif, resource: "https://web.archive.org/web/20250325212225/https://community.bistudio.com/wiki/BIS_fnc_3DENNotification (oldid 352420)", read: 2026-10-30 }
  - { id: is3den, resource: "https://web.archive.org/web/20231217102627/https://community.bistudio.com/wiki/is3DEN (oldid 342123)", read: 2026-10-30 }
  - { id: add3deneh, resource: "https://web.archive.org/web/20250127205149/https://community.bistudio.com/wiki/add3DENEventHandler (oldid 364159)", read: 2026-10-30 }
  - { id: initorder, resource: "https://web.archive.org/web/20250115124132/https://community.bistudio.com/wiki/Initialisation_Order (oldid 364304)", read: 2026-10-30 }
  - { id: eh, resource: "https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)", read: 2026-10-30 }
  - { id: curator, resource: "https://web.archive.org/web/20250326210947/https://community.bistudio.com/wiki/Arma_3:_Curator (oldid 369849)", read: 2026-10-30 }
  - { id: curfeedback, resource: "https://web.archive.org/web/20250326135425/https://community.bistudio.com/wiki/BIS_fnc_showCuratorFeedbackMessage (oldid 338635)", read: 2026-10-30 }
  - { id: mps, resource: "https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)", read: 2026-10-30 }
  - { id: emr, resource: "https://github.com/SceptreOfficial/Enhanced-Movement-Rework/tree/37322a5ba7174af30d5c5b45c6d56840c146ce3e (commit 37322a5 of 2025-01-03, GPL-2.0-or-later); files addons/main/functions/fnc_canClimb.sqf, fnc_canDrop.sqf, fnc_updateWalkableSurface.sqf, XEH_preStart.sqf", read: 2026-10-30 }
  - { id: aur, resource: "https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (commit b58e701 of 2017-07-21, MIT per README)", read: 2026-10-30 }
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: stories, resource: "spec/stories/", read: 2026-10-30 }
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: t-edge, resource: "research/tests/edge-probe/README.md (run 2026-10-31, vanilla on VR, singleplayer and dedicated)", read: 2026-10-31 }
  - { id: t-eden, resource: "research/tests/eden-edge-warning/README.md (run 2026-10-31, mission-start half; manual runs 2026-11-01 in Eden and in Zeus on a dedicated server, observed by human:casvanluijtelaar)", read: 2026-11-01 }
---

# Engine: edge detection

This file answers topic 7 of the research plan for ROPE-03, PLC-01, CLB-08, CMP-03, MSN-01, MSN-02 and the stories US-023, US-025, US-027, US-037, US-039, US-040[^req][^stories].

**How the wiki was read.** The live Bohemia wiki answered with HTTP 403 (a bot check) on 2026-10-30, so every wiki page is cited by its latest Wayback Machine snapshot and the revision id printed on it. Locality flags as in `research/06-engine-multiplayer.md`[^mp06]: **GA** global argument. Community notes are `(unconfirmed)`. Code from other mods was read to learn how they work; nothing here is copied, and the probes in `research/tests/edge-probe/` are written new.

## 1. Commands that find surfaces

| Command | Since (Arma 3) | Locality | Finds | LODs | Limits stated on the wiki |
|---|---|---|---|---|---|
| `lineIntersectsSurfaces` | 1.50 (LOD args 1.52, `returnUnique` 1.70, parallel syntax 2.20) | GA | Surfaces of objects **and terrain** along a line, with position, surface normal, object, parent object, selection names (2.10) and surface material (2.10) | `LOD1` default `"VIEW"`, `LOD2` default `"FIRE"`; values `FIRE`, `VIEW`, `GEOM`, `IFIRE`, `NONE`, `PHYSX` (2.02), `ROADWAY` (2.08, "only works from the top") | Max 5000 m; no sea surface; works underwater; from below ground returns only the ground; "only a single LOD is checked… LOD2 will only be checked if LOD1 is unavailable" |
| `lineIntersectsObjs` | 1.10 (parallel syntax 2.20) | GA | Objects only, no positions | — | Flags: only static (4), only dynamic (8), nearest contact (2), first contact (16) |
| `lineIntersectsWith` | 0.50 (parallel syntax 2.20) | GA | Objects only | — | Max 1000 m; not underwater |
| `intersect` | 0.50 | GA | Named selections of one object hit in one LOD, with distance | `FIRE`, `VIEW`, `GEOM`, `IFIRE`, `PHYSX` (2.02) | AGL positions |
| `terrainIntersectASL` | 0.50 | — | Whether a line hits terrain | — | — |
| `terrainIntersectAtASL` | 1.68 | — | Where a line hits terrain | — | — |
| `getTerrainHeightASL` | 0.50 | — | Terrain height at a 2D position | — | — |
| `surfaceNormal` | 0.50 | — | Terrain normal at a 2D position | — | Z of the position ignored |
| `boundingBoxReal` | 0.50 (clip types 1.92, LOD syntax 2.14) | GA | Model-space box | `Geometry`, `FireGeometry`, `ViewGeometry`, `LandContact`, … | — |
| `checkVisibility` | 1.56 (LOD arg 1.62) | — | How visible one point is from another, 0..1 | `FIRE`, `VIEW`, `GEOM`, `IFIRE`, `PHYSX` (2.02) | — |
| `nearestTerrainObjects` | 1.54 | — | Map-placed objects of given types near a point | — | Types come from the model's `map` named property; VR has no terrain objects |
| `getModelInfo` | 1.50 | — | Model name, path, skeleton, placing point (2.08), mass (2.18) | — | — |

Sources, in order: [^lis][^lio][^liw][^intersect][^tia][^tiat][^gth][^sn][^bbr][^cv][^nto][^gmi].

Notes on the table:

- `lineIntersectsSurfaces` is the only command that returns the hit **position and normal** for both objects and terrain; for terrain the object is `objNull`[^lis]. Every edge test below is built on it `(inference)`.
- The wiki's example for glass windows and wire fences uses `"GEOM"` with `"NONE"` as the second LOD[^lis]. Since the second LOD is only used when the first is missing on a model[^lis], `["GEOM","NONE"]` means "geometry or nothing" and `["GEOM","VIEW"]` means "geometry, else view geometry" `(inference)`.
- The LOD names map to model LODs: Geometry, Geometry Phys (PhysX), Road Way, View Geometry, Fire Geometry[^lod]. `ROADWAY` is the walkable surface and is hit only from above[^lis][^lod].
- **Cost.** The wiki gives no cost per call. A community note calls `terrainIntersectASL` "CPU intensive"[^tia] `(unconfirmed)`. The 2.20 alternative syntax runs many lines "in parallel, faster than multiple calls"[^lis][^lio][^liw]. Game 2.22 removed the multithreading of `lineIntersects` and `lineIntersectsSurfaces` and kept the syntax[^s120], so no gain is counted on. Cost is measured by test `edge-probe`[^t-edge].
- Community notes: `lineIntersectsSurfaces` misses the glass roof panels of the dome buildings[^lis]; `intersect` spams the RPT for objects with no skeleton[^intersect]; `lineIntersectsObjs` sorts by model centre, not hit point[^lio]; `terrainIntersectASL`/`AtASL` report a hit whenever one end is below sea level[^tia][^tiat]. All `(unconfirmed)`.

## 2. Telling an edge from what is not an edge

### Proposed definition of an edge `(inference)`

ROPE-03 names roofs, balconies, window sills, wall tops, cliffs, and static objects with an edge; US-025 names a flat wall face, a vehicle, a tree and open ground as non-edges[^req][^stories]. The spec gives no numbers. Proposed:

An **edge** is a line where a **top** meets a **face**, such that:

1. **Top.** An upward surface: hit by a downward probe, normal `z ≥ 0.8` (within about 37° of level). It extends at least **0.15 m** back from the face (room for the hook's prongs), with heights along that depth within 0.15 m.
2. **Face or drop.** On the near side, nothing within **1.5 m** below the lip (otherwise it is a step, not an edge). A near-vertical face below the lip (normal `|z| < 0.5`) is the usual case; an open drop (balcony, overhang) also counts.
3. **Host.** The surface belongs to terrain or to a static object: not a vehicle, unit or animal (`isKindOf "AllVehicles"`[^iskindof]), not a tree or bush.
4. **Reach.** The lip is within the rope's length of where the hook was thrown or fired from (ROPE-02; topic 8 measures the throw).

The values 0.8, 0.15 m, 0.5 and 1.5 m are starting points for the spec, to be checked against real buildings by test `edge-probe`. On 16 vanilla objects the proposed finder found an edge on 4 of the 13 that should have one (a patrol tower, a concrete wall, a container) and on a wire fence and a pier that should not; on three houses it reported "no face" while the probe grid hit them, and every call cost under 0.62 ms[^t-edge]. The finder needs work before these values can be judged.

### What the definition rejects

| Target (US-025) | Why it fails |
|---|---|
| Flat wall face | Probes up the face never find a top within reach, or the top is too thin (no 0.15 m of depth) |
| Open ground, low slope | No drop of 1.5 m beyond the candidate lip |
| Steep slope | Top normal below 0.8 |
| Vehicle, unit | Host is `AllVehicles` |
| Tree, bush | Host is a tree or bush (below) |
| Wire fence, railing | Downward probes find no top of 0.15 m depth `(inference)` |

### Excluding trees, bushes and vehicles

- `isKindOf "AllVehicles"` covers men, land vehicles, air and ships `(inference from the class tree; the isKindOf page documents the command, not the tree)`[^iskindof].
- Map-placed trees and bushes are found with `nearestTerrainObjects` types `TREE`, `SMALL TREE`, `BUSH`[^nto]. The type comes from the model's `map` named property, "not on the named property class or any config definition"[^nto]: a mod model that lacks it, or a tree placed in the editor, is not caught this way.
- For editor- or script-placed vegetation the test tries the model path from `getModelInfo`[^gmi] as a fallback `(inference)`; whether this holds is open.
- Simple objects and the "walkable surface" helpers some mods create are ignored by passing them as the probe's ignore objects, as Enhanced Movement Rework does with its own helper[^emr] `(inference)`.

## 3. Terrain and rock edges

- Terrain has one height per 2D position: `getTerrainHeightASL` and `surfaceNormal` take a 2D position and ignore Z[^gth][^sn]. A terrain cliff therefore cannot overhang; its lip is where the downward probes go from hitting terrain close below to hitting it far below `(inference)`.
- `lineIntersectsSurfaces` hits terrain and reports `objNull` as the object[^lis], so the same probes work on terrain and on objects; the host check treats `objNull` as terrain and allows it `(inference)`.
- Rocks placed on a map are objects with map types `ROCK` and `ROCKS`; Altis has 5483 `ROCK`, Stratis 820, as of 2.12[^nto]. On these maps a steep rock face is often a rock object over terrain `(unconfirmed)`, so a "cliff" edge may be a rock object's top, terrain's lip, or the seam where a rock meets terrain. Each takes the same probes; the test checks all three on Altis or Malden[^t-edge].
- A probe that starts below the terrain returns only the ground[^lis]; probes must start above the terrain at their own position `(inference)`.

## 4. Room above the edge to climb over (CLB-08)

Proposed, for a crouched body coming over the lip `(inference)`:

- **Headroom:** a vertical ray from 0.05 m to **1.0 m** above the top, 0.3 m in from the lip, is clear.
- **Depth:** horizontal rays at **0.3 m** and **0.8 m** above the top, from the lip **0.8 m** inwards, are clear.
- **Width:** the above at the centre and **±0.3 m** to each side.

If any ray hits, climbing over is refused and the hint shows (US-023). The sizes must match the climb-over animation chosen in topic 5; topic 5 owns the final numbers. Enhanced Movement Rework uses the same kinds of checks for its vault: a vertical ceiling ray, a set of downward rays to find the top, and two parallel rays 0.25 m to each side for width[^emr].

## 5. How other mods find edges

### Enhanced Movement Rework (climbing and vaulting) — commit 37322a5[^emr]

GPL-2.0-or-later; read to learn, nothing taken.

- **Obstacle and height:** horizontal rays 1.2 m forward from the unit, stacked upwards in 0.1 m steps from 0.3 m to the maximum climb height, with `lineIntersectsSurfaces [..., "GEOM", "NONE"]`. The last hit gives the obstacle height; eight misses in a row after a hit end the scan.
- **Filters:** a model blacklist and whitelist, keyed by the model path from `getModelInfo`, built at pre-start from a config flag on classes and from CBA settings.
- **Ceiling:** one vertical ray above the unit to just over the obstacle height.
- **Climb on or over:** three downward rays at 1.2, 1.46 and 1.73 m forward decide whether there is a top to stand on; two diagonal rays offset 0.25 m to each side check the space to stand or to vault through; a final downward ray beyond the wall finds the landing height.
- **Drop from a ledge:** a ray pair checks free space ahead, then a downward ray at 1.3 m forward finds the depth.
- **Its own walkable helper object** is passed as the second ignore object to every probe.

### Advanced Urban Rappelling (rappel from a roof) — commit b58e701[^aur]

MIT (README); read to learn, nothing taken.

- **Edge search from the top:** 40 vertical rays (8 for a quick check) on a circle of radius 1.5 m around the player, each from 1.5 m above the player's feet down 5 m, default LODs (`VIEW`, then `FIRE`). A run of rays that hit nothing is a gap in the floor: an edge.
- **Choice:** the longest run is taken; its start, end and middle are refined with short rays in `FIRE` LOD, and the outward direction is the cross product of the edge line with up.
- **Opening check:** one ray 4 m outward at 1.5 m height must be clear, so the player does not rappel into a wall.
- No host filter and no minimum drop beyond "nothing within 5 m below the ring" `(inference from the code)`.

### What to take from them `(inference)`

- Both use `lineIntersectsSurfaces` only; neither uses `intersect` or `lineIntersectsObjs`.
- EMR's "stack of horizontal rays upward" suits a hook arriving from below (THR, GL, GUN); AUR's "ring of downward rays" suits a player standing on the top (PLC-01, editor and Zeus placement).
- EMR's `GEOM` with no fallback is stricter than AUR's `VIEW`/`FIRE`; which suits RHS, CUP and 3CB is what test `edge-probe` measures.
- Neither mod checks the edge again on the server; this mod must (MP-04), so the server reruns the probe at the claimed lip `(inference)`. Whether a dedicated server, which never renders, answers `VIEW` and `FIRE` probes the same as a client is not stated `(unconfirmed)` and is part of the test.

### Probe cost budget `(inference)`

A hook that has already landed needs only a local probe at its landing point: about 10–15 rays (two to five up the face, two for the top, one for the drop). Scanning a whole face, as EMR does, costs up to `height / step` rays — about 100 for 25 m at 0.25 m. The thrown, fired and gun hooks use the landing point (topic 8); the full scan is kept for the editor, Zeus and the placed hook, which run once per placement.

## 6. RHS, CUP and 3CB buildings and terrains (CMP-03)

The wiki says nothing about how mod buildings are built. What matters for detection:

- Whether each model has a Geometry LOD (and View or Fire Geometry as fallback); a model without the first LOD falls to the second[^lis].
- Whether map-placed mod objects carry the `map` property that `nearestTerrainObjects` types depend on[^nto].
- Whether roofs are thick enough in Geometry LOD to give a 0.15 m top, and whether balcony railings close off the top.

None of this is settled here `(unconfirmed)`. Topic 10 reads the mods' configs; test `edge-probe` runs the finder against chosen RHS, CUP and 3CB buildings at their latest releases and records the versions[^t-edge].

## 7. Snapping to an edge and warning in the editor and in Zeus

### What the engine offers

- **Eden object event handlers** added to an object: `Dragged3DEN` (dragged or rotated, also by widgets), `AttributesChanged3DEN` (attributes changed and saved, including by `set3DENAttribute`), `RegisteredToWorld3DEN`, `UnregisteredFromWorld3DEN`, `ConnectionChanged3DEN`. They last only for the active workspace; a preview or reload removes them, because objects are re-created[^edeneh].
- **Eden editor event handlers** with `add3DENEventHandler` (1.56) or in `Cfg3DEN >> EventHandlers` config, added automatically when Eden opens: `OnMissionSave`, `OnMissionPreview`, `OnMissionPreviewEnd`, and since 2.18 `OnEditableEntityAdded`, `OnEntityDragged`, `OnEntityAttributeChanged`[^edeneh][^add3deneh].
- **`BIS_fnc_3DENNotification`** (1.58, local effect) shows a banner at the top of Eden; type `1` is a red warning[^notif]. **`is3DEN`** (1.56) tells the editor from a running mission[^is3den].
- **Attribute expressions** run at scenario start "and in MP scenario … only on server", and in Eden when the value is changed and saved, on `onTerrainNew` and `onMissionPreviewEnd`, but not on load or new mission[^attrs]. In the initialisation order they run on the server before object init fields[^initorder].
- **Zeus:** `CuratorObjectPlaced` fires where the curator is local, once per placed unit[^eh]. An addon's objects show in Zeus only when listed in its `CfgPatches` `units[]`[^curator]. `BIS_fnc_showCuratorFeedbackMessage` (1.16) shows the curator a refusal[^curfeedback].

### Proposed flow `(inference)`

- **Editor (MSN-01, US-037, US-039):** the mod provides a placeable "hooked rope" helper whose facing points out over the drop. Its `Dragged3DEN` and `AttributesChanged3DEN` handlers run the top-side finder within 1 m of the helper; on success the helper snaps to the lip through `set3DENAttribute ["position", …]`, on failure a red banner says no hook can catch there. An `OnMissionSave` handler repeats the check for every helper so the maker is told before shipping. At mission start the server runs the finder again: with an edge it creates the rope (the server owns ropes, `research/06-engine-multiplayer.md`[^mp06]) and deletes the helper; without one it deletes the helper and the rope does not appear (US-039).
- **Zeus (MSN-02, US-040):** the same helper class is placeable in Zeus. `CuratorObjectPlaced` on the Zeus machine sends the place request to the server; the server checks the sender is Zeus (`research/06-engine-multiplayer.md`[^mp06]) and the edge, then creates the rope or refuses. A refusal reaches the curator as a feedback message and the helper is removed.

### What test `eden-edge-warning` showed

A test helper class with these handlers, run by the user in Eden on VR and in Zeus[^t-eden]:

- **Eden.** The helper's config `init` handler fires on placement in Eden. On open ground the red banner showed: "No edge a hook can catch here. This rope will not appear in the mission". On the roof of a `Land_Cargo40_military_green_F` within 0.5 m of a long side, the helper moved to the lip at the roof's height; the user reports "it snaps to the edge on 180 deg", with the helper facing out over that side. `Dragged3DEN` fires all through a drag, up to about 200 checks a second, and the banner came with it: "it spams the error message whilst dragging, but does snap to the edge". `OnMissionSave` checked every helper ("after saving it shows the error again" for the one on open ground).
- **Mission start.** At time 0 the `init` handler removed the helper on open ground and kept the one on the container with its lip: "arrow on open ground is gone, the one on the container is still there".
- **Zeus.** The helper is listed in Zeus only under an editor category the game defines; a missing category (`EdObjects`) kept it out of the list with a config error. On a dedicated server the helper's `init` handler runs on every machine at a Zeus placement and the server removed a helper with no edge; `CuratorObjectPlaced` fired on the Zeus client only, and the user saw the refusal "No edge a hook can catch here". Zeus put the helper on the ground under the cursor, facing 0°, every time, also when the user aimed at the container's roof, so no Zeus placement reached a lip.

So the editor flow above works on one container, and the Zeus flow refuses as proposed but gives Zeus no way to place a helper on a roof `(inference)`. The snap needs the helper to face out over the drop, and the check runs on every drag frame `(inference from the user's report and the log)`. Whether `set3DENAttribute` from inside `AttributesChanged3DEN` loops is not shown by the run.

## What this means for the spec

- **ROPE-03**: define an edge as in section 2: an upward top (normal z ≥ 0.8) at least 0.15 m deep, a drop of at least 1.5 m beyond the lip, on terrain or a static object; values to be confirmed by test `edge-probe`.
- **US-025**: list the rejections in section 2 (flat face, open ground, slope, vehicle, unit, tree, bush, fence) as the acceptance cases.
- **US-027 / PLC-01**: a placed hook uses the top-side finder (ring or line of downward probes within reach of the player's feet).
- **CLB-08 / US-023**: define "room to climb over" as a clear space 1.0 m high, 0.8 m deep and 0.6 m wide above the lip, final sizes from topic 5's animation.
- **CMP-03**: the acceptance suite needs named RHS, CUP and 3CB buildings with expected catch / no-catch results; topic 10 and test `edge-probe` supply them.
- **MP-04**: the server re-runs the edge check at the lip a client claims before a rope goes up.
- **MSN-01 / US-037 / US-039**: the editor rope is a helper that snaps to an edge or shows a red Eden banner, is checked again on save, and is removed at mission start without an edge; test `eden-edge-warning` showed each step on a cargo container[^t-eden]. The spec should say whether the maker must face the helper out over the drop, and whether the banner may repeat while the helper is dragged, which the user reported as spam[^t-eden].
- **MSN-02 / US-040**: Zeus places the same helper; the server checks sender and edge; a refusal shows as a curator feedback message. Zeus drops the helper on the ground under the cursor, facing 0°[^t-eden], so the spec must say how Zeus picks a roof lip and which way the rope hangs. The helper class needs an editor category the game defines to be listed in Zeus[^t-eden].
- **CFG-01 (related)**: the edge numbers above may be server settings; the spec should say whether they are fixed or tunable.

## Open questions

- Test `edge-probe`[^t-edge]: the vanilla run shows the finder misses most expected edges (section 2); a dedicated server answered every LOD the same as singleplayer. RHS, CUP and 3CB (not installed), the terrain cliff, rock and slope on Malden or Altis, and the marker check along the row are open.
- Test `eden-edge-warning`[^t-eden]: the Eden flow held on one vanilla container. Open: how a Zeus placement reaches a roof lip (Zeus put every helper on the ground, facing 0°), with ZEN as well as vanilla Zeus; whether the helper snaps at facings other than out over the drop; whether `set3DENAttribute` inside `AttributesChanged3DEN` loops; and how to keep the banner from repeating while a helper is dragged.
- Are the proposed numbers (top normal 0.8, lip depth 0.15 m, drop 1.5 m, room 1.0 × 0.8 × 0.6 m) right for milsim play (GEN-02)? They come from no source and need the user's or the test's confirmation.
- Cost of `lineIntersectsSurfaces` per call and the gain from the 2.20 parallel syntax are not on the wiki.
- How often a map "cliff" is terrain, a rock object, or both, on Altis, Malden, and CUP terrains.
- The live wiki could not be read (HTTP 403); pages edited after their snapshots should be re-read when it is reachable.

[^lis]: https://web.archive.org/web/20250321061948/https://community.bistudio.com/wiki/lineIntersectsSurfaces (oldid 373028)
[^s120]: https://dev.arma3.com/post/spotrep-00120 (Game Update 2.22, 11 August 2026)
[^lio]: https://web.archive.org/web/20250120090751/https://community.bistudio.com/wiki/lineIntersectsObjs (oldid 370337)
[^liw]: https://web.archive.org/web/20250214234322/https://community.bistudio.com/wiki/lineIntersectsWith (oldid 370336)
[^intersect]: https://web.archive.org/web/20250326140900/https://community.bistudio.com/wiki/intersect (oldid 369155)
[^tia]: https://web.archive.org/web/20250316131150/https://community.bistudio.com/wiki/terrainIntersectASL (oldid 320655)
[^tiat]: https://web.archive.org/web/20250326203756/https://community.bistudio.com/wiki/terrainIntersectAtASL (oldid 351605)
[^gth]: https://web.archive.org/web/20250316232459/https://community.bistudio.com/wiki/getTerrainHeightASL (oldid 336254)
[^sn]: https://web.archive.org/web/20250119061241/https://community.bistudio.com/wiki/surfaceNormal (oldid 348553)
[^bbr]: https://web.archive.org/web/20250326140454/https://community.bistudio.com/wiki/boundingBoxReal (oldid 351325)
[^cv]: https://web.archive.org/web/20250122015028/https://community.bistudio.com/wiki/checkVisibility (oldid 338833)
[^lod]: https://web.archive.org/web/20250214142253/https://community.bistudio.com/wiki/LOD_Resolutions (oldid 257744)
[^nto]: https://web.archive.org/web/20250321012743/https://community.bistudio.com/wiki/nearestTerrainObjects (oldid 369564)
[^gmi]: https://web.archive.org/web/20250322022247/https://community.bistudio.com/wiki/getModelInfo (oldid 352365)
[^iskindof]: https://web.archive.org/web/20250420185021/https://community.bistudio.com/wiki/isKindOf (oldid 341247)
[^edeneh]: https://web.archive.org/web/20250419154559/https://community.bistudio.com/wiki/Arma_3:_Eden_Editor_Event_Handlers (oldid 373226)
[^attrs]: https://web.archive.org/web/20250117224337/https://community.bistudio.com/wiki/Eden_Editor:_Configuring_Attributes (oldid 364851)
[^notif]: https://web.archive.org/web/20250325212225/https://community.bistudio.com/wiki/BIS_fnc_3DENNotification (oldid 352420)
[^is3den]: https://web.archive.org/web/20231217102627/https://community.bistudio.com/wiki/is3DEN (oldid 342123)
[^add3deneh]: https://web.archive.org/web/20250127205149/https://community.bistudio.com/wiki/add3DENEventHandler (oldid 364159)
[^initorder]: https://web.archive.org/web/20250115124132/https://community.bistudio.com/wiki/Initialisation_Order (oldid 364304)
[^eh]: https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)
[^curator]: https://web.archive.org/web/20250326210947/https://community.bistudio.com/wiki/Arma_3:_Curator (oldid 369849)
[^curfeedback]: https://web.archive.org/web/20250326135425/https://community.bistudio.com/wiki/BIS_fnc_showCuratorFeedbackMessage (oldid 338635)
[^mps]: https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)
[^emr]: https://github.com/SceptreOfficial/Enhanced-Movement-Rework/tree/37322a5ba7174af30d5c5b45c6d56840c146ce3e (commit 37322a5, GPL-2.0-or-later)
[^aur]: https://github.com/sethduda/AdvancedUrbanRappelling/blob/b58e701ed90bacf9289a71bd8be4e769faf3c2f1/addons/AUR_AdvancedUrbanRappelling/functions/fn_advancedUrbanRappellingInit.sqf (commit b58e701, MIT)
[^req]: spec/client-requirements.md
[^stories]: spec/stories/
[^mp06]: research/06-engine-multiplayer.md
[^t-edge]: research/tests/edge-probe/README.md (run 2026-10-31, vanilla on VR, singleplayer and dedicated)
[^t-eden]: research/tests/eden-edge-warning/README.md (run 2026-10-31, mission-start half; manual runs 2026-11-01 in Eden and in Zeus on a dedicated server, observed by human:casvanluijtelaar)
