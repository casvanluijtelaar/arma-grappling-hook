// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor, fromTop] call agh_fnc_holdStart, where the unit is local, once the server has granted the
// rope (AUTH-06): hangs the unit on the rope as a weight (CLB-14), at rest straight below the rope's top,
// at the point of the rope nearest its hands (HOLDING) or at the top (AT_TOP). The climber swings about the
// rope's top, AGH_SWING_OUT out over the drop from the anchor on the lip. The hands hang from AGH_TOP_DROP
// minus AGH_ROPE_HANDS_UP below the top down to where the feet reach the rope's bottom. One EachFrame
// handler on this machine runs the swing and moves the unit (C3, PERF-02). Shows the key hint (FB-04).
#include "..\script_component.hpp"

params ["_unit", "_anchor", "_fromTop"];
if (isNull _anchor || {!local _unit} || {!isNil "agh_climb_hold"}) exitWith {};

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom", "_facing"];
private _length = _anchor getVariable ["agh_length", 0];
private _ground = ((_top select 2) - _length) < (_bottom select 2) + 0.01;
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
private _len = [((((_top select 2) - (((getPosASL _unit) select 2) + AGH_ROPE_HANDS_UP)) max _lenTop) min _lenMax), _lenTop] select _fromTop;
private _out = [sin _facing, cos _facing, 0];

agh_climb_hold = createHashMapFromArray [
    ["unit", _unit], ["anchor", _anchor], ["top", (getPosASL _anchor) vectorAdd (_out vectorMultiply AGH_SWING_OUT)], ["facing", _facing], ["out", _out],
    ["ground", _ground], ["lenTop", _lenTop], ["lenMax", _lenMax], ["len", _len], ["lenRate", 0],
    ["hands", ((getPosASL _anchor) vectorAdd (_out vectorMultiply AGH_SWING_OUT)) vectorAdd [0, 0, -_len]], ["vel", [0, 0, 0]],
    ["input", "none"], ["side", "none"], ["sideDir", [0, 0, 0]], ["sideMax", 0],
    ["pushing", false], ["pushAt", -1], ["menuSide", []], ["menuSlide", false],
    ["state", ""], ["sentLen", -1e9], ["sentAt", -1], ["sentState", ""],
    ["stamina", getStamina _unit], ["tired", false],
    ["wall", -1], ["lookAt", -1], ["stepTop", false], ["slowSince", -1], ["atRest", false],
    ["over", false]
];
_unit setDir (_facing + 180);
agh_climb_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_holdFrame }];
call agh_fnc_holdFrame;
[_unit] call agh_fnc_keyHint;
