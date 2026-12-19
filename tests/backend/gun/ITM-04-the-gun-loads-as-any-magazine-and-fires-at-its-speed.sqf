// @check ITM-04 The grapple gun takes the short or the long hook as any magazine, by the inventory and the reload, fires it at 80 m/s once, and the mod never loads it
// @tags backend backend-m17 backend-gun ITM-04 GUN-01 C9 ROPE-11
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ITM-04, GUN-01 and C9 (docs/grapple-gun.md). The game's config as loaded: agh_gun takes agh_hook_short and
// agh_hook_long and nothing else, and does not reload by itself. p1 is given the gun and loads the short hook from
// the inventory with the game's loadMagazine action, the inventory's own; p1 fires at open ground 10 m off: the hook leaves at 80 m/s, a loose rope is drawn at it
// in flight (ROPE-11), the gun is empty after, and stays empty for 3 s with a long hook in p1's inventory: the
// mod never loads it. p1 loads the long hook the same way, and it fires again. Then p1, carrying a short and a
// long hook, presses the game's reload (agh_fnc_gunReload, which the reload key runs): the gun takes the long
// hook, the version it last fired; and pressed again with the gun loaded, it does nothing.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["the game's config: the gun takes the two hooks as magazines and does not reload by itself", {
    private _c = ["p1", {
        [compatibleMagazines "agh_gun", getNumber (configFile >> "CfgWeapons" >> "agh_gun" >> "autoReload"), getNumber (configFile >> "CfgWeapons" >> "agh_gun" >> "initSpeed")]
    }] call skd_fnc_on;
    ["the gun's magazines, autoReload, initSpeed", _c] call skd_fnc_evidence;
    [(_c select 0) apply { toLowerANSI _x }, "==", ["agh_hook_short", "agh_hook_long"], "the gun takes the short and the long hook"] call skd_fnc_expect;
    [_c select 1, "==", 0, "the gun does not reload by itself"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires the short hook at open ground: it leaves at 80 m/s with a loose rope, and the gun stays empty", {
    private _stood = ["p1", _scene, 8] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_hook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_hook_short"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the short hook", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { if (backpack (_this select 0) isEqualTo "") then { (_this select 0) addBackpack "B_AssaultPack_rgr" }; (_this select 0) addMagazine "agh_hook_long"; true }, [_p1]] call skd_fnc_on;
    private _target = _stood vectorAdd [8, -6, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    ["the shot", _t] call skd_fnc_evidence;
    [abs ((_t get "speed") - 80), "<", 4, "the hook leaves at 80 m/s"] call skd_fnc_expect;
    [_t get "looseAtShot", "==", true, "a loose rope is drawn at the hook in flight (ROPE-11)"] call skd_fnc_expect;
    [_dec select [1, 2], "==", ["agh_hook_short", "miss"], "the server decides the short hook's miss"] call skd_fnc_expect;
    [_t get "ammo", "==", 0, "the gun is empty after the shot"] call skd_fnc_expect;
    private _loaded = ["p1", { ((_this select 0) ammo "agh_gun") > 0 }, "the gun is loaded again", 3, [_p1]] call skd_fnc_tryWaitUntil;
    [_loaded, "==", false, "the mod never loads the gun, with a long hook on p1"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 loads the long hook from the inventory and fires again", {
    ["p1", { [_this select 0, "agh_hook_long"] call (call skd_lib_backend_gun get "load") }, [_p1]] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_hook_long"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the long hook", 15, [_p1]] call skd_fnc_waitUntil;
    private _target = (["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) vectorAdd [-8, -6, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    [_dec select [1, 2], "==", ["agh_hook_long", "miss"], "the long hook flies and misses"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 reloads with the game's reload: the gun takes the version it last fired, and a loaded gun is left as it is", {
    ["p1", { (_this select 0) addMagazine "agh_hook_short"; (_this select 0) addMagazine "agh_hook_long"; true }, [_p1]] call skd_fnc_on;
    private _r = ["p1", { [_this select 0] call agh_fnc_gunReload }, [_p1]] call skd_fnc_on;
    [_r, "==", true, "the reload gives the load"] call skd_fnc_expect;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_hook_long"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the long hook, the version last fired", 15, [_p1]] call skd_fnc_waitUntil;
    private _again = ["p1", { [[_this select 0] call agh_fnc_gunReload, magazines (_this select 0) select { _x in ["agh_hook_short", "agh_hook_long"] }] }, [_p1]] call skd_fnc_on;
    ["the second reload and the hooks p1 still carries", _again] call skd_fnc_evidence;
    [_again select 0, "==", false, "a reload of the loaded gun does nothing"] call skd_fnc_expect;
    [_again select 1, "==", ["agh_hook_short"], "p1 still carries the short hook"] call skd_fnc_expect;
}] call skd_fnc_step;
