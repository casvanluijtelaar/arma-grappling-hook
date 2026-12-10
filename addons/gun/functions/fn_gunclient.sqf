// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_gunClient, on a machine with a player, for each new player unit: what keeps the grapple
// gun to its one hook there (ITM-04, GUN-03, C9).
//   - While the unit rides a line its inventory does not open, so the gun cannot be dropped or handed over.
//   - A reload while the server does not have the gun LOADED leaves it empty: no hook but its own fires.
// The mark on the unit, agh_gun_client, names the unit itself, because the engine hands a respawned unit the
// variables of the unit that died.
#include "..\script_component.hpp"

params ["_unit"];
if (!hasInterface || {(_unit getVariable ["agh_gun_client", objNull]) isEqualTo _unit}) exitWith {};
_unit setVariable ["agh_gun_client", _unit];

_unit addEventHandler ["InventoryOpened", {
    params ["_unit"];
    !isNil "agh_climb_hold" && { (agh_climb_hold get "unit") isEqualTo _unit } && { agh_climb_hold getOrDefault ["line", false] }
}];
_unit addEventHandler ["Reloaded", {
    params ["_unit", "_weapon"];
    if (_weapon isEqualTo "agh_gun" && { (_unit getVariable ["agh_gunState", "LOADED"]) isNotEqualTo "LOADED" }) then {
        _unit setAmmo ["agh_gun", 0];
    };
}];
