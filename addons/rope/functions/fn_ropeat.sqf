// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [part, length] call agh_fnc_ropeAt: where the hip of a climber at rest is on a part (agh_fnc_ropePart) with that length
// of rope above it, ASL.
#include "..\script_component.hpp"

params ["_part", "_len"];
private _way = _part get "way";
private _along = _part get "along";
private _k = (_along findIf { _x >= _len }) max 1;
if (_len > (_along select -1)) then { _k = count _way - 1 };
private _a = _way select (_k - 1);
private _from = _along select (_k - 1);
_a vectorAdd (((_way select _k) vectorDiff _a) vectorMultiply ((_len - _from) / (0.001 max ((_along select _k) - _from))))
