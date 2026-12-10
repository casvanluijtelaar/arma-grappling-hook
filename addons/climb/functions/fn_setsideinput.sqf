// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, "left" | "right" | "none"] call agh_fnc_setSideInput: walking the wall (PR-07, CLB-11). While left
// or right is set, each frame with a face within the wall reach and stamina, the swing is pushed along the
// face that way, as the climber sees it facing the face. Walking the wall out of stamina shows the "out of
// stamina" hint. Called where the unit is local, while it is on a rope.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_input", "", [""]]];
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};
if !(_input in ["left", "right", "none"]) exitWith {};

agh_climb_hold set ["menuSide", []];
agh_climb_hold set ["side", _input];
if (_input isNotEqualTo "none" && { agh_climb_hold get "tired" }) then {
    ["agh_refused", [_unit, "noStamina"]] call CBA_fnc_localEvent;
    if (_unit isEqualTo player) then { ["noStamina"] call agh_fnc_hint };
};
