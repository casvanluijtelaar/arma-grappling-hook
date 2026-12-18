// @check ITM-04 A grapple gun taken up in place of the loaded one, from a crate or by a script in one frame, holds its hook, and a gun just fired is not loaded again
// @tags backend backend-m04 backend-gun ITM-04 US-028 C9 M04-001
// @setups sp-cba sp-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ITM-04, finding M04-001 (docs/grapple-gun.md, "One hook"). p1's gun is loaded. It takes another, empty gun in its
// place, by a script in one frame and with the game's take action from a weapon holder beside it: within 3 s the
// server has it LOADED and the new gun holds its hook. Then p1 fires it into the air: the server has the hook out
// and for 2 s the gun holds no round, so a shot is never loaded again (C9); the hook comes back as on a miss.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;

["a gun swapped in by a script in one frame holds its hook within 3 s", {
    call (bk_gun get "armP1");
    ["p1", { (_this select 0) removeWeapon "agh_gun"; (_this select 0) addWeapon "agh_gun"; (_this select 0) selectWeapon "agh_gun"; (_this select 0) ammo "agh_gun" }, [_p1]] call skd_fnc_on;
    ["p1", { (_this select 0) ammo "agh_gun" }, "==", 1, "the new gun holds its hook", 3, [_p1]] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_gunState", ""] }, "==", "LOADED", "the server has it LOADED", 1, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["a gun taken from a weapon holder in place of the loaded one holds its hook within 3 s", {
    call (bk_gun get "armP1");
    private _h = ["p1", {
        params ["_u"];
        private _h = createVehicle ["GroundWeaponHolder", (getPosATL _u) vectorAdd [0.8, 0, 0], [], 0, "CAN_COLLIDE"];
        _h addWeaponCargoGlobal ["agh_gun", 1];
        _u action ["TakeWeapon", _h, "agh_gun"];
        _h
    }, [_p1]] call skd_fnc_on;
    [{ deleteVehicle (_this select 0) }, [_h], "p1"] call skd_fnc_cleanup;
    ["p1", { (_this select 0) ammo "agh_gun" }, "==", 1, "the gun taken up holds its hook", 4, [_p1]] call skd_fnc_expectOn;
    ["p1", { [handgunWeapon (_this select 0), weaponCargo (_this select 1)] }, "==", ["agh_gun", ["agh_gun"]], "p1 holds a gun and the loaded one lies in the holder", 1, [_p1, _h]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["a gun just fired is not loaded again", {
    ["p1", { (_this select 0) setDir 0; (_this select 0) selectWeapon "agh_gun"; true }, [_p1]] call skd_fnc_on;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" }, "p1 holds the gun up", 5, [_p1]] call skd_fnc_waitUntil;
    // The trigger is pulled every 0.4 s until the hook goes, as a player presses it again while the take-up
    // settles, with a ceiling of 3 s.
    private _r = ["p1", {
        params ["_u"];
        bk_gunTry = 0;
        private _eh = _u addEventHandler ["FiredMan", { if ((_this select 4) isEqualTo "agh_ammo_gun") then { bk_gunTry = bk_gunTry + 1 } }];
        private _t = diag_tickTime;
        private _pull = -1;
        waitUntil {
            if (diag_tickTime - _pull > 0.4) then { _pull = diag_tickTime; _u forceWeaponFire ["agh_gun", "agh_single"] };
            bk_gunTry > 0 || { diag_tickTime - _t > 3 }
        };
        _u removeEventHandler ["FiredMan", _eh];
        [bk_gunTry, [currentWeapon _u, weaponState _u, gestureState _u]]
    }, [_p1], 10] call skd_fnc_on;
    ["shots, and the gun as the trigger was last pulled", _r] call skd_fnc_evidence;
    [_r select 0, "==", 1, "the gun fires one hook"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_gunState", ""] }, "in", ["HOOK_OUT", "REELING"], "the server has the hook out", 2, [_p1]] call skd_fnc_expectOn;
    private _most = ["p1", {
        params ["_u"];
        private _most = 0;
        private _t = diag_tickTime;
        waitUntil { _most = _most max (_u ammo "agh_gun"); diag_tickTime - _t > 2 };
        _most
    }, [_p1], 10] call skd_fnc_on;
    [_most, "==", 0, "for 2 s after the shot the gun holds no round"] call skd_fnc_expect;
    // The hook flies off as a miss, lost after at most 10 s (AGH_GUN_LOST), and reels back.
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the hook is back and the server has the gun LOADED", (agh_gunRange / agh_reelSpeed) + 15, [_p1]] call skd_fnc_waitUntil;
    ["p1", { (_this select 0) ammo "agh_gun" }, "==", 1, "the gun holds its hook again", 3, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;
