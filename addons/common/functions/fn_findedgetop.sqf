// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_findEdgeTop, on the server: the placement scan of a placed hook (PR-05 step 3, PLC-01):
// an edge whose lip is within the placing reach of the unit's feet: 1.5 m horizontally, from 0.5 m below them
// to 0.5 m or the catch height above them, whichever is higher, so the lip may be the top of a railing, parapet
// or sill the unit stands behind (spec/04-functional-requirements.md, section 1). It looks the way the unit
// faces and 30 and 60 degrees to each side, and walks from the top under the feet as agh_fnc_findEdge drags a
// hook (agh_fnc_edgeWalk). Returns [found, lipASL, facing], facing being the direction out over the drop in
// degrees.
#include "..\script_component.hpp"

params ["_unit"];
agh_edge_ignore = _unit;
private _f = getPosASL _unit;
private _facing = getDir _unit;
private _h = [_f vectorAdd [0, 0, 0.2], _f vectorAdd [0, 0, -0.5]] call agh_fnc_edgeRay;
private _best = [false, [], 0];
// The top under the feet is where the hook lies, so its host holds as a landing's does (ROPE-03, part 3).
if (_h isNotEqualTo [] && { [[_h select 3, _h select 2] select (isNull (_h select 3))] call agh_fnc_isEdgeHost }) then {
    private _level = ((_h select 1) select 2) >= agh_edgeTopNormal;
    // Heights against the catch height are judged to 0.05 m (ROPE-03).
    private _above = 0.5 max (agh_edgeCatchHeight + 0.05);
    {
        private _d = _facing + _x;
        private _r = [_h select 0, [sin _d, cos _d, 0], 1.5, _level] call agh_fnc_edgeWalk;
        private _dz = if (_r select 0) then { ((_r select 2) select 2) - (_f select 2) } else { 0 };
        if ((_r select 0) && { _dz >= -0.5 } && { _dz <= _above }) exitWith { _best = [true, _r select 2, (_d + 360) mod 360] };
    } forEach [0, -30, 30, -60, 60];
};
agh_edge_ignore = objNull;
_best
