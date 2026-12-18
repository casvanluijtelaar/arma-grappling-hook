// @check SPK-10 The gun's magazines: both thrown hooks load into the grapple gun, fire at the gun's speed, unload and throw again, and the Arsenal lists them among its magazines
// @tags backend backend-m17 backend-gun SPK-10 ITM-04 GUN-02
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-10 step 5 (plan/implementation-plan.md, section 4), choice C9 of spec/07-tech-stack.md: one magazine is
// thrown by the game's Throw weapon and fired by the gun. A script loads the gun with addWeaponItem and empties
// it into the inventory as the game's unload does; the Arsenal lists a weapon's magazines from its config.

call skd_lib_backend_spk10;
private _p1 = ["p1"] call skd_fnc_player;
private _speed = getNumber (configFile >> "CfgMagazines" >> "agh_gun_hook" >> "initSpeed");

["the Arsenal lists both thrown hooks among the gun's magazines", {
    private _mags = ["p1", { compatibleMagazines "agh_gun" }] call skd_fnc_on;
    ["the gun's magazines", _mags] call skd_fnc_evidence;
    [("agh_hook_short" in _mags) && { "agh_hook_long" in _mags }, "==", true, "both thrown hooks are the gun's magazines"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    private _mag = _x;
    [format ["%1 loads into the gun, fires at the gun's speed, unloads and is thrown again", _mag], {
        ["p1", [3000, 2900, getTerrainHeightASL [3000, 2900]], 0] call skd_fnc_place;
        private _r = ["p1", {
            params ["_u", "_mag"];
            bk_gun = [];
            private _eh = _u addEventHandler ["FiredMan", {
                params ["", "_weapon", "", "", "_ammo", "_m", "_p"];
                [{ bk_gun pushBack [_this select 1, _this select 2, vectorMagnitude velocity (_this select 0)] }, [_p, _weapon, _m]] call CBA_fnc_execNextFrame;
            }];
            removeAllWeapons _u;
            _u addWeapon "agh_gun";
            _u selectWeapon "agh_gun";
            _u removeHandgunItem "agh_gun_hook";
            _u addWeaponItem ["agh_gun", [_mag, 1], true];
            private _t = diag_tickTime;
            waitUntil { ((_u weaponState "agh_gun") select 3) isEqualTo _mag || { diag_tickTime - _t > 3 } };
            private _loaded = (_u weaponState "agh_gun") select 3;
            // Up to four tries, as a fire at times does not leave the weapon (research/tests/hook-projectile).
            private _tries = 0;
            waitUntil {
                _tries = _tries + 1;
                _u forceWeaponFire ["agh_gun", "agh_single"];
                _t = diag_tickTime;
                waitUntil { bk_gun isNotEqualTo [] || { diag_tickTime - _t > 1.5 } };
                bk_gun isNotEqualTo [] || { _tries >= 4 }
            };
            private _fired = bk_gun param [0, []];
            // Unload: the hook in the gun goes back to the inventory.
            _u addWeaponItem ["agh_gun", [_mag, 1], true];
            _t = diag_tickTime;
            waitUntil { ((_u weaponState "agh_gun") select 3) isEqualTo _mag || { diag_tickTime - _t > 3 } };
            if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
            _u removeHandgunItem _mag;
            _u addMagazine _mag;
            private _unloaded = [(_u weaponState "agh_gun") select 3, _mag in magazines _u];
            _u removeEventHandler ["FiredMan", _eh];
            private _shot = [_u, _mag, [], false] call ((call skd_lib_backend_spk10) get "shoot");
            [_loaded, _fired, _unloaded, !isNull (_shot select 0), _shot select 2]
        }, [_p1, _mag], 40] call skd_fnc_on;
        ["loaded, fired [weapon, magazine, speed], unloaded [in the gun, in the inventory], thrown again, its speed", _r] call skd_fnc_evidence;
        [_r select 0, "==", _mag, "it loads into the gun"] call skd_fnc_expect;
        [(_r select 1) param [0, ""], "==", "agh_gun", "the gun fires it"] call skd_fnc_expect;
        [abs (((_r select 1) param [2, 0]) - _speed), "<=", 1, format ["at the gun's speed, %1 m/s", _speed]] call skd_fnc_expect;
        [_r select 2, "==", ["", true], "it unloads into the inventory"] call skd_fnc_expect;
        [_r select 3, "==", true, "it is thrown again"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach ["agh_hook_short", "agh_hook_long"];
