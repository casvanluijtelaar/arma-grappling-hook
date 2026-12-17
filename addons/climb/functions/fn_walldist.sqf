// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold] call agh_fnc_wallDist, on the climber's machine: how far the face is from the front of the climber's
// body, AGH_BODY_REACH from the hip it hangs by, measured toward the face the rope hangs down, against the anchor's
// facing, or -1 with no face within the wall reach (CLB-11, CLB-12). Two rays, near where the feet hang and where
// they walk the wall, on the geometry LOD; they skip the climber and the drawn rope.
#include "..\script_component.hpp"

params ["_m"];
private _in = (_m get "out") vectorMultiply -1;
private _origin = (_m get "hang") vectorAdd [0, 0, -AGH_HIP_UP];
private _best = -1;
{
    private _p = _origin vectorAdd [0, 0, _x];
    // The held rope hangs on this line: the rays start AGH_ROPE_CLEAR toward the face, clear of it.
    {
        _x params ["_pos", "", "_obj"];
        if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
            private _d = ((_p distance _pos) - AGH_BODY_REACH) max 0;
            if (_best < 0 || { _d < _best }) then { _best = _d };
        };
    } forEach (lineIntersectsSurfaces [_p vectorAdd (_in vectorMultiply AGH_ROPE_CLEAR), _p vectorAdd (_in vectorMultiply (AGH_BODY_REACH + AGH_WALL_REACH)), _m get "unit", objNull, true, 2, "GEOM", "VIEW"]);
} forEach [0.2, 0.65];
_best
