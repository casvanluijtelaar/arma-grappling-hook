// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] remoteExecCall ["agh_fnc_srvGetOn", 2]: the server's claim of a rope (PR-06), in one
// unscheduled step (AUTH-04). The unit must be alive and awake and in reach; the rope must be free. Only a unit that is
// on no rope asks, so a rope the server still has this one on is one whose leave never arrived: it is freed first,
// whatever becomes of the request (MP-02), and nobody but its own holder frees it so (AUTH-02). A second request
// sent before the answer to the first arrived is the one exception: until the holder's machine has reported its
// first height, for AGH_ASK_TWICE at most, it changes nothing. Refusals: outOfReach, taken. On success the unit is the holder, hanging, and its machine is told
// whether it got on from the top.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvGetOn", _this, [objNull, objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_anchor"];

if (isNull _anchor || {!(_anchor isKindOf "agh_anchor")} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvGetOn|%1", remoteExecutedOwner];
};
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {};
private _held = _unit getVariable ["agh_onRope", objNull];
if (isNull _held || {(_held getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) then { _held = objNull };
if (!isNull _held && {!(_held getVariable ["agh_rope_heard", false])} && {time - (_held getVariable ["agh_rope_heldAt", -1e9]) < AGH_ASK_TWICE}) exitWith {};
if (!isNull _held) then { [_held, objNull] call agh_fnc_setHolder };

private _reach = [_unit, _anchor] call agh_fnc_ropeReach;
if (_reach isEqualTo "") exitWith { [_unit, "refused", "outOfReach"] call agh_fnc_answer };
if !([_anchor] call agh_fnc_ropeIsFree) exitWith { [_unit, "refused", "taken"] call agh_fnc_answer };

[_anchor, _unit] call agh_fnc_setHolder;
// The length of rope above the hip the holder starts with, as the holder's machine sets it (agh_fnc_holdStart).
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
private _len = if (_reach isEqualTo "top") then { _lenTop } else {
    (((((([_anchor] call agh_fnc_ropeLine) select 0) select 2) - (((getPosASL _unit) select 2) + AGH_HIP_UP)) max _lenTop) min _lenMax)
};
[_anchor, _lenMax - _len] call agh_fnc_ropeSetHeight;
[_unit, "granted", [_anchor, _reach isEqualTo "top"]] call agh_fnc_answer;
