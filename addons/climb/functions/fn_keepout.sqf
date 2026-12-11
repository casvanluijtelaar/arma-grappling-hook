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
// The body runs across the ground from its back, the unit's origin, to its front, the hands' line, where the
// climbing pose draws the hands and the feet (AGH_ROPE_HANDS_OUT), the way the climber faces (agh_fnc_ropeFace);
// each ray starts from the end of it the ray points away from, so the drawn body, not only the unit's origin,
// keeps the keep-out (M02-002).
private _face = [_m] call agh_fnc_ropeFace;
private _front = _hands vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _back = _front vectorAdd (_face vectorMultiply -AGH_ROPE_HANDS_OUT);
private _reach = _len + AGH_KEEP_OUT;
private _ignore = attachedTo _unit;
// The rays beside the step, at 45 and 90 degrees to each side of it.
private _dx = _dir select 0;
private _dy = _dir select 1;
private _rays = [_dir, [(_dx - _dy) * 0.70711, (_dx + _dy) * 0.70711, 0], [(_dx + _dy) * 0.70711, (_dy - _dx) * 0.70711, 0], [-_dy, _dx, 0], [_dy, -_dx, 0]];
{
    private _h = _x;
    {
        private _ray = _x;
        private _fromFront = (_ray vectorDotProduct _face) > 0;
        private _p = ([_back, _front] select _fromFront) vectorAdd [0, 0, _h];
        // The held rope hangs through the hands' line; a ray from the front starts AGH_ROPE_CLEAR along itself,
        // clear of it, and the gap is still measured from the front.
        private _from = [_p, _p vectorAdd (_ray vectorMultiply AGH_ROPE_CLEAR)] select _fromFront;
        {
            _x params ["_pos", "_n", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                // The surface's normal across the ground; one that faces straight up or down stops along the ray.
                private _nh = [_n select 0, _n select 1, 0];
                _nh = if (vectorMagnitude _nh < 0.01) then { _ray vectorMultiply -1 } else { vectorNormalized _nh };
                private _allowed = (((_p vectorDiff _pos) vectorDotProduct _nh) - AGH_KEEP_OUT) max 0;
                private _into = -(_sh vectorDotProduct _nh);
                if (_into > _allowed) then {
                    private _undo = _nh vectorMultiply (_into - _allowed);
                    _sh = _sh vectorAdd _undo;
                    _step = _step vectorAdd _undo;
                    private _vInto = -(_v vectorDotProduct _nh);
                    if (_vInto > 0) then { _v = _v vectorAdd (_nh vectorMultiply _vInto) };
                };
            };
        } forEach (lineIntersectsSurfaces [_from, _p vectorAdd (_ray vectorMultiply _reach), _unit, _ignore, true, 2, "GEOM", "VIEW"]);
    } forEach ([[_dir], _rays] select (_h == AGH_SIDE_RAYS_AT));
} forEach AGH_BODY_HEIGHTS;
[_step, _v]
