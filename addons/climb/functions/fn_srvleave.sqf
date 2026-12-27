// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, "letGo" | "ground" | "down" | "moved"] remoteExecCall ["agh_fnc_srvLeave", 2]: the holder's machine tells the
// server the holder has left the rope (PR-07 step 4, PR-09). The server frees the rope.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvLeave", _this, [objNull, ""]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_reason"];

if !(_reason in ["letGo", "ground", "down", "moved"]) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLeave|%1", remoteExecutedOwner];
};
private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
[_anchor, objNull] call agh_fnc_setHolder;
