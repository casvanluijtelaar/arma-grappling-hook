// @check ITM-04 The grapple gun takes the short or the long gun hook as any magazine, by the inventory and the reload, fires it at its launch speed once, takes no thrown hook, and the mod never loads it
// @tags backend backend-m17 backend-gun ITM-04 GUN-01 C9 ROPE-11 DEF-13
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ITM-04, GUN-01 and C9 (docs/grapple-gun.md). The game's config as loaded: agh_gun takes agh_gunhook_short and
// agh_gunhook_long and nothing else, and does not reload by itself. p1 is given the gun and loads the short gun hook
// from the inventory with the game's loadMagazine action, the inventory's own; p1 fires at open ground 10 m off: the
// hook leaves at the launch speed setting, agh_gunSpeed, a loose rope is drawn at it in flight (ROPE-11), the gun is empty after, and stays empty for
// 3 s with a long gun hook in p1's inventory: the mod never loads it. p1 loads the long gun hook the same way, and it
// fires again. Then p1, carrying a short and a long gun hook, reloads by script (agh_fnc_gunReload): the gun takes the
// long one, the version it last fired; and again with the gun loaded, it does nothing. p1 fires it, and the game's
// own reload, which its reload key gives, loads the short gun hook. Last, with the gun empty and only thrown hooks
// carried, the game's reload and agh_fnc_gunReload leave the gun empty and both hooks carried; the gun lists no thrown
// hook among its magazines, so the game's inventory offers no drag of one onto it.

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
    [(_c select 0) apply { toLowerANSI _x }, "==", ["agh_gunhook_short", "agh_gunhook_long"], "the gun takes the short and the long gun hook"] call skd_fnc_expect;
    [_c select 1, "==", 0, "the gun does not reload by itself"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires the short hook at open ground: it leaves at the launch speed with a loose rope, and the gun stays empty", {
    private _stood = ["p1", _scene, 8] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_gunhook_short"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the short hook", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { if (backpack (_this select 0) isEqualTo "") then { (_this select 0) addBackpack "B_AssaultPack_rgr" }; (_this select 0) addMagazine "agh_gunhook_long"; true }, [_p1]] call skd_fnc_on;
    private _target = _stood vectorAdd [8, -6, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    ["the shot", _t] call skd_fnc_evidence;
    [abs ((_t get "speed") - agh_gunSpeed), "<", 2, "the hook leaves at the gun's launch speed setting"] call skd_fnc_expect;
    [_t get "looseAtShot", "==", true, "a loose rope is drawn at the hook in flight (ROPE-11)"] call skd_fnc_expect;
    [_dec select [1, 2], "==", ["agh_gunhook_short", "miss"], "the server decides the short hook's miss"] call skd_fnc_expect;
    [_t get "ammo", "==", 0, "the gun is empty after the shot"] call skd_fnc_expect;
    private _loaded = ["p1", { ((_this select 0) ammo "agh_gun") > 0 }, "the gun is loaded again", 3, [_p1]] call skd_fnc_tryWaitUntil;
    [_loaded, "==", false, "the mod never loads the gun, with a long hook on p1"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 loads the long hook from the inventory and fires again", {
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "load") }, [_p1]] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_gunhook_long"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the long hook", 15, [_p1]] call skd_fnc_waitUntil;
    private _target = (["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) vectorAdd [-8, -6, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    [_dec select [1, 2], "==", ["agh_gunhook_long", "miss"], "the long hook flies and misses"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 reloads by script: the gun takes the version it last fired, and a loaded gun is left as it is", {
    ["p1", { (_this select 0) addMagazine "agh_gunhook_short"; (_this select 0) addMagazine "agh_gunhook_long"; true }, [_p1]] call skd_fnc_on;
    private _r = ["p1", { [_this select 0] call agh_fnc_gunReload }, [_p1]] call skd_fnc_on;
    [_r, "==", true, "the reload gives the load"] call skd_fnc_expect;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_gunhook_long"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game loads the long hook, the version last fired", 15, [_p1]] call skd_fnc_waitUntil;
    private _again = ["p1", { [[_this select 0] call agh_fnc_gunReload, magazines (_this select 0) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] }] }, [_p1]] call skd_fnc_on;
    ["the second reload and the hooks p1 still carries", _again] call skd_fnc_evidence;
    [_again select 0, "==", false, "a reload of the loaded gun does nothing"] call skd_fnc_expect;
    [_again select 1, "==", ["agh_gunhook_short"], "p1 still carries the short hook"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires the long gun hook, and the game's own reload, as its key gives it, loads the short gun hook p1 carries", {
    private _target = (["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) vectorAdd [8, 6, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    [_dec select [1, 2], "==", ["agh_gunhook_long", "miss"], "the long gun hook flies and misses"] call skd_fnc_expect;
    ["p1", { reload (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_gunhook_short"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the game's reload loads the short gun hook", 15, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["a thrown hook does not load into the gun, by the game's reload or the script's", {
    private _target = (["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) vectorAdd [-8, 6, 0];
    _target set [2, getTerrainHeightASL _target];
    ["p1", _target] call (bk_gun get "shoot");
    private _r = ["p1", {
        params ["_u"];
        { _u removeMagazines _x } forEach ["agh_gunhook_short", "agh_gunhook_long"];
        _u addMagazine "agh_hook_short";
        _u addMagazine "agh_hook_long";
        reload _u;
        private _script = [_u] call agh_fnc_gunReload;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 3 };
        [_script, handgunMagazine _u, _u ammo "agh_gun", { (_x select 0) in ["agh_hook_short", "agh_hook_long"] } count magazinesAmmoFull _u]
    }, [_p1], 20] call skd_fnc_on;
    ["agh_fnc_gunReload's answer, the gun's magazine and rounds, thrown hooks p1 still carries", _r] call skd_fnc_evidence;
    [_r select 0, "==", false, "agh_fnc_gunReload finds no gun hook to load"] call skd_fnc_expect;
    [[_r select 1, _r select 2], "==", [[], 0], "the gun stays empty"] call skd_fnc_expect;
    [_r select 3, "==", 2, "p1 still carries both thrown hooks"] call skd_fnc_expect;
}] call skd_fnc_step;
