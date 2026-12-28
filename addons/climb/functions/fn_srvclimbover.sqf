// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] remoteExecCall ["agh_fnc_srvClimbOver", 2]: the holder asks to climb over (PR-08). At the top, as
// the server has the holder's length of rope above the hip, the server runs the room check above the
// edge their part of the rope hangs over, at the anchor or anywhere on the rope (CLB-08, CLB-13). Elsewhere on the
// rope it finds a top within the reach to step off of the holder's feet as the server has them, the way a placement
// does, and runs the room check above its lip (CLB-15, AUTH-06). Without room: refused noRoom, and the holder stays.
// With no top in reach: nothing. Granted: the rope is freed, and the holder's machine moves the holder over the lip
// (agh_fnc_climbOverMove).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvClimbOver", _this, [objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {};

private _lip = [];
private _inward = 0;
private _part = [_anchor] call agh_fnc_ropePart;
if (count _part == 0) exitWith {};
private _edge = (_anchor getVariable "agh_corners") select (_part get "first");
if ((_part get "lenMax") - (_anchor getVariable ["agh_rope_height", 0]) <= (_part get "lenTop") + 0.15) then {
    _lip = _edge;
    _inward = ((_part get "facing") + 180) mod 360;
} else {
    ([_unit] call agh_fnc_findStepTop) params ["_found", "_l", "_in"];
    if (_found) then {
        // The climber hangs against the face the rope runs down, so the lip beside them lies closer to that
        // face than half the room width. The room is checked, and the climber ends, half the room width
        // and 0.02 m out from the face along the lip: the face is not in the way of a step off beside it.
        private _out = _part get "out";
        private _off = (_l vectorDiff _edge) vectorDotProduct _out;
        private _need = (agh_roomWidth / 2) + 0.02 - _off;
        if (_need > 0) then { _l = _l vectorAdd (_out vectorMultiply _need) };
        _lip = _l;
        _inward = _in;
    };
};
if (_lip isEqualTo []) exitWith {};

([_lip, _inward, _unit] call agh_fnc_roomCheck) params ["_clear", "_end"];
if (!_clear) exitWith { [_unit, "refused", "noRoom"] call agh_fnc_answer };
[_anchor, objNull] call agh_fnc_setHolder;
[_unit, "climbOver", [_lip, _end, _inward]] call agh_fnc_answer;
