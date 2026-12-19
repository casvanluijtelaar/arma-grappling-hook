// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_gunReload, where the unit is local: the game's reload of the grapple gun (ITM-04). The game's
// reload key leaves a hook alone, as a hook is a magazine of the throw, so the key, pressed with the gun in hand and
// empty, runs this: it loads the next hook the unit carries with the game's own loadMagazine action, the one the
// inventory's drag onto the gun runs, the same version as the gun last fired where the unit carries one, else the
// first in the inventory. A gun with a hook in it, a unit in a vehicle and a unit with no hook are left as they
// are, as the game's reload leaves a full gun. Returns whether it gave the action.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]]];
if (isNull _unit || { !local _unit } || { currentWeapon _unit isNotEqualTo "agh_gun" } || { vehicle _unit isNotEqualTo _unit }
    || { (_unit ammo "agh_gun") > 0 }) exitWith { false };
private _hooks = ["agh_hook_short", "agh_hook_long"] select { _x in magazines _unit };
if (_hooks isEqualTo []) exitWith { false };
private _last = _unit getVariable ["agh_gunLast", ""];
private _mag = [_hooks select 0, _last] select (_last in _hooks);
private _name = getText (configFile >> "CfgMagazines" >> _mag >> "displayName");
private _detail = (magazinesDetail _unit) select { (_x find _name) == 0 };
if (_detail isEqualTo []) exitWith { false };
// "<name>(1/1)[id/cr:<id>/<creator>]"
private _ids = ((_detail select 0) select [((_detail select 0) find "id/cr:") + 6]) splitString "/]";
_unit action ["loadMagazine", _unit, _unit, parseNumber (_ids select 1), parseNumber (_ids select 0), "agh_gun", "agh_gun"];
true
