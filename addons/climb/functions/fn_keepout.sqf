// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, hangASL, step, velocity] call agh_fnc_keepOut, on the climber's machine: the keep-out of CLB-14.
// The climber hangs by the hip at hangASL, straight above the unit's origin, and their body reaches
// AGH_BODY_REACH from that line to every side (CLB-03). Where the step would take the body closer than
// AGH_KEEP_OUT to a surface it moves toward across the ground, the step stops there and the part of the velocity
// into the surface is taken away, with no bounce. Movement up and down is never stopped, and a body already closer
// than the keep-out is not pushed out. At the heights of AGH_BODY_HEIGHTS a ray across the ground along the step,
// and at the seat (AGH_SIDE_RAYS_AT) rays at 45 and 90 degrees to each side of it too, the fewer rays of SPK-08's
// fallback for the cost, each as long as the step, the body and the keep-out, on the geometry LOD with the view
// geometry where a model has none, as the edge check looks (ROPE-03); they skip the climber and the drawn rope.
// Each surface a ray meets is taken as its plane, and the step may not cross nearer to it than the body and the
// keep-out; the side rays hold the body off a face or a corner the step passes beside, which a ray along the step
// alone does not meet. On a part that leans, the slope it lies down is not looked at, since the hold keeps the hip out
// from it (agh_fnc_swingStep). Returns [step, velocity].
#include "..\script_component.hpp"

params ["_m", "_hang", "_step", "_v"];
private _sh = [_step select 0, _step select 1, 0];
private _len = vectorMagnitude _sh;
if (_len < 0.0001) exitWith { [_step, _v] };

private _unit = _m get "unit";
private _leans = _m get "leans";
private _out = _m get "out";
private _dir = _sh vectorMultiply (1 / _len);
private _origin = _hang vectorAdd [0, 0, -AGH_HIP_UP];
private _room = AGH_BODY_REACH + AGH_KEEP_OUT;
private _reach = _len + _room;
// The rays beside the step, at 45 and 90 degrees to each side of it.
private _dx = _dir select 0;
private _dy = _dir select 1;
private _rays = [_dir, [(_dx - _dy) * 0.70711, (_dx + _dy) * 0.70711, 0], [(_dx + _dy) * 0.70711, (_dy - _dx) * 0.70711, 0], [-_dy, _dx, 0], [_dy, -_dx, 0]];
{
    private _h = _x;
    private _p = _origin vectorAdd [0, 0, _h];
    {
        private _ray = _x;
        // The held rope hangs on this line: the ray starts AGH_ROPE_CLEAR along itself, clear of it.
        {
            _x params ["_pos", "_n", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                // The surface's normal across the ground; one that faces straight up or down stops along the ray.
                private _nh = [_n select 0, _n select 1, 0];
                if (_leans && { _n select 2 > 0.1 } && { _nh vectorDotProduct _out > 0.3 }) exitWith {};
                _nh = if (vectorMagnitude _nh < 0.01) then { _ray vectorMultiply -1 } else { vectorNormalized _nh };
                private _allowed = (((_p vectorDiff _pos) vectorDotProduct _nh) - _room) max 0;
                private _into = -(_sh vectorDotProduct _nh);
                if (_into > _allowed) then {
                    private _undo = _nh vectorMultiply (_into - _allowed);
                    _sh = _sh vectorAdd _undo;
                    _step = _step vectorAdd _undo;
                    private _vInto = -(_v vectorDotProduct _nh);
                    if (_vInto > 0) then { _v = _v vectorAdd (_nh vectorMultiply _vInto) };
                };
            };
        } forEach (lineIntersectsSurfaces [_p vectorAdd (_ray vectorMultiply AGH_ROPE_CLEAR), _p vectorAdd (_ray vectorMultiply _reach), _unit, objNull, true, 2, "GEOM", "VIEW"]);
    } forEach ([[_dir], _rays] select (_h == AGH_SIDE_RAYS_AT));
} forEach AGH_BODY_HEIGHTS;
[_step, _v]
