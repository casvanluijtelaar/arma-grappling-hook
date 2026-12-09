// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on a machine with a player: the climb state of each unit it controls starts OFF unless this
// machine holds it on a rope, the unit gets the scroll-menu action "Let go of the rope" (CTL-02), and the
// keys climb up, climb down and let go are registered (CTL-01). A key acts only while the player is on a
// rope; otherwise it passes through to the game. A respawned unit comes with the variables of the unit that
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

// Climb up and climb down default to the player's own move-forward and move-back keys.
private _key = {
    params ["_action", "_fallback"];
    private _keys = (actionKeys _action) select { _x < 256 };
    [_fallback, _keys select 0] select (_keys isNotEqualTo [])
};
private _onRope = { !isNil "agh_climb_hold" && { (agh_climb_hold get "unit") isEqualTo player } };

[
    "Grappling hooks", "agh_climbUp",
    [localize "STR_agh_climb_keyClimbUp", localize "STR_agh_climb_keyClimbUpTip"],
    compile format ["if !(call %1) exitWith { false }; [player, 'up'] call agh_fnc_setClimbInput; true", _onRope],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'input') isEqualTo 'up') then { [player, 'none'] call agh_fnc_setClimbInput }; true", _onRope],
    [["MoveForward", 17] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

[
    "Grappling hooks", "agh_climbDown",
    [localize "STR_agh_climb_keyClimbDown", localize "STR_agh_climb_keyClimbDownTip"],
    compile format ["if !(call %1) exitWith { false }; [player, 'down'] call agh_fnc_setClimbInput; true", _onRope],
    compile format ["if !(call %1) exitWith { false }; if ((agh_climb_hold get 'input') isEqualTo 'down') then { [player, 'none'] call agh_fnc_setClimbInput }; true", _onRope],
    [["MoveBack", 31] call _key, [false, false, false]], false
] call CBA_fnc_addKeybind;

// Let go: Ctrl+X, the default the user chose in the first in-game check (CTL-01).
[
    "Grappling hooks", "agh_letGo",
    [localize "STR_agh_climb_keyLetGo", localize "STR_agh_climb_keyLetGoTip"],
    compile format ["if !(call %1) exitWith { false }; [player] call agh_fnc_letGo; true", _onRope],
    {},
    [45, [false, true, false]], false
] call CBA_fnc_addKeybind;
