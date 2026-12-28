// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_ropeReach: whether the unit is in reach of the rope to retrieve it: within AGH_REACH of any
// point of it, its hook, its flat stretches and its coil among them (RET-01, 04-functional-requirements.md, section 1).
#include "..\script_component.hpp"

params ["_unit", "_anchor"];
private _pos = getPosASL _unit;
if !([_pos, _anchor] call agh_fnc_ropeNear) exitWith { false };
private _corners = _anchor getVariable ["agh_corners", [getPosASL _anchor]];
if ([_pos, _corners] call agh_fnc_ropeOff <= AGH_REACH) exitWith { true };
_pos distance (_corners select -1) < 4 && { ((([_anchor] call agh_fnc_layPose) select 1) findIf { _pos distance _x <= AGH_REACH }) >= 0 }
