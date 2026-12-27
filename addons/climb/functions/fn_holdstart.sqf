// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor, fromTop] call agh_fnc_holdStart, where the unit is local, once the server has granted the
// rope (AUTH-06): hangs the unit on the rope by the hip as a weight (CLB-14), at the point of the rope nearest its
// hip (HOLDING) or at the top (AT_TOP), at rest straight below the rope's top. The climber swings about
// the rope's top, AGH_HANG_OUT out over the drop from the anchor on the lip. The hip hangs from AGH_TOP_DROP
// minus AGH_HIP_UP below the top down to where the feet reach the rope's bottom. One EachFrame
// handler on this machine runs the swing and moves the unit itself (C3, PERF-02). Shows the key hint (FB-04).
#include "..\script_component.hpp"

params ["_unit", "_anchor", "_fromTop"];
if (isNull _anchor || {!local _unit}) exitWith {};
// The server grants a rope to a unit it had on another only once it has freed that one (agh_fnc_srvGetOn).
if (!isNil "agh_climb_hold" && {(agh_climb_hold get "unit") isEqualTo _unit} && {(agh_climb_hold get "anchor") isNotEqualTo _anchor}) then { [_unit, "removed"] call agh_fnc_holdEnd };
if (!isNil "agh_climb_hold") exitWith {};

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom", "_facing"];
private _length = _anchor getVariable ["agh_length", 0];
// The rope reaches the ground when it is longer than the drop to its bottom, the spare length coiled there;
// a rope that ends in the air has its bottom at its end, the top less its length.
private _ground = ((_top select 2) - _length) < (_bottom select 2) - 0.01;
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
private _len = [((((_top select 2) - (((getPosASL _unit) select 2) + AGH_HIP_UP)) max _lenTop) min _lenMax), _lenTop] select _fromTop;
private _out = [sin _facing, cos _facing, 0];
// A get on hangs the climber at rest straight below the rope's top.
private _hang = (getPosASL _anchor) vectorAdd (_out vectorMultiply AGH_HANG_OUT) vectorAdd [0, 0, -_len];
private _vel = [0, 0, 0];

agh_climb_hold = createHashMapFromArray [
    ["unit", _unit], ["anchor", _anchor], ["top", (getPosASL _anchor) vectorAdd (_out vectorMultiply AGH_HANG_OUT)], ["facing", _facing], ["out", _out],
    ["ground", _ground], ["lenTop", _lenTop], ["lenMax", _lenMax], ["len", _len], ["lenRate", 0],
    ["hang", _hang], ["vel", _vel],
    ["input", "none"], ["side", "none"], ["sideDir", [0, 0, 0]], ["sideMax", 0],
    ["pushing", false], ["pushAt", -1], ["menuSide", []], ["menuSlide", false],
    ["state", ""], ["sentLen", -1e9], ["sentAt", -1], ["sentState", ""],
    ["tired", false],
    ["wall", -1], ["wallAt", -1], ["onWall", true], ["turn", 0], ["turnMax", AGH_TURN_MAX], ["poseTurn", 0], ["drawOut", 0], ["lookAt", -1], ["lookFrom", 0], ["stepTop", false], ["slowSince", -1], ["atRest", false],
    ["over", false], ["feetSkip", [(getPosASL _unit) select 2, (getPosASL _unit) select 2]]
];
_unit setDir (_facing + 180);
// The swing moves the unit itself each frame, attached to nothing, so the player's own mouse and keys aim,
// turn, switch weapons and open the scroll menu on the rope (C3, agh_fnc_holdMove).
agh_climb_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_holdFrame }];
call agh_fnc_holdFrame;
[_unit] call agh_fnc_keyHint;
