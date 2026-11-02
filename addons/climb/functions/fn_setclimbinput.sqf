// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, "up" | "down" | "slide" | "none"] call agh_fnc_setClimbInput: sets the movement the held unit makes
// each frame (PR-07): up at agh_speedUp, down at agh_speedDown, none holds still. Slide holds still until it
// is built in M02. Called where the unit is local, while it is on a rope.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_input", "", [""]]];
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};
if !(_input in ["up", "down", "slide", "none"]) exitWith {};

agh_climb_hold set ["input", ["none", _input] select (_input in ["up", "down"])];
