// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, handsASL, step, velocity] call agh_fnc_keepOut, on the climber's machine: the keep-out of CLB-14.
// Where the step would take the body, from the feet to the hands, closer than AGH_KEEP_OUT to a surface it
// moves toward across the ground, the step stops there and the part of the velocity into the surface is
// taken away, with no bounce. Movement up and down is never stopped, and a body already closer than the
// keep-out is not pushed out. Three rays along the step's ground part, at the feet, the hips and the hands,
// on the geometry LOD with the view geometry where a model has none, as the edge check looks (ROPE-03); they
// skip the climber and the drawn rope. Returns [step, velocity].
#include "..\script_component.hpp"

params ["_m", "_hands", "_step", "_v"];
private _sh = [_step select 0, _step select 1, 0];
private _len = vectorMagnitude _sh;
if (_len < 0.0001) exitWith { [_step, _v] };

private _unit = _m get "unit";
private _dir = _sh vectorMultiply (1 / _len);
private _feet = (_hands vectorAdd ((_m get "out") vectorMultiply AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _reach = _len + AGH_KEEP_OUT;
private _best = 1e9;
private _normal = [];
{
    private _p = _feet vectorAdd [0, 0, _x];
    {
        _x params ["_pos", "_n", "_obj"];
        if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
            private _d = _p distance _pos;
            if (_d < _best) then { _best = _d; _normal = _n };
        };
    } forEach (lineIntersectsSurfaces [_p, _p vectorAdd (_dir vectorMultiply _reach), _unit, objNull, true, 3, "GEOM", "VIEW"]);
} forEach AGH_BODY_HEIGHTS;
if (_best > _reach) exitWith { [_step, _v] };

// The surface's normal across the ground; a surface that faces straight up or down stops the step along it.
private _nh = [_normal select 0, _normal select 1, 0];
_nh = if (vectorMagnitude _nh < 0.01) then { _dir vectorMultiply -1 } else { vectorNormalized _nh };
private _toward = _dir vectorDotProduct (_nh vectorMultiply -1);
if (_toward <= 0) exitWith { [_step, _v] };
private _allowed = ((_best * _toward) - AGH_KEEP_OUT) max 0;
private _into = _sh vectorDotProduct (_nh vectorMultiply -1);
if (_into > _allowed) then {
    _step = _step vectorAdd (_nh vectorMultiply (_into - _allowed));
    private _vInto = _v vectorDotProduct (_nh vectorMultiply -1);
    if (_vInto > 0) then { _v = _v vectorAdd (_nh vectorMultiply _vInto) };
};
[_step, _v]
