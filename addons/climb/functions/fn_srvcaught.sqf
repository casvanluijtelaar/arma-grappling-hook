// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, length] remoteExecCall ["agh_fnc_srvCaught", 2]: the holder on foot's machine tells the server the rope
// caught their fall at the length of rope above the hip given (GUN-02, C19): the ordinary get on, at that length.
// It counts only from the rope's holder on foot, and a length past the length on foot and the range tolerance is
// a value no client of the mod sends: dropped and logged once (AUTH-03, AUTH-06).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvCaught", _this, [objNull, 0]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_len"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
if (isNull _anchor || { (_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit } || { !(_anchor getVariable ["agh_onFoot", false]) }
    || { !finite _len } || { _len > (_anchor getVariable ["agh_foot_len", 0]) + 1.5 }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvCaught|%1", _sender];
};
[_anchor, _unit] call agh_fnc_setHolder;
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
[_anchor, _lenMax - ((_len max _lenTop) min _lenMax)] call agh_fnc_ropeSetHeight;
