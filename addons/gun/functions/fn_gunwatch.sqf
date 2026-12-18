// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [] call agh_fnc_gunWatch, on the server, twice a second: keeps the gun state of every unit that takes up a
// grapple gun in its handgun slot (02-domain-model.md, section 5). A unit that takes one up whose own hook is not
// out has it LOADED, with the server's word to load it, as a gun's hook is in it unless it is out. A gun taken up
// while another unit's hook is out and that unit no longer carries its gun is that gun: it was dropped or handed
// over with its hook out, it reels in as on a miss, and its new carrier has it REELING until the hook is back
// and can fire it then (GUN-03, agh_fnc_gunReelEnd). A unit that keeps carrying a gun the server has LOADED but
// that holds no round, at two watches in a row with no shot heard between, took up another gun in place of the
// loaded one between two watches, from a crate or by a script: it is loaded again (ITM-04, M04-001). A shot
// sets HOOK_OUT as the server hears it, so a gun just fired is not loaded again.
#include "..\script_component.hpp"

private _carrying = allUnits select { handgunWeapon _x isEqualTo "agh_gun" };
{
    private _u = _x;
    if !(_u in agh_gun_carrying) then {
        private _state = _u getVariable ["agh_gunState", ""];
        private _own = (agh_gun_reels findIf { (_x select 0) isEqualTo _u }) >= 0 || { _state in ["HOOK_OUT", "ON_LINE"] };
        if (!_own) then {
            private _i = agh_gun_reels findIf { !isNull (_x select 0) && { handgunWeapon (_x select 0) isNotEqualTo "agh_gun" } };
            if (_i >= 0) then {
                ((agh_gun_reels select _i) select 2) pushBackUnique _u;
                [_u, "REELING"] call agh_fnc_gunSetState;
            } else {
                [_u, "LOADED"] call agh_fnc_gunSetState;
            };
        };
    } else {
        if ((_u getVariable ["agh_gunState", ""]) isEqualTo "LOADED" && { (_u ammo "agh_gun") == 0 }) then {
            if (_u getVariable ["agh_gun_emptySeen", false]) then {
                _u setVariable ["agh_gun_emptySeen", false];
                [_u, "LOADED"] call agh_fnc_gunSetState;
            } else { _u setVariable ["agh_gun_emptySeen", true] };
        } else { _u setVariable ["agh_gun_emptySeen", false] };
    };
} forEach _carrying;
agh_gun_carrying = _carrying;
