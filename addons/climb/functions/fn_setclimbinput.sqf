// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, "up" | "down" | "slide" | "none"] call agh_fnc_setClimbInput: sets how the length of rope above the
// held unit's hip changes each frame (PR-07, CLB-01): up shortens it at agh_speedUp, down lengthens it at
// agh_speedDown, both slowed by load (CLB-04), slide lengthens it at agh_speedSlide, none keeps it. Climbing
// up out of stamina is refused with the "out of stamina" hint (CLB-04), but by the grapple gun's motor (GUN-07). Any input ends a slide or a climb
// the scroll menu started. Called where the unit is local, while it is on a rope.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_input", "", [""]], ["_menu", false, [false]]];
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};
if !(_input in ["up", "down", "slide", "none"]) exitWith {};

agh_climb_hold set ["menuSlide", false];
agh_climb_hold set ["menuLen", -1];
if (_input isEqualTo "up" && { agh_climb_hold get "tired" } && { currentWeapon _unit isNotEqualTo "agh_gun" }) exitWith {
    agh_climb_hold set ["input", "none"];
    ["agh_refused", [_unit, "noStamina"]] call CBA_fnc_localEvent;
    if (_unit isEqualTo player) then { ["noStamina"] call agh_fnc_hint };
};
agh_climb_hold set ["input", _input];
