// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] remoteExecCall ["agh_fnc_clGunLoad", unit], from the server: the gun's hook is back, or the unit has
// taken up a gun whose hook is in it (PR-03 step 7, GUN-03, GUN-04). Where the unit is local, a grapple gun in
// its handgun slot gets its one hook: the hidden magazine if it has none, and one round, so it fires again
// without taking anything from the inventory (US-028).
#include "..\script_component.hpp"

if !(call agh_fnc_fromServer) exitWith {};
params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!local _unit} || {handgunWeapon _unit isNotEqualTo "agh_gun"}) exitWith {};
// Put in at once: a magazine added as an item plays the gun's 1.6 s magazine load, in which it does not fire.
if ((handgunMagazine _unit) isEqualTo []) then { _unit addWeaponItem ["agh_gun", ["agh_gun_hook", 1], true] };
_unit setAmmo ["agh_gun", 1];
