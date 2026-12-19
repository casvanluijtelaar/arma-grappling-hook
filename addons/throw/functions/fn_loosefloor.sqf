// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [positionASL] call agh_fnc_looseFloor: the height, ASL, a part of a loose rope lies at below the point (ROPE-11):
// the first surface one ray straight down finds on the geometry LOD, with the view geometry where a model has none,
// as the edge check looks (ROPE-03), skipping ropes, hooks, people and vehicles, or the terrain; the rope's own
// radius above it.
#include "..\script_component.hpp"

params ["_p"];
private _hits = (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.05], _p vectorAdd [0, 0, -500], objNull, objNull, true, 6, "GEOM", "VIEW"])
    select {
        private _o = _x select 2;
        isNull _o || { !(_o isKindOf "AllVehicles") && { !(_o isKindOf "agh_hook_holder") } && { ((getModelInfo _o) select 0) isNotEqualTo "rope.p3d" } && { !(((getModelInfo _o) select 0) in ["hook_bare.p3d", "hook_bare_fly.p3d"]) } }
    };
private _z = if (_hits isEqualTo []) then { getTerrainHeightASL _p } else { ((_hits select 0) select 0) select 2 };
_z + 0.02
