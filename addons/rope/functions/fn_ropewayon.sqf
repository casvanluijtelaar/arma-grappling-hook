// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_ropeWayOn: the way onto a rope from where the unit stands, [part, from the top, length of
// rope above the hip it begins with], or [] with no part of it in reach (04-functional-requirements.md, section 1;
// CLB-13). A part is in reach from its top for a unit on it, within AGH_REACH_TOP across the ground of its edge, the edge
// no more than AGH_REACH_BELOW below the feet and no higher over them than the room to climb over is high, as a parapet's
// is, with nothing a rope lies over in the way up over that edge and out to where they hang; and along it within
// AGH_REACH of the feet, with nothing such between the hip and where it hangs. Of several it is the nearest whose way
// on lies less than 90 degrees from the way the unit faces: out over the drop from a top, in toward the wall else. A
// unit that faces none gets the nearest.
#include "..\script_component.hpp"

params ["_unit", "_anchor"];
private _pos = getPosASL _unit;
if !([_pos, _anchor] call agh_fnc_ropeNear) exitWith { [] };
private _hip = _pos vectorAdd [0, 0, AGH_HIP_UP];
private _dir = vectorDir _unit;
private _solid = [];
private _past = [];
// Whether nothing a rope lies over is on the line through the points.
private _clear = {
    private _free = true;
    for "_k" from 1 to (count _this - 1) do {
        if (_free && { ([_this select (_k - 1), _this select _k, _unit, _solid, _past] call agh_fnc_layPast) isNotEqualTo [] }) then { _free = false };
    };
    _free
};
private _ways = [];
{
    private _edge = _x select 0;
    private _i = _forEachIndex;
    private _part = [_anchor, _i] call agh_fnc_ropePart;
    private _out = _part get "out";
    private _r = _edge vectorDiff _pos;
    if (_edge distance2D _pos <= AGH_REACH_TOP && { _r vectorDotProduct _out >= -AGH_REACH_PAST } && { _r select 2 >= -AGH_REACH_BELOW } && { _r select 2 <= agh_roomHeight }) then {
        private _over = (_hip select 2) max ((_edge select 2) + AGH_REACH_OVER);
        private _hang = [_part, _part get "lenTop"] call agh_fnc_ropeAt;
        if ([_hip, [_hip select 0, _hip select 1, _over], [_hang select 0, _hang select 1, _over], _hang] call _clear) then {
            _ways pushBack [parseNumber (_dir vectorDotProduct _out <= 0.01), _edge distance2D _pos, _i, true, _part get "lenTop"];
            continue;
        };
    };
    // On a top at the edge or just below it, the part hangs down on its other side.
    if (_r select 2 < agh_roomHeight) then { continue };
    private _corners = _anchor getVariable "agh_corners";
    private _a = (_part get "first") min (_part get "last");
    private _off = [_pos, _corners select [_a, abs ((_part get "first") - (_part get "last")) + 1]] call agh_fnc_ropeOff;
    if (_off > AGH_REACH) then { continue };
    private _way = _part get "way";
    private _along = _part get "along";
    private _k = _way findIf { _x select 2 <= _hip select 2 };
    if (_k == 0) then { continue };
    private _len = _along select -1;
    if (_k > 0) then {
        private _z = (_way select (_k - 1)) select 2;
        _len = (_along select (_k - 1)) + ((_along select _k) - (_along select (_k - 1))) * (_z - (_hip select 2)) / (0.001 max (_z - ((_way select _k) select 2)));
    };
    _len = _len max (_part get "lenTop") min (_part get "lenMax");
    if ([_hip, [_part, _len] call agh_fnc_ropeAt] call _clear) then {
        _ways pushBack [parseNumber (_dir vectorDotProduct _out >= -0.01), _off, _i, false, _len];
    };
} forEach (_anchor getVariable ["agh_parts", []]);
if (_ways isEqualTo []) exitWith { [] };
_ways sort true;
(_ways select 0) select [2, 3]
