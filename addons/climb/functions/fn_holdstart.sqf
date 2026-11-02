// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor, fromTop] call agh_fnc_holdStart, where the unit is local, once the server has granted the
// rope (AUTH-06): holds the unit on the rope's line, at the nearest point (HOLDING) or at the top (AT_TOP).
// The feet run from the rope's bottom to AGH_TOP_DROP below the anchor. One EachFrame handler on this
// machine moves the unit (C3, PERF-02).
#include "..\script_component.hpp"

params ["_unit", "_anchor", "_fromTop"];
if (isNull _anchor || {!local _unit} || {!isNil "agh_climb_hold"}) exitWith {};

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom", "_facing"];
private _topZ = (_top select 2) - AGH_TOP_DROP;
private _bottomZ = (_bottom select 2) min _topZ;
private _ground = ((_top select 2) - (_anchor getVariable ["agh_length", 0])) < (_bottom select 2) + 0.01;
private _z = [(((getPosASL _unit) select 2) max _bottomZ) min _topZ, _topZ] select _fromTop;

// The unit hangs out from the line, facing the face.
private _out = [0.3 * sin _facing, 0.3 * cos _facing, 0];
agh_climb_hold = createHashMapFromArray [
    ["unit", _unit], ["anchor", _anchor], ["line", [_top select 0, _top select 1, 0] vectorAdd _out],
    ["topZ", _topZ], ["bottomZ", _bottomZ], ["ground", _ground], ["z", _z], ["vz", 0], ["input", "none"],
    ["state", ""], ["sentZ", -1e9], ["sentAt", -1]
];
_unit setDir (_facing + 180);
agh_climb_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_holdFrame }];
call agh_fnc_holdFrame;
