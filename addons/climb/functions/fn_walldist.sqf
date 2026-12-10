// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold] call agh_fnc_wallDist, on the climber's machine: how far the face is from the front of the
// climber's body, the hands' line where the climbing pose draws the hands and the feet, measured toward the
// face the rope hangs down, against the anchor's facing, or -1 with no face within the wall reach (CLB-11,
// CLB-12). Two rays, near the feet and at the knees, on the geometry LOD; they skip the climber and the
// drawn rope.
#include "..\script_component.hpp"

params ["_m"];
private _unit = _m get "unit";
private _out = _m get "out";
private _feet = (_m get "hands") vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _to = _out vectorMultiply -AGH_WALL_REACH;
private _best = -1;
private _ignore = attachedTo _unit;
// The held rope hangs through the hands' line: the rays start AGH_ROPE_CLEAR toward the face, clear of it.
private _clear = _out vectorMultiply -AGH_ROPE_CLEAR;
{
    private _p = _feet vectorAdd [0, 0, _x];
    {
        _x params ["_pos", "", "_obj"];
        if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
            private _d = _p distance _pos;
            if (_best < 0 || { _d < _best }) then { _best = _d };
        };
    } forEach (lineIntersectsSurfaces [_p vectorAdd _clear, _p vectorAdd _to, _unit, _ignore, true, 2, "GEOM", "VIEW"]);
} forEach [0.2, 0.6];
_best
