// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason] call agh_fnc_holdEnd, on the climber's machine: ends the hold. "letGo" and "removed" (the
// rope came down) release the unit with the velocity it had; "ground" leaves it standing; "down" only lets
// go, so the engine takes the body (CLB-05). The server is told, except when it removed the rope itself.
#include "..\script_component.hpp"

params ["_unit", "_reason"];
if (isNil "agh_climb_hold") exitWith {};
private _m = agh_climb_hold;
agh_climb_hold = nil;
removeMissionEventHandler ["EachFrame", agh_climb_eh];
agh_climb_eh = nil;
_unit setVariable ["agh_climbState", "OFF"];

switch (_reason) do {
    case "letGo";
    case "removed": {
        _unit switchMove [""];
        _unit setVelocity [0, 0, _m get "vz"];
    };
    case "ground": {
        _unit switchMove [""];
        _unit setVelocity [0, 0, 0];
    };
};

private _anchor = _m get "anchor";
if (_reason isNotEqualTo "removed" && {!isNull _anchor}) then {
    [_unit, _reason] remoteExecCall ["agh_fnc_srvLeave", 2];
};
