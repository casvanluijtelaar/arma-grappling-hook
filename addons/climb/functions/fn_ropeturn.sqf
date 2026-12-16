// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, degrees] call agh_fnc_ropeTurn, on the climber's machine: turns the climber on the rope by degrees,
// clockwise seen from above (CLB-03). The climber turns about the rope in their hands: the hands stay on the
// rope and the body, behind them, goes round it, as far as the whole circle. The body is the keep-out's, from
// the hands' line back to the unit's origin at the feet, the hips and the hands (agh_fnc_keepOut, CLB-14). A
// turn is taken when the body it leads to lies no closer than the keep-out to any surface: along the body and
// the keep-out beyond its back, and from its back the keep-out at 45 and 90 degrees to each side, so a body
// side on to a face, or turned past it, is held off the face as well as one that turns its back into it. A
// turn that would bring the body closer is refused, unless the body is already closer and the turn takes it
// further off. So at rest against the face a climber turns until side on to it, and swung out from it, all the
// way round (CLB-14). Not on the grapple gun's line. Returns the turn now, in degrees from facing the face.
#include "..\script_component.hpp"

params ["_unit", "_deg"];
if (isNil "agh_climb_hold" || { (agh_climb_hold get "unit") isNotEqualTo _unit } || { agh_climb_hold getOrDefault ["line", false] }) exitWith { 0 };
private _m = agh_climb_hold;
private _turn = _m getOrDefault ["turn", 0];
if (abs _deg < 0.001) exitWith { _turn };

private _front = (_m get "hands") vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
// The room the body has at a turn: the least distance from the body to a surface, up to the keep-out.
private _room = {
    params ["_t"];
    private _a = (_m get "facing") + 180 + _t;
    private _face = [sin _a, cos _a, 0];
    private _back = _face vectorMultiply -1;
    private _bx = _back select 0;
    private _by = _back select 1;
    private _sides = [[(_bx - _by) * 0.70711, (_bx + _by) * 0.70711, 0], [(_bx + _by) * 0.70711, (_by - _bx) * 0.70711, 0], [-_by, _bx, 0], [_by, -_bx, 0]];
    private _least = AGH_KEEP_OUT;
    {
        private _f = _front vectorAdd [0, 0, _x];
        private _b = _f vectorAdd (_back vectorMultiply AGH_ROPE_HANDS_OUT);
        // Along the body from the hands' line, clear of the held rope there, to the keep-out beyond its back.
        {
            _x params ["_pos", "", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                _least = _least min (((_pos vectorDiff _b) vectorDotProduct _back) max -1);
            };
        } forEach (lineIntersectsSurfaces [_f vectorAdd (_back vectorMultiply AGH_ROPE_CLEAR), _b vectorAdd (_back vectorMultiply AGH_KEEP_OUT), _unit, objNull, true, 2, "GEOM", "VIEW"]);
        // From the back, to each side.
        {
            private _hit = lineIntersectsSurfaces [_b, _b vectorAdd (_x vectorMultiply AGH_KEEP_OUT), _unit, objNull, true, 2, "GEOM", "VIEW"];
            {
                _x params ["_pos", "", "_obj"];
                if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _least = _least min (_pos distance _b) };
            } forEach _hit;
        } forEach _sides;
    } forEach AGH_BODY_HEIGHTS;
    _least
};

private _to = _turn + _deg;
private _new = [_to] call _room;
if (_new < AGH_KEEP_OUT - 0.001 && { _new <= ([_turn] call _room) + 0.001 }) exitWith { _turn };

// Kept between -180 and 180 degrees from facing the face.
_to = ((_to + 540) mod 360) - 180;
_m set ["turn", _to];
_to
