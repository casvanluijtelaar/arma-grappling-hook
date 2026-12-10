// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [shooter, endTime] call agh_fnc_gunReelEnd, on the server: the hook is back in the gun (PR-03 step 7). The
// line, if one was up, goes. The shooter's gun is LOADED, and so is the gun of whoever took it up while its hook
// was out and still carries it: whoever holds it when the hook is back can fire it (GUN-03). Each gets the
// server's word to load the hook (agh_fnc_gunSetState).
#include "..\script_component.hpp"

params ["_unit", "_end"];
private _i = agh_gun_reels findIf { (_x select 0) isEqualTo _unit && { (_x select 1) isEqualTo _end } };
if (_i < 0) exitWith {};
(agh_gun_reels deleteAt _i) params ["", "", "_carriers", "_line"];
if (!isNull _line) then { [_line] call agh_fnc_lineRemove };
if (!isNull _unit) then { [_unit, "LOADED"] call agh_fnc_gunSetState };
{
    if (!isNull _x && { handgunWeapon _x isEqualTo "agh_gun" }) then { [_x, "LOADED"] call agh_fnc_gunSetState };
} forEach _carriers;
