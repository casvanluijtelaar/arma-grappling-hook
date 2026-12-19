// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT common
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"
// The edge finder's ray, agh_fnc_edgeRay: the first surface on the line from FROM to TO on the geometry LOD, with
// the view geometry where a model has none (ROPE-03), or []. The walk casts it on every step, where a function call
// costs as much as the ray, so it is written out there (PERF-06). FROM and TO are variables. On a server with a
// player, as in singleplayer, the rays skip the rope segments and bare hooks that machine draws for itself, a loose
// rope lying where the hook landed and the hook it draws there among them (ROPE-11), which are no edge's surface, and
// look past up to 16 of them; a dedicated server draws none.
#define EDGE_RAY(FROM,TO) (if (hasInterface) then { \
    ((lineIntersectsSurfaces [FROM, TO, agh_edge_ignore, attachedTo agh_edge_ignore, true, 16, "GEOM", "VIEW"]) \
        select { !(((getModelInfo (_x select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) }) param [0, []] \
} else { (lineIntersectsSurfaces [FROM, TO, agh_edge_ignore, attachedTo agh_edge_ignore, true, 1, "GEOM", "VIEW"]) param [0, []] })
// Where a climb over ends, as a share of the room depth back from the lip (agh_fnc_roomCheck, CLB-08): the
// game's crouch reaches 0.4 m behind its feet and 0.8 m ahead with a weapon up, so at the default depth
// of 1.3 m its back clears the lip and its hands stay within the room.
#define AGH_OVER_END 0.35
