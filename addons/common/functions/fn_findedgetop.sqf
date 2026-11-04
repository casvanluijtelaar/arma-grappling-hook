// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_findEdgeTop, on the server: the placement scan of a placed hook (PR-05 step 3, PLC-01):
// an edge whose lip is within 1.5 m horizontally and 0.5 m above or below the unit's feet, looking the way the
// unit faces and 30 and 60 degrees to each side. It walks from the top under the feet as agh_fnc_findEdge
// drags a hook (agh_fnc_edgeWalk). Returns [found, lipASL, facing], facing being the direction out over the
// drop in degrees.
#include "..\script_component.hpp"

params ["_unit"];
agh_edge_ignore = _unit;
private _f = getPosASL _unit;
private _facing = getDir _unit;
private _h = [_f vectorAdd [0, 0, 0.2], _f vectorAdd [0, 0, -0.5]] call agh_fnc_edgeRay;
private _best = [false, [], 0];
if (_h isNotEqualTo []) then {
    private _level = ((_h select 1) select 2) >= agh_edgeTopNormal;
    {
        private _d = _facing + _x;
        private _r = [_h select 0, [sin _d, cos _d, 0], 1.5, _level] call agh_fnc_edgeWalk;
        if ((_r select 0) && { abs (((_r select 2) select 2) - (_f select 2)) <= 0.5 }) exitWith { _best = [true, _r select 2, (_d + 360) mod 360] };
    } forEach [0, -30, 30, -60, 60];
};
agh_edge_ignore = objNull;
_best
