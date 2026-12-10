// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, handsASL, step, velocity] call agh_fnc_keepOut, on the climber's machine: the keep-out of CLB-14.
// Where the step would take the body, from the feet to the hands, closer than AGH_KEEP_OUT to a surface it
// moves toward across the ground, the step stops there and the part of the velocity into the surface is
// taken away, with no bounce. Movement up and down is never stopped, and a body already closer than the
// keep-out is not pushed out. At the feet, the hips and the hands a ray across the ground along the step, and
// at the hips (AGH_SIDE_RAYS_AT) rays at 45 and 90 degrees to each side of it too, the fewer rays of SPK-08's
// fallback for the cost, each as long as the step and the keep-out, on the geometry LOD with
// the view geometry where a model has none, as the edge check looks (ROPE-03); they skip the climber and the
// drawn rope. Each surface a ray meets is taken as its plane, and the step may not cross nearer to it than
// the keep-out; the side rays hold the body off a face or a corner the step passes beside, which a ray along
// the step alone does not meet. Returns [step, velocity].
#include "..\script_component.hpp"

params ["_m", "_hands", "_step", "_v"];
private _sh = [_step select 0, _step select 1, 0];
private _len = vectorMagnitude _sh;
if (_len < 0.0001) exitWith { [_step, _v] };

private _unit = _m get "unit";
private _dir = _sh vectorMultiply (1 / _len);
private _feet = (_hands vectorAdd ((_m get "out") vectorMultiply AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _reach = _len + AGH_KEEP_OUT;
private _rays = [0, 45, -45, 90, -90] apply {
    [((_dir select 0) * cos _x) - ((_dir select 1) * sin _x), ((_dir select 0) * sin _x) + ((_dir select 1) * cos _x), 0]
};
{
    private _p = _feet vectorAdd [0, 0, _x];
    {
        private _ray = _x;
        {
            _x params ["_pos", "_n", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                // The surface's normal across the ground; one that faces straight up or down stops along the ray.
                private _nh = [_n select 0, _n select 1, 0];
                _nh = if (vectorMagnitude _nh < 0.01) then { _ray vectorMultiply -1 } else { vectorNormalized _nh };
                private _gap = (_p vectorDiff _pos) vectorDotProduct _nh;
                private _allowed = (_gap - AGH_KEEP_OUT) max 0;
                private _into = _sh vectorDotProduct (_nh vectorMultiply -1);
                if (_into > _allowed) then {
                    private _back = _nh vectorMultiply (_into - _allowed);
                    _sh = _sh vectorAdd _back;
                    _step = _step vectorAdd _back;
                    private _vInto = _v vectorDotProduct (_nh vectorMultiply -1);
                    if (_vInto > 0) then { _v = _v vectorAdd (_nh vectorMultiply _vInto) };
                };
            };
        } forEach (lineIntersectsSurfaces [_p, _p vectorAdd (_ray vectorMultiply _reach), _unit, attachedTo _unit, true, 3, "GEOM", "VIEW"]);
    } forEach ([[_dir], _rays] select (_x == AGH_SIDE_RAYS_AT));
} forEach AGH_BODY_HEIGHTS;
[_step, _v]
