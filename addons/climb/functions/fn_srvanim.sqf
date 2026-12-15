// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, move] remoteExecCall ["agh_fnc_srvAnim", 2], from the unit's own machine: shows the unit in the move
// on the server and on every other machine (agh_fnc_clAnim), and, for a rope state, on those that join later
// too, while the server has the unit holding a rope or a line. A move the mod does not show is refused
// (agh_fnc_animOk, AUTH-03); a state the climber leaves the rope in clears the rope state kept for those who
// join later, as does the server freeing the hold however it ends (agh_fnc_setHolder), so a climber who goes
// down, dies or climbs over leaves no rope state for a later joiner.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvAnim", _this, [objNull, ""]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_move"];
if !([_move] call agh_fnc_animOk) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvAnim|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
// A unit that is dead or down is left to the game's own body (CLB-05), and keeps no rope state for later joiners.
if (!alive _unit || { !(lifeState _unit in ["HEALTHY", "INJURED"]) }) exitWith { remoteExecCall ["", netId _unit] };
if (!local _unit) then { _unit switchMove [_move] };
private _to = [-2, -(owner _unit)];
if (((toLowerANSI _move) select [0, 9]) isEqualTo "agh_rope_" && { !isNull (_unit getVariable ["agh_onRope", objNull]) }) then {
    [_unit, _move] remoteExecCall ["agh_fnc_clAnim", _to, _unit];
} else {
    [_unit, _move] remoteExecCall ["agh_fnc_clAnim", _to];
    remoteExecCall ["", netId _unit];
};
