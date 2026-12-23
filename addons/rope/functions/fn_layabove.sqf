// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, normal, originASL, along, options, solid, past, ignore] call agh_fnc_layAbove: the lip above a face a
// hook hit, no higher than the catch height, as [s, height, rays] in the plane of the throw, or [-1, 0, rays]
// (lipAbove of the prototype, SPK-07). The arc never passes over it, so the trace does not see it. along is the
// throw's direction across the ground; at a throw at an angle to the face, the steps in are longer by the slant, so
// they reach as deep behind the face as straight on.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_p", "_n", "_origin", "_along", "_o", "_solid", "_past", "_ign"];
private _level = _o get "level";
private _drop = _o get "drop";
private _z = _p select 2;
private _high = _z + (_o get "catchHeight");
private _flat = vectorNormalized [_n select 0, _n select 1, 0];
private _slant = 1 / ((-(_flat vectorDotProduct _along)) max 0.25);
private _out = _p vectorAdd (_along vectorMultiply (-LAY_LIFT * _slant));
private _outHigh = [_out select 0, _out select 1, _high];
private _rays = 1;
private _hit = [];
private _lip = [];
LAY_RAY(_hit,_out,_outHigh);
// Something leans out over the hook.
if (_hit isNotEqualTo []) exitWith { [-1, 0, _rays] };
{
    private _x0 = _p vectorAdd (_along vectorMultiply (_x * _slant));
    private _top = [_x0 select 0, _x0 select 1, _high];
    LAY_RAY(_hit,_outHigh,_top);
    _rays = _rays + 1;
    // The face runs on higher than the hook reaches.
    if (_hit isNotEqualTo []) exitWith {};
    LAY_RAY(_hit,_top,_x0);
    _rays = _rays + 1;
    // A face that leans back is looked at further in.
    if (_hit isNotEqualTo [] && { ((_hit select 1) select 2) >= _level }) exitWith {
        private _h = (_hit select 0) select 2;
        private _a = [_out select 0, _out select 1, _h - 0.02];
        private _b = [_x0 select 0, _x0 select 1, _h - 0.02];
        LAY_RAY(_hit,_a,_b);
        private _face = if (_hit isEqualTo []) then { _x0 } else { _hit select 0 };
        _b = _out vectorAdd [0, 0, -_drop];
        LAY_RAY(_hit,_out,_b);
        _rays = _rays + 2;
        // A top nearer than the drop below: a step, not an edge.
        if (_hit isNotEqualTo [] && { _h - ((_hit select 0) select 2) < _drop }) exitWith {};
        _lip = [(_face vectorDiff _origin) vectorDotProduct _along, _h];
    };
} forEach [0.03, 0.3, 0.6];
if (_lip isEqualTo []) then { [-1, 0, _rays] } else { _lip + [_rays] }
