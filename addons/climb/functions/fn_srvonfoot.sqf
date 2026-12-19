// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, length] remoteExecCall ["agh_fnc_srvOnFoot", 2]: the holder's machine tells the server its climber's feet
// came down on solid ground and they stand on it, tied at the length of rope above their hip given (CLB-16, C19).
// The server makes them its holder on foot at that length. It counts only from the rope's holder hanging from it,
// and a length outside the rope by more than the range tolerance is a value no client of the mod sends: dropped
// and logged once (AUTH-03, AUTH-06).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvOnFoot", _this, [objNull, 0]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_len"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
if (isNull _anchor || { (_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit } || { _anchor getVariable ["agh_onFoot", false] }
    || { !finite _len } || { _len < 0 } || { _len > (_anchor getVariable ["agh_length", 0]) + 1.5 }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvOnFoot|%1", _sender];
};
[_anchor, _unit, _len] call agh_fnc_setHolder;
