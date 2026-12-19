// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason] call agh_fnc_footEnd, on the holder's machine: ends the hold on foot. "letGo" and "vehicle" tell the
// server, which frees the rope (GUN-02, PR-09); "rope" and "caught" leave the unit to the hold on the rope that
// takes over; "freed", "down" and "again" end it here alone, the server having freed the rope or being about to.
#include "..\script_component.hpp"

params ["_unit", "_reason"];
if (isNil "agh_foot_hold") exitWith {};
private _f = agh_foot_hold;
agh_foot_hold = nil;
removeMissionEventHandler ["EachFrame", agh_foot_eh];
agh_foot_eh = nil;
if (_reason in ["letGo", "vehicle", "freed", "down"]) then { _unit setVariable ["agh_climbState", "OFF"] };
if (_reason in ["letGo", "vehicle"]) then { [_unit, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2] };
["agh_onFootEnd", [_unit, _f get "anchor", _reason]] call CBA_fnc_localEvent;
