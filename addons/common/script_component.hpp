// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT common
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"
// The edge finder's ray, agh_fnc_edgeRay: the first surface on the line from FROM to TO on the geometry LOD, with
// the view geometry where a model has none (ROPE-03), or []. The walk casts it on every step, where a function call
// costs as much as the ray, so it is written out there (PERF-06). FROM and TO are variables. On every machine the
// rays skip the segments of the game's rope, which a dedicated server has of every loose rope as each machine does
// (ROPE-11, C18), lying by the touched point and back over the lip the hook came over, and, on a machine with a
// player, the rope segments and bare hooks it draws for itself: none is an edge's surface. They look past up to 16.
#define EDGE_RAY(FROM,TO) (((lineIntersectsSurfaces [FROM, TO, agh_edge_ignore, attachedTo agh_edge_ignore, true, 16, "GEOM", "VIEW"]) \
    select { !(IS_DRAWN(_x)) }) param [0, []])
// Whether a hit of a ray is on a piece of a rope or a bare hook, which are no surface.
#define IS_DRAWN(HIT) (((getModelInfo (HIT select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"])
// Whether a hit of a ray is on a person or on a weapon or gear lying about, which nobody steps off onto (CLB-15).
#define IS_LOOSE(HIT) (((HIT select 2) isKindOf "CAManBase") || { (HIT select 2) isKindOf "WeaponHolder" } || { (HIT select 2) isKindOf "WeaponHolderSimulated" })
// How long the hint of a refusal shows, s (FB-03): the game keeps a hint for about 30.
#define AGH_HINT_TIME 4
// Where a climb over ends, as a share of the room depth back from the lip (agh_fnc_roomCheck, CLB-08): the
// game's crouch reaches 0.4 m behind its feet and 0.8 m ahead with a weapon up, so at the default depth
// of 1.3 m its back clears the lip and its hands stay within the room.
#define AGH_OVER_END 0.35
// How steeply, in degrees, the edge a climber goes over may rise to their side (agh_fnc_roomCheck, CLB-08): a little
// more than the 51 degrees of the staircase's handrail on Land_Cargo_HQ_V1_F.
#define AGH_ROOM_ACROSS 55
// The budget of one look for a top to step off onto, in rays, with N ropes within 10 m (agh_fnc_findStepTop, PERF-02,
// SPK-08): what 3.4 ms casts, where a ray and what the look does with it take 0.015 ms and 0.0045 ms more for each rope
// (docs/climbing.md, "Climbing over and stepping off"). A walk along a top casts some 30 rays.
#define AGH_LOOK_RAYS(N) (3.4 / (0.015 + 0.0045 * (N)))
#define AGH_WALK_RAYS 30
