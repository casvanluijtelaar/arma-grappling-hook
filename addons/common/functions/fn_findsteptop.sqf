// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_findStepTop, on any machine: a top beside or below a climber on a rope that they can
// step off onto (CLB-15): an edge whose lip is within the reach to step off of the unit's feet, 1.0 m across
// the ground, from 0.5 m below them to 1.0 m above (spec/04-functional-requirements.md, section 1), found the
// way a placement finds one (PLC-01). It looks the way the unit faces and 30, 60 and 90 degrees to each side:
// down rays every 0.15 m out find the first top within those heights, and from 0.15 m in on that top the
// walk back toward the climber decides the lip with the top, the drop and the host of the edge check
// (agh_fnc_edgeWalk, ROPE-03 parts 1 to 3). Returns [found, lipASL, inward], inward being the direction from
// the lip onto the top in degrees.
#include "..\script_component.hpp"

params ["_unit"];
agh_edge_ignore = _unit;
private _f = getPosASL _unit;
private _face = getDir _unit;
private _best = [false, [], 0];
{
    private _d = _face + _x;
    private _u = [sin _d, cos _d, 0];
    private _found = false;
    for "_r" from 0.15 to 1.35 step 0.15 do {
        private _p = _f vectorAdd (_u vectorMultiply _r);
        private _h = [_p vectorAdd [0, 0, 1.05], _p vectorAdd [0, 0, -0.55]] call agh_fnc_edgeRay;
        if (_h isNotEqualTo [] && { ((_h select 1) select 2) >= agh_edgeTopNormal }) exitWith {
            private _in = (_h select 0) vectorAdd (_u vectorMultiply 0.15);
            private _h2 = [_in vectorAdd [0, 0, 0.3], _in vectorAdd [0, 0, -0.3]] call agh_fnc_edgeRay;
            private _start = [_h select 0, _h2 select 0] select (_h2 isNotEqualTo []);
            private _w = [_start, _u vectorMultiply -1, _r + 0.3, true] call agh_fnc_edgeWalk;
            if (_w select 0) then {
                private _lip = _w select 2;
                private _dz = (_lip select 2) - (_f select 2);
                if (([_lip select 0, _lip select 1] distance2D _f) <= 1.0 && { _dz >= -0.5 } && { _dz <= 1.0 }) then {
                    _best = [true, _lip, (_d + 360) mod 360];
                    _found = true;
                };
            };
        };
    };
    if (_found) exitWith {};
} forEach [0, -30, 30, -60, 60, -90, 90];
agh_edge_ignore = objNull;
_best
