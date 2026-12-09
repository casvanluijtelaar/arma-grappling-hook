// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_addClimbActions, on a machine with a player: adds the scroll-menu actions of a player
// on a rope to the player's unit (CTL-02): "Let go of the rope", offered while the unit is held on a rope,
// as the let go key does (CTL-01). Run for each new player unit (C6). The mark of a unit that has it names
// the unit itself, because the engine hands a respawned unit the variables of the unit that died.
#include "..\script_component.hpp"

params ["_unit"];
if ((_unit getVariable ["agh_climb_actions", objNull]) isEqualTo _unit) exitWith {};
_unit setVariable ["agh_climb_actions", _unit];

_unit addAction [localize "STR_agh_climb_actionLetGo", {
    params ["_target"];
    [_target] call agh_fnc_letGo;
}, nil, 6, false, true, "", "_this isEqualTo _target && {!isNil 'agh_climb_hold'} && {(agh_climb_hold get 'unit') isEqualTo _target}"];
