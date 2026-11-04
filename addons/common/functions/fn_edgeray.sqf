// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [beginASL, endASL] call agh_fnc_edgeRay: the first surface on the line for the edge finder, on the geometry
// LOD with the view geometry where a model has none (ROPE-03), or []. It skips agh_edge_ignore, the unit the
// finder decides for, which the caller sets.
#include "..\script_component.hpp"

params ["_a", "_b"];
private _ix = lineIntersectsSurfaces [_a, _b, agh_edge_ignore, objNull, true, 1, "GEOM", "VIEW"];
if (_ix isEqualTo []) then { [] } else { _ix select 0 }
