// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object, from, to] call agh_fnc_ropeSegment: puts one drawn rope segment from the point toward the next,
// its model's z axis along the rope and its origin on the first point, turned about the rope as little as it can be.
#include "..\script_component.hpp"

params ["_o", "_a", "_b"];
private _up = vectorNormalized (_b vectorDiff _a);
// Turned about the rope as little as it can be from how it lay: its dir carried by the turn that takes its old up to
// the new one, then square to the new rope. So a segment drawn again as the rope moves does not spin about its length
// from frame to frame, however far the rope turns.
private _u0 = vectorUp _o;
private _dir = vectorDir _o;
private _c = _u0 vectorDotProduct _up;
// A small turn, as from frame to frame, needs only the dir set square to the new rope below; a large one carries it.
if (_c < 0.95) then {
    private _axis = _u0 vectorCrossProduct _up;
    private _s = vectorMagnitude _axis max 0.0001;
    private _k = _axis vectorMultiply (1 / _s);
    _dir = (_dir vectorMultiply _c) vectorAdd ((_k vectorCrossProduct _dir) vectorMultiply _s) vectorAdd (_k vectorMultiply ((_k vectorDotProduct _dir) * (1 - _c)));
};
_dir = _dir vectorDiff (_up vectorMultiply (_dir vectorDotProduct _up));
if (vectorMagnitude _dir < 0.2) then { _dir = _up vectorCrossProduct ([[0, 0, 1], [1, 0, 0]] select (abs (_up select 2) > 0.9)) };
_o setVectorDirAndUp [vectorNormalized _dir, _up];
_o setPosWorld _a;
