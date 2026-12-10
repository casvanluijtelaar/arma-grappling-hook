// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, heightOnRope] remoteExecCall ["agh_fnc_srvHeight", 2]: the holder's machine tells the server how high
// on the rope the holder is: the height of their hands above the lowest point the hands reach, which gives
// the length of rope above the hands (PR-07 step 5). The server keeps it for its holder (agh_fnc_ropeSetHeight).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvHeight", _this, [objNull, 0]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_height"];

private _anchor = _unit getVariable ["agh_onRope", objNull];
if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {};
[_anchor, _height] call agh_fnc_ropeSetHeight;
