// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, degrees] call agh_fnc_ropeTurn, on the climber's machine: turns the climber on the rope by degrees,
// clockwise seen from above (CLB-03). The climber turns about the rope in their hands: the hands stay on the
// rope and the body, behind them, goes round it, as far as the whole circle. A turn that would put the body
// closer than the keep-out to a surface behind the hands stops short of it, so at rest against the face a
// climber turns until side on to it, and swung out from it, all the way round (CLB-14). Not on the grapple
// gun's line. Returns the turn now, in degrees from facing the face.
#include "..\script_component.hpp"

params ["_unit", "_deg"];
if (isNil "agh_climb_hold" || { (agh_climb_hold get "unit") isNotEqualTo _unit } || { agh_climb_hold getOrDefault ["line", false] }) exitWith { 0 };
private _m = agh_climb_hold;
private _turn = _m getOrDefault ["turn", 0];
if (abs _deg < 0.001) exitWith { _turn };

private _to = _turn + _deg;
private _a = (_m get "facing") + 180 + _to;
private _face = [sin _a, cos _a, 0];
private _front = (_m get "hands") vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _helper = _m getOrDefault ["helper", objNull];
private _free = true;
{
    private _p = _front vectorAdd [0, 0, _x];
    private _from = _p vectorAdd (_face vectorMultiply -AGH_ROPE_CLEAR);
    private _to3 = _p vectorAdd (_face vectorMultiply -(AGH_ROPE_HANDS_OUT + AGH_KEEP_OUT));
    {
        _x params ["", "", "_obj"];
        if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _free = false };
    } forEach (lineIntersectsSurfaces [_from, _to3, _unit, _helper, true, 2, "GEOM", "VIEW"]);
} forEach AGH_BODY_HEIGHTS;
if (!_free) exitWith { _turn };

// Kept between -180 and 180 degrees from facing the face.
_to = ((_to + 540) mod 360) - 180;
_m set ["turn", _to];
_to
