// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, heightOnRope] remoteExecCall ["agh_fnc_srvHeight", 2]: the holder's machine tells the server how high
// on the rope the holder is: the height of their hands above the lowest point the hands reach, which gives
// the length of rope above the hands (PR-07 step 5). The server keeps it for its holder (agh_fnc_ropeSetHeight).
// A height outside the rope, below its lowest point or above its top by more than 0.05 m, or not a finite
// number, is a value no client of the mod sends: the server checks it before using it and drops it, logged
// once (AUTH-03), rather than clamping it to the rope.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvHeight", _this, [objNull, 0]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_height"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
// A rider of the grapple gun's line reports no height: the server reads the rider where it has them (GUN-02).
if (_anchor isKindOf "agh_line_anchor") exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvHeight|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
if (!finite _height || {_height < -0.05} || {_height > _lenMax - _lenTop + 0.05}) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvHeight|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
[_anchor, _height] call agh_fnc_ropeSetHeight;
