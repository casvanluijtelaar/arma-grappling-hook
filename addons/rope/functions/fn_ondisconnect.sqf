// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_onDisconnect, on the server, from HandleDisconnect: the player of the unit has left
// the game or been dropped after a crash (PLAT-09). Every rope the unit holds, on the rope or on foot, is free at
// once (MP-02, C7), whether the unit goes or stays behind as an AI. The ropes the player put up stay, unchanged
// (MP-03, GUN-03).
#include "..\script_component.hpp"

params ["_unit"];
if (isNull _unit) exitWith {};
{
    if ((_x getVariable ["agh_holder", objNull]) isEqualTo _unit) then { [_x, objNull] call agh_fnc_setHolder };
} forEach (allMissionObjects "agh_anchor");
