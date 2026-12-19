// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor, length] call agh_fnc_footStart, where the unit is local: the unit holds the rope on foot, ON_FOOT,
// tied at the length on foot (GUN-02, CLB-16, C19): the shooter whose hook caught, once the server has made them
// its holder, or a climber whose feet came down on solid ground. The game's own movement moves them; one
// EachFrame handler on this machine holds them back at the length and catches their fall (agh_fnc_footFrame).
#include "..\script_component.hpp"

params ["_unit", "_anchor", "_length"];
if (isNull _anchor || { !local _unit } || { !isNil "agh_climb_hold" }) exitWith {};
if (!isNil "agh_foot_hold") then { [_unit, "again"] call agh_fnc_footEnd };

private _facing = _anchor getVariable ["agh_facing", 0];
private _out = [sin _facing, cos _facing, 0];
agh_foot_hold = createHashMapFromArray [
    ["unit", _unit], ["anchor", _anchor], ["len", _length], ["out", _out],
    ["top", (getPosASL _anchor) vectorAdd (_out vectorMultiply AGH_HANG_OUT)], ["want", ""], ["at", time]
];
_unit setVariable ["agh_climbState", "ON_FOOT"];
agh_foot_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_footFrame }];
["agh_onFootStart", [_unit, _anchor, _length]] call CBA_fnc_localEvent;
