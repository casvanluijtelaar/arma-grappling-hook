// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_addClimbActions, on a machine with a player: adds the scroll-menu actions of a player
// on a rope to the player's unit (CTL-02), each offered only while the unit is held on a rope and it can
// apply: let go; climb up below the top and climb down and slide above the bottom; climb over at the top or
// with a top within the reach to step off in reach (CLB-15); move left, move right and push off with a face
// within the wall reach, not at the top (CLB-11, CLB-12). A choice does what CTL-02 says: let go, climb over
// and push off act at once; climb up and climb down move 1 m; move left and move right walk the wall 1 m or
// until gravity holds the climber; slide slides until the bottom or a key. Run for each new player unit
// and once a second (C6). The mark on the unit, agh_climb_actions, is [unit, action ids], as for
// agh_fnc_addActions: it names the unit itself, because the engine hands a respawned unit the variables of
// the unit that died, and lists the ids, so actions a mission removed are added again (CTL-03, US-052). Let go is
// offered to a holder on foot too (GUN-02, CLB-16), and "Get on rope" to them by agh_fnc_addActions.
#include "..\script_component.hpp"

params ["_unit"];
(_unit getVariable ["agh_climb_actions", []]) params [["_owner", objNull], ["_ids", []]];
if (_owner isEqualTo _unit && {_ids isNotEqualTo []} && {private _have = actionIDs _unit; (_ids findIf { !(_x in _have) }) < 0}) exitWith {};
if (_owner isEqualTo _unit) then { { _unit removeAction _x } forEach _ids };
_ids = [];

private _on = "_this isEqualTo _target && {!isNil 'agh_climb_hold'} && {(agh_climb_hold get 'unit') isEqualTo _target}";
private _wall = " && {(agh_climb_hold get 'wall') >= 0} && {(agh_climb_hold get 'state') isNotEqualTo 'AT_TOP'}";
private _belowTop = " && {(agh_climb_hold get 'len') > (agh_climb_hold get 'lenTop') + 0.01}";
private _aboveEnd = " && {(agh_climb_hold get 'len') < (agh_climb_hold get 'lenMax') - 0.01}";

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionLetGo", {
    params ["_target"];
    [_target] call agh_fnc_letGo;
}, nil, 6, false, true, "", format ["(%1) || {%2}", _on, AGH_FOOT_COND]]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionClimbOver", {
    params ["_target"];
    [_target] call agh_fnc_climbOver;
}, nil, 5.9, false, true, "", _on + " && {(agh_climb_hold get 'state') isEqualTo 'AT_TOP' || {agh_climb_hold get 'stepTop'}}"]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionClimbUp", {
    params ["_target"];
    [_target, "up"] call agh_fnc_setClimbInput;
    if ((agh_climb_hold get "input") isEqualTo "up") then { agh_climb_hold set ["menuLen", (agh_climb_hold get "len") - 1] };
}, nil, 5.8, false, true, "", _on + _belowTop]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionClimbDown", {
    params ["_target"];
    [_target, "down"] call agh_fnc_setClimbInput;
    agh_climb_hold set ["menuLen", (agh_climb_hold get "len") + 1];
}, nil, 5.7, false, true, "", _on + _aboveEnd]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionSlide", {
    params ["_target"];
    [_target, "none"] call agh_fnc_setClimbInput;
    agh_climb_hold set ["menuSlide", true];
}, nil, 5.6, false, true, "", _on + _aboveEnd]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionMoveLeft", {
    params ["_target"];
    [_target, "none"] call agh_fnc_setSideInput;
    agh_climb_hold set ["menuSide", ["left", agh_climb_hold get "hang", time]];
}, nil, 5.5, false, true, "", _on + _wall]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionMoveRight", {
    params ["_target"];
    [_target, "none"] call agh_fnc_setSideInput;
    agh_climb_hold set ["menuSide", ["right", agh_climb_hold get "hang", time]];
}, nil, 5.4, false, true, "", _on + _wall]);

_ids pushBack (_unit addAction [localize "STR_agh_climb_actionPushOff", {
    params ["_target"];
    [_target] call agh_fnc_pushOff;
}, nil, 5.3, false, true, "", _on + _wall]);

_unit setVariable ["agh_climb_actions", [_unit, _ids]];
