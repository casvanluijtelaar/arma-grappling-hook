// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, heightOnRope] remoteExecCall ["agh_fnc_srvHeight", 2]: the holder's machine tells the server how high
// on their part of the rope the holder is: the length of rope from their hip down to the lowest point the hip reaches,
// which gives the length of rope above the hip (PR-07 step 5). The server keeps it for its holder (agh_fnc_ropeSetHeight).
// A height outside the part, below its lowest point or above its top by more than 0.05 m, or not a finite
// number, is a value no client of the mod sends: the server checks it before using it and drops it, logged
// once (AUTH-03), rather than clamping it to the rope.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvHeight", _this, [objNull, 0]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_height"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
private _part = [_anchor] call agh_fnc_ropePart;
if (!finite _height || {_height < -0.05} || {_height > (_part getOrDefault ["lenMax", 0]) - (_part getOrDefault ["lenTop", 0]) + 0.05}) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvHeight|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
_anchor setVariable ["agh_rope_heard", true];
[_anchor, _height] call agh_fnc_ropeSetHeight;
