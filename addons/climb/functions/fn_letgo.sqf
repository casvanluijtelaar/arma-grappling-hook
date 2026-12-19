// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_letGo: lets go of the rope at once, with the velocity the unit had (PR-09, CLB-02), or of the
// rope the unit holds on foot (GUN-02).
// The engine's fall and fall damage act.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]]];
// A holder on foot lets go where they stand (GUN-02).
if (!isNil "agh_foot_hold" && { (agh_foot_hold get "unit") isEqualTo _unit }) exitWith { [_unit, "letGo"] call agh_fnc_footEnd };
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};

[_unit, "letGo"] call agh_fnc_holdEnd;
