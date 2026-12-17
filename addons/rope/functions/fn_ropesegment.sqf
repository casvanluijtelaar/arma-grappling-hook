// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object, from, to] call agh_fnc_ropeSegment: puts one drawn rope segment from the point toward the next,
// its model's z axis along the rope and its origin on the first point.
#include "..\script_component.hpp"

params ["_o", "_a", "_b"];
private _up = vectorNormalized (_b vectorDiff _a);
private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_up select 2) > 0.9);
_o setVectorDirAndUp [vectorNormalized (_up vectorCrossProduct _side), _up];
_o setPosWorld _a;
