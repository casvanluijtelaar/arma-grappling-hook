// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [posASL, points] call agh_fnc_ropeOff: how far the position is from the nearest point of the line through the points.
#include "..\script_component.hpp"

params ["_pos", "_points"];
private _best = _pos distance (_points select 0);
for "_i" from 1 to (count _points - 1) do {
    private _a = _points select (_i - 1);
    private _d = (_points select _i) vectorDiff _a;
    private _len2 = _d vectorDotProduct _d;
    private _f = if (_len2 < 0.000001) then { 0 } else { 0 max ((((_pos vectorDiff _a) vectorDotProduct _d) / _len2) min 1) };
    _best = _best min (_pos distance (_a vectorAdd (_d vectorMultiply _f)));
};
_best
