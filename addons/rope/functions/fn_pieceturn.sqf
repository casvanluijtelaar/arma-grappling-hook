// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object, way] call agh_fnc_pieceTurn: the dir and up that lay a piece of a rope, whose model's z axis runs along the rope,
// the way the rope goes, turned about the rope as little as it can be from how the object lay: its dir carried by the turn
// that takes its old up to the new one, then square to the new rope. So a piece drawn again as the rope moves does not spin
// about its length from frame to frame, however far the rope turns.
#include "..\script_component.hpp"

params ["_o", "_up"];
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
[vectorNormalized _dir, _up]
