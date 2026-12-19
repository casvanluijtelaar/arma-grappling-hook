// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on a machine with a player: the climb state of each unit it controls starts OFF unless this
// machine holds it on a rope, the unit gets the scroll-menu actions of a player on a rope (CTL-02), and the
// keys climb up, climb down, slide, let go and climb over (CTL-01), move left and move right (CLB-11) and
// push off (CLB-12) are registered. A key acts only while the player is on a rope, or for climb up, climb down
// and let go while they hold one on foot (GUN-02, CLB-16); otherwise it passes through to the game. A respawned unit comes with the variables of the unit that
// died, its climb state among them, so the state is set and not only defaulted.
#include "script_component.hpp"

if (!hasInterface) exitWith {};

["unit", {
    params ["_unit"];
    if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) then {
        _unit setVariable ["agh_climbState", "OFF"];
    };
    [_unit] call agh_fnc_addClimbActions;
}, true] call CBA_fnc_addPlayerEventHandler;
// A mission that removes the player's actions takes these with them; added again within a second (CTL-03).
[{
    if (!isNull player) then { [player] call agh_fnc_addClimbActions };
}, 1] call CBA_fnc_addPerFrameHandler;

// Climb up and climb down default to the player's own move-forward and move-back keys, slide to move-back
// with the sprint modifier, move left and move right to the player's own strafe keys, the game's actions
// TurnLeft and TurnRight, which an infantryman strafes with (A and D by default).
private _key = {
    params ["_action", "_fallback"];
    private _keys = (actionKeys _action) select { _x < 256 };
    [_fallback, _keys select 0] select (_keys isNotEqualTo [])
};
private _onRope = { !isNil "agh_climb_hold" && { (agh_climb_hold get "unit") isEqualTo player } };
// A holder on foot (GUN-02, CLB-16): climb up and climb down get them on at the wall, and walk them elsewhere, the
// press passing through to the game; let go lets go.
private _onFoot = { !isNil "agh_foot_hold" && { (agh_foot_hold get "unit") isEqualTo player } };
private _atWall = { [player, agh_foot_hold get "anchor"] call agh_fnc_footAtWall };

[
    "Grappling hooks", "agh_climbUp",
    [localize "STR_agh_climb_keyClimbUp", localize "STR_agh_climb_keyClimbUpTip"],
    compile format ["if (call %2) exitWith { if !(call %3) exitWith { false }; [player, 'up'] call agh_fnc_setClimbInput; true }; if !(call %1) exitWith { false }; [player, 'up'] call agh_fnc_setClimbInput; true", _onRope, _onFoot, _atWall],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'input') isEqualTo 'up') then { [player, 'none'] call agh_fnc_setClimbInput }; true", _onRope],
    [["MoveForward", 17] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

[
    "Grappling hooks", "agh_climbDown",
    [localize "STR_agh_climb_keyClimbDown", localize "STR_agh_climb_keyClimbDownTip"],
    compile format ["if (call %2) exitWith { if !(call %3) exitWith { false }; [player, 'down'] call agh_fnc_setClimbInput; true }; if !(call %1) exitWith { false }; [player, 'down'] call agh_fnc_setClimbInput; true", _onRope, _onFoot, _atWall],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'input') isEqualTo 'down') then { [player, 'none'] call agh_fnc_setClimbInput }; true", _onRope],
    [["MoveBack", 31] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

// Let go: Ctrl+X, the default the user chose in the first in-game check (CTL-01).
[
    "Grappling hooks", "agh_letGo",
    [localize "STR_agh_climb_keyLetGo", localize "STR_agh_climb_keyLetGoTip"],
    compile format ["if !(call %1 || { call %2 }) exitWith { false }; [player] call agh_fnc_letGo; true", _onRope, _onFoot],
    {},
    [45, [false, true, false]], false
] call CBA_fnc_addKeybind;

[
    "Grappling hooks", "agh_slide",
    [localize "STR_agh_climb_keySlide", localize "STR_agh_climb_keySlideTip"],
    compile format ["if !(call %1) exitWith { false }; [player, 'slide'] call agh_fnc_setClimbInput; true", _onRope],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'input') isEqualTo 'slide') then { [player, 'none'] call agh_fnc_setClimbInput }; true", _onRope],
    [["MoveBack", 31] call _key, [true, false, false]], false
] call CBA_fnc_addKeybind;

// Climb over: Ctrl+C, the default the user chose in the first in-game check (CTL-01).
[
    "Grappling hooks", "agh_climbOver",
    [localize "STR_agh_climb_keyClimbOver", localize "STR_agh_climb_keyClimbOverTip"],
    compile format ["if !(call %1) exitWith { false }; [player] call agh_fnc_climbOver; true", _onRope],
    {},
    [46, [false, true, false]], false
] call CBA_fnc_addKeybind;

[
    "Grappling hooks", "agh_moveLeft",
    [localize "STR_agh_climb_keyMoveLeft", localize "STR_agh_climb_keyMoveLeftTip"],
    compile format ["if !(call %1) exitWith { false }; [player, 'left'] call agh_fnc_setSideInput; true", _onRope],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'side') isEqualTo 'left') then { [player, 'none'] call agh_fnc_setSideInput }; true", _onRope],
    [["TurnLeft", 30] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

[
    "Grappling hooks", "agh_moveRight",
    [localize "STR_agh_climb_keyMoveRight", localize "STR_agh_climb_keyMoveRightTip"],
    compile format ["if !(call %1) exitWith { false }; [player, 'right'] call agh_fnc_setSideInput; true", _onRope],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'side') isEqualTo 'right') then { [player, 'none'] call agh_fnc_setSideInput }; true", _onRope],
    [["TurnRight", 32] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

// Push off defaults to the player's own jump key, the game's action GetOver, "Step over" (V by default), the
// user's choice in M02's in-game check (CLB-12). On a rope the press is the mod's and returns true, so the game
// does not step over or vault with it; off a rope it returns false and passes through to the game.
[
    "Grappling hooks", "agh_pushOff",
    [localize "STR_agh_climb_keyPushOff", localize "STR_agh_climb_keyPushOffTip"],
    compile format ["if !(call %1) exitWith { false }; [player] call agh_fnc_pushOff; true", _onRope],
    compile format ["call %1", _onRope],
    [["GetOver", 47] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;
