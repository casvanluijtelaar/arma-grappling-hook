// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object, from, to, scaled] call agh_fnc_ropeSegment: puts one drawn rope segment from the point toward the
// next, its model's z axis along the rope and its origin on the first point. Scaled, it is scaled to reach
// the next point, as a segment of a rope drawn far off spans several points (ROPE-05, agh_fnc_ropeStride).
#include "..\script_component.hpp"

params ["_o", "_a", "_b", ["_scaled", false]];
private _up = vectorNormalized (_b vectorDiff _a);
private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_up select 2) > 0.9);
_o setVectorDirAndUp [vectorNormalized (_up vectorCrossProduct _side), _up];
_o setPosWorld _a;
if (_scaled) then { _o setObjectScale (((_a distance _b) / AGH_ROPE_SEG) max 0.01) };
