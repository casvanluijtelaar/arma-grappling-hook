// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason] call agh_fnc_holdEnd, on the climber's machine: ends the hold. "letGo" and "removed" (the
// rope came down) release the unit with the swing's velocity, mid-swing included, and the engine's fall takes
// it from there (CLB-02); "ground" leaves it standing; "down" only lets go, so the engine takes the body
// (CLB-05); "over" leaves the unit to the climb over (agh_fnc_climbOverMove). The server is told, except
// when it removed the rope itself or granted the climb over, which freed the rope.
#include "..\script_component.hpp"

params ["_unit", "_reason"];
if (isNil "agh_climb_hold") exitWith {};
private _m = agh_climb_hold;
agh_climb_hold = nil;
removeMissionEventHandler ["EachFrame", agh_climb_eh];
agh_climb_eh = nil;
_unit setVariable ["agh_climbState", ["OFF", "CLIMBING_OVER"] select (_reason isEqualTo "over")];
// The unit leaves the helper where it hangs, its feet on the helper's origin, and the helper goes (C3).
private _helper = _m getOrDefault ["helper", objNull];
private _at = [getPosASL _unit, getPosASL _helper] select (!isNull _helper);
detach _unit;
deleteVehicle _helper;
_unit setPosASL _at;

switch (_reason) do {
    case "letGo";
    case "removed": {
        _unit switchMove [""];
        _unit setVelocity (_m get "vel");
    };
    case "ground": {
        _unit switchMove [""];
        _unit setVelocity [0, 0, 0];
    };
};

private _anchor = _m get "anchor";
if (!(_reason in ["removed", "over"]) && {!isNull _anchor}) then {
    [_unit, _reason] remoteExecCall ["agh_fnc_srvLeave", 2];
};
