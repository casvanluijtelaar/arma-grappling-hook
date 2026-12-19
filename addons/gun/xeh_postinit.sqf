// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on a machine with a player: the game's reload key reloads the grapple gun with the next hook carried
// (ITM-04, agh_fnc_gunReload). The key is the player's own binding of the game's reload, whatever it is; the event
// passes the key on to the game.
#include "script_component.hpp"

if (!hasInterface) exitWith {};

[{ !isNull findDisplay 46 }, {
    (findDisplay 46) displayAddEventHandler ["KeyDown", {
        params ["", "_key"];
        if (_key in actionKeys "ReloadMagazine" && { !isNull player } && { currentWeapon player isEqualTo "agh_gun" }) then {
            [player] call agh_fnc_gunReload;
        };
        false
    }];
}] call CBA_fnc_waitUntilAndExecute;
