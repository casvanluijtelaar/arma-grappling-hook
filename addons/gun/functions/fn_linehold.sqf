// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, line] call agh_fnc_lineHold, where the unit is local, from agh_fnc_holdStart once the server has put
// the unit on its grapple gun's line (PR-03 step 6, AUTH-06): the unit is ON_LINE where it fired from, HOLDING,
// hung from a helper this machine moves along the line as on a rope (C3), facing the face the line runs up. The
// hold is agh_climb_hold, as on a rope, with "line" true: its length is the way along the line from the top,
// 0 at AT_TOP, to where they fired from. The line does not swing, and walking the wall, push off and stepping
// off beside it do nothing (CLB-14, GUN-02). One EachFrame handler runs agh_fnc_lineFrame. Shows the key hint
// of the line (FB-04).
#include "..\script_component.hpp"

params ["_unit", "_line"];
([_line] call agh_fnc_lineGeom) params ["", "_top", "_bottom", "_out", "_facing"];
private _l = _top distance _bottom;
private _u = if (_l < 0.01) then { [0, 0, 0] } else { (_bottom vectorDiff _top) vectorMultiply (1 / _l) };

agh_climb_hold = createHashMapFromArray [
    ["unit", _unit], ["anchor", _line], ["line", true], ["top", _top], ["bottom", _bottom], ["along", _u],
    ["facing", _facing], ["out", _out], ["ground", true], ["lenTop", 0], ["lenMax", _l], ["len", _l], ["lenRate", 0],
    ["hands", _bottom], ["vel", [0, 0, 0]],
    ["input", "none"], ["side", "none"], ["sideDir", [0, 0, 0]], ["sideMax", 0],
    ["pushing", false], ["pushAt", -1], ["menuSide", []], ["menuSlide", false],
    ["state", ""], ["stamina", getStamina _unit], ["tired", false],
    ["wall", -1], ["lookAt", -1], ["stepTop", false], ["slowSince", -1], ["atRest", false], ["over", false]
];
_unit setDir (_facing + 180);
private _helper = createVehicle ["agh_climbHelper", ASLToAGL (getPosASL _unit), [], 0, "CAN_COLLIDE"];
_helper allowDamage false;
_helper setDir (_facing + 180);
_helper setPosASL (getPosASL _unit);
_unit attachTo [_helper, [0, 0, 0]];
_unit attachTo [_helper, (_helper vectorWorldToModel ((getPosASL _unit) vectorDiff (getPosASL _helper))) vectorMultiply -1];
agh_climb_hold set ["helper", _helper];
[_unit, _helper] remoteExecCall ["agh_fnc_srvHideHelper", 2];
agh_climb_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_lineFrame }];
call agh_fnc_lineFrame;
[_unit, true] call agh_fnc_keyHint;
