// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold] call agh_fnc_ropeFace, on the climber's machine: the way the climber faces across the ground, a unit
// vector: toward the face, turned by the climber's turn on the rope (agh_fnc_ropeTurn, CLB-03).
#include "..\script_component.hpp"

params ["_m"];
private _a = (_m get "facing") + 180 + (_m getOrDefault ["turn", 0]);
[sin _a, cos _a, 0]
