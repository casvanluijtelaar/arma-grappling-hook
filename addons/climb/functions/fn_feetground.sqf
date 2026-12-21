// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, feetASL] call agh_fnc_feetGround, on the climber's machine, in a frame the climber moves down or swings:
// whether there is solid ground under the feet to go onto them on (CLB-16; section 1 of 04, "Ground under the
// feet"): a surface within AGH_FEET_GROUND below the feet, found by one ray down, at least as level as the top-normal
// setting, on terrain or a static object, other than the ground at the rope's foot that ends a climb (CLB-07), with
// room above it for the crouch of the room check (CLB-08). The room is looked at once for each surface found.
// The surface the climber got on from stays skipped until their hip has moved 0.5 m up or down from where they got
// on, so a get on at the edge of a balcony does not stand them up on it again. Returns [found, surfaceASL, crouch],
// crouch where there is room for the crouch alone, standing where there is room for the game's standing soldier.
#include "..\script_component.hpp"

params ["_m", "_feet"];
private _unit = _m get "unit";
private _notOurs = {
    private _o = _x select 2;
    isNull _o || { !(_o isKindOf "AllVehicles") && { !(_o isKindOf "agh_hook_holder") } && { ((getModelInfo _o) select 0) isNotEqualTo "rope.p3d" } && { !(((getModelInfo _o) select 0) in ["hook_bare.p3d", "hook_bare_fly.p3d"]) } }
};
private _hits = (lineIntersectsSurfaces [_feet vectorAdd [0, 0, 0.3], _feet vectorAdd [0, 0, -AGH_FEET_GROUND], _unit, objNull, true, 16, "GEOM", "VIEW"]) select _notOurs;
if (_hits isEqualTo []) exitWith { [false] };
(_hits select 0) params ["_at", "_normal", "_obj"];
if ((_normal select 2) < agh_edgeTopNormal) exitWith { [false] };
// The ground at the rope's foot ends the climb as CLB-07 says.
private _anchor = _m get "anchor";
if ((_m get "ground") && { abs ((_at select 2) - ((_anchor getVariable ["agh_bottomASL", [0, 0, -1e9]]) select 2)) < 0.3 }) exitWith { [false] };
_m getOrDefault ["feetSkip", []] params [["_skipZ", -1e9], ["_hipZ", 0]];
if (abs ((_at select 2) - _skipZ) < 0.3) exitWith {
    if (abs ((_feet select 2) - _hipZ) >= 0.5) then { _m set ["feetSkip", []] };
    [false]
};
private _out = _m get "out";
// Footing: the surface goes on, within 0.05 m of its height, 0.25 m toward the face or out from it, so the rail or
// rib of a wall a foot passes is not ground to stand on.
private _deep = [0.25, -0.25] findIf {
    private _p = _at vectorAdd (_out vectorMultiply _x);
    private _h = (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.05], _p vectorAdd [0, 0, -0.05], _unit, objNull, true, 16, "GEOM", "VIEW"]) select _notOurs;
    _h isNotEqualTo [] && { (((_h select 0) select 1) select 2) >= agh_edgeTopNormal }
};
if (_deep < 0) exitWith { [false] };
// And it goes on AGH_FOOT_EDGE out from the face from the feet: the game stands a soldier as much as 0.1 m out from
// where it is put, clear of what it is put against, and one stood at the very front of a ledge steps off it.
private _e = _at vectorAdd (_out vectorMultiply AGH_FOOT_EDGE);
private _he = (lineIntersectsSurfaces [_e vectorAdd [0, 0, 0.05], _e vectorAdd [0, 0, -0.05], _unit, objNull, true, 16, "GEOM", "VIEW"]) select _notOurs;
if (_he isEqualTo [] || { (((_he select 0) select 1) select 2) < agh_edgeTopNormal }) exitWith { [false] };
// And it goes on AGH_FOOT_SIDE along the face both ways, within 0.05 m of its height: a walk along the wall reaches
// a floor beside the rope at its side edge, and a soldier stood there falls past the edge into the floor. The walk
// goes on until the feet are that far onto it.
private _side = [-(_out select 1), _out select 0, 0];
if ([AGH_FOOT_SIDE, -AGH_FOOT_SIDE] findIf {
    private _p = _at vectorAdd (_side vectorMultiply _x);
    private _h = (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.05], _p vectorAdd [0, 0, -0.05], _unit, objNull, true, 16, "GEOM", "VIEW"]) select _notOurs;
    _h isEqualTo [] || { (((_h select 0) select 1) select 2) < agh_edgeTopNormal }
} >= 0) exitWith { [false] };
// The room above it, once for each surface.
private _key = [_obj, round ((_at select 2) * 10)];
private _seen = _m getOrDefault ["feetSeen", []];
if (_seen isNotEqualTo [] && { (_seen select 0) isEqualTo _key }) exitWith { [(_seen select 1) >= 0, _at, (_seen select 1) == 1] };
private _clear = {
    params ["_height"];
    ([[0, 0, 0], _side vectorMultiply 0.3, _side vectorMultiply -0.3] findIf {
        private _p = _at vectorAdd _x;
        ((lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.15], _p vectorAdd [0, 0, _height], _unit, objNull, true, 16, "GEOM", "VIEW"]) select _notOurs) isNotEqualTo []
    }) < 0
};
private _room = if !([agh_roomHeight] call _clear) then { -1 } else { [1, 0] select ([AGH_STAND_HEIGHT] call _clear) };
_m set ["feetSeen", [_key, _room]];
[_room >= 0, _at, _room == 1]
