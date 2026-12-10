// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] remoteExecCall ["agh_fnc_srvClimbOver", 2]: the holder asks to climb over (PR-08). At the top, as
// the server has the holder's length of rope above the hands, the server runs the room check above the
// anchor's lip (CLB-08). Elsewhere on the rope it finds a top within the reach to step off of the holder's
// feet as the server has them, the way a placement does, and runs the room check above its lip (CLB-15,
// AUTH-06). On the grapple gun's line, only at the top (GUN-02). Without room: refused noRoom, and the holder
// stays. With no top in reach: nothing. Granted: the rope is freed, or the line reels in (GUN-03), and the
// holder's machine moves the holder over the lip (agh_fnc_climbOverMove).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvClimbOver", _this, [objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {};

private _lip = [];
private _inward = 0;
if (_anchor isKindOf "agh_line_anchor") then {
    // On the grapple gun's line, only at the top: the server has the rider's feet within the range tolerance,
    // 1.5 m, of where they hang at the top (GUN-02, AUTH-06).
    ([_anchor] call agh_fnc_lineGeom) params ["", "_top", "", "_out", "_facing"];
    private _feet = (_top vectorAdd (_out vectorMultiply AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
    if (((getPosASL _unit) distance _feet) <= 1.5) then {
        _lip = getPosASL _anchor;
        _inward = (_facing + 180) mod 360;
    };
} else {
    ([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
    private _len = _lenMax - (_anchor getVariable ["agh_rope_height", 0]);
    if (_len <= _lenTop + 0.15) then {
        _lip = getPosASL _anchor;
        _inward = ((_anchor getVariable ["agh_facing", 0]) + 180) mod 360;
    } else {
        ([_unit] call agh_fnc_findStepTop) params ["_found", "_l", "_in"];
        if (_found) then {
            // The climber hangs against the face the rope runs down, so the lip beside them lies closer to that
            // face than half the room width. The room is checked, and the climber ends, half the room width
            // and 0.02 m out from the face along the lip: the face is not in the way of a step off beside it.
            private _facing = _anchor getVariable ["agh_facing", 0];
            private _out = [sin _facing, cos _facing, 0];
            private _off = (_l vectorDiff (getPosASL _anchor)) vectorDotProduct _out;
            private _need = (agh_roomWidth / 2) + 0.02 - _off;
            if (_need > 0) then { _l = _l vectorAdd (_out vectorMultiply _need) };
            _lip = _l;
            _inward = _in;
        };
    };
};
if (_lip isEqualTo []) exitWith {};

([_lip, _inward, _unit] call agh_fnc_roomCheck) params ["_clear", "_end"];
if (!_clear) exitWith { [_unit, "refused", "noRoom"] call agh_fnc_answer };
[_anchor, objNull] call agh_fnc_setHolder;
[_unit, "climbOver", [_lip, _end, _inward]] call agh_fnc_answer;
