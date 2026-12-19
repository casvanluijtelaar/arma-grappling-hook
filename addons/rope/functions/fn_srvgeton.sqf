// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] remoteExecCall ["agh_fnc_srvGetOn", 2]: the server's claim of a rope (PR-06), in one
// unscheduled step (AUTH-04). The unit must be alive and awake, on no other rope, and in reach; the rope
// must be free, but to the holder on foot of it, who hangs from it then (GUN-02). Refusals: outOfReach, taken. On
// success the unit is the holder, hanging, and its machine is told whether it got on from the top.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvGetOn", _this, [objNull, objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_anchor"];

if (isNull _anchor || {!(_anchor isKindOf "agh_anchor")} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvGetOn|%1", remoteExecutedOwner];
};
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {};
private _held = _unit getVariable ["agh_onRope", objNull];
// A holder on foot of this rope gets on it from where they stand, as PR-06 allows (GUN-02, CLB-16).
private _foot = _held isEqualTo _anchor && { (_anchor getVariable ["agh_holder", objNull]) isEqualTo _unit } && { _anchor getVariable ["agh_onFoot", false] };
if (!_foot && { !isNull _held } && {(_held getVariable ["agh_holder", objNull]) isEqualTo _unit}) exitWith {};

private _reach = [_unit, _anchor] call agh_fnc_ropeReach;
if (_reach isEqualTo "") exitWith { [_unit, "refused", "outOfReach"] call agh_fnc_answer };
if (!_foot && { !([_anchor] call agh_fnc_ropeIsFree) }) exitWith { [_unit, "refused", "taken"] call agh_fnc_answer };

[_anchor, _unit] call agh_fnc_setHolder;
// The length of rope above the hip the holder starts with, as the holder's machine sets it (agh_fnc_holdStart).
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
private _len = if (_reach isEqualTo "top") then { _lenTop } else {
    (((((([_anchor] call agh_fnc_ropeLine) select 0) select 2) - (((getPosASL _unit) select 2) + AGH_HIP_UP)) max _lenTop) min _lenMax)
};
[_anchor, _lenMax - _len] call agh_fnc_ropeSetHeight;
[_unit, "granted", [_anchor, _reach isEqualTo "top"]] call agh_fnc_answer;
