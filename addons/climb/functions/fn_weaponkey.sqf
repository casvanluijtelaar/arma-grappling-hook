// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, "primary" | "handgun"] call agh_fnc_weaponKey, where the unit is local, on a rope: the player pressed their own
// key for the primary weapon or the sidearm, the game's SwitchPrimary or SwitchHandgun (CLB-03, GUN-07). The game
// queues that key's move until the state the climber is in ends, and the mod's still rope states never end, so the
// hold (agh_fnc_holdFrame) hands the press here: the weapon is taken in hand, and the hold plays the switch through
// the mod's switch states (agh_fnc_holdAnim). A weapon the unit lacks or already holds changes nothing. Returns whether
// it switched.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_which", "", [""]]];
private _w = switch (_which) do {
    case "primary": { primaryWeapon _unit };
    case "handgun": { handgunWeapon _unit };
    default { "" };
};
if (_w isEqualTo "" || { currentWeapon _unit isEqualTo _w }) exitWith { false };
_unit selectWeapon _w;
true
