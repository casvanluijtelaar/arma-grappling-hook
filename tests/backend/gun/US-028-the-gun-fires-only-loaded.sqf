// @check US-028 The grapple gun launches nothing while its hook is out, on the line or reeling in, loads no other magazine, cannot be dropped on the line, and a gun dropped with its hook out reels in for whoever holds it
// @tags backend backend-m04 backend-gun US-028 ITM-04 GUN-03 GUN-04 C9
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-028 1, 2 and 4, ITM-04 (docs/grapple-gun.md, "One hook"). p1 fires at lip A from 28 m with the hook slowed to
// 9.5 m/s, so it is out for over 3 s: while it flies the trigger launches nothing and the gun holds no round, and a spare of
// the gun's magazine put in p1's inventory goes within 1 s, and a reload leaves the gun empty. On the line, the
// trigger launches nothing, and the inventory does not open. p1 lets go: while the line reels in the trigger
// launches nothing. p1 then gets on again, lets go, and drops the gun while its hook reels in; a soldier the
// server owns takes it up: the server has that gun REELING, then LOADED once the hook is back, and the
// soldier's gun holds its hook. The dry click itself is the user's to hear (backend/g7/US-028-dry-click).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _tryFire = { ["p1", { _this call (call skd_lib_backend_gun get "tryFire") }, [_p1], 10] call skd_fnc_on };

private _line = objNull;
["while the hook flies, the gun launches nothing and loads no other magazine", {
    call (bk_gun get "armP1");
    // 28 m back, so that the slow hook's arc stays within the gun's range of the muzzle.
    ["p1", _scene, 28] call (bk_gun get "stand");
    private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
    ["p1", {
        params ["_u", "_target"];
        [_u, _target, 9.5] spawn (call skd_lib_backend_gun get "fire");
        true
    }, [_p1, [_scene] call (bk_gun get "faceTarget")]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "HOOK_OUT" }, "the server has the hook out", 5, [_p1]] call skd_fnc_waitUntil;
    private _r = call _tryFire;
    [_r, "==", [false, 0], "the trigger launches nothing and the gun holds no round"] call skd_fnc_expect;
    ["p1", { (_this select 0) addMagazine "agh_gun_hook"; true }, [_p1]] call skd_fnc_on;
    ["p1", { !("agh_gun_hook" in magazines (_this select 0)) }, "the spare magazine goes", 1.5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { reload (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", { (_this select 0) ammo "agh_gun" }, "==", 0, "a reload leaves the gun empty", 3, [_p1]] call skd_fnc_expectOn;
    private _dec = ["server", "agh_decided", 8, _d0] call skd_fnc_waitEvent;
    ["the slow hook's decision", _dec] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the slow hook catches"] call skd_fnc_expect;
    _line = (allMissionObjects "agh_line_anchor") param [0, objNull];
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 is on the line", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["on the line, the trigger launches nothing and the inventory does not open", {
    private _r = call _tryFire;
    [_r, "==", [false, 0], "the trigger launches nothing and the gun holds no round"] call skd_fnc_expect;
    ["p1", { (_this select 0) action ["Gear", objNull]; true }, [_p1]] call skd_fnc_on;
    private _open = ["p1", { !isNull findDisplay 602 }, "the inventory opens", 2] call skd_fnc_tryWaitUntil;
    ["p1", { if (!isNull findDisplay 602) then { (findDisplay 602) closeDisplay 2 }; true }] call skd_fnc_on;
    [_open, "==", false, "the inventory does not open on the line"] call skd_fnc_expect;
    ["p1", { handgunWeapon (_this select 0) }, "==", "agh_gun", "p1 still has the gun", 2, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 lets go: while the line reels in, the trigger launches nothing", {
    call (bk_gun get "logStart");
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "REELING" }, "the server has the gun REELING", 5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15, [_p1]] call skd_fnc_waitUntil;
    private _r = call _tryFire;
    [_r, "==", [false, 0], "the trigger launches nothing while the line reels in"] call skd_fnc_expect;
    ["p1", (agh_gunRange / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
}] call skd_fnc_step;

["a gun dropped while its line reels in is LOADED for the soldier who takes it up once the hook is back", {
    (["p1", _scene] call (bk_gun get "onLine")) params ["_l2"];
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 2], 20] call skd_fnc_on;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15, [_p1]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "REELING" }, "the server has p1's gun REELING", 5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { (_this select 0) removeWeapon "agh_gun"; true }, [_p1]] call skd_fnc_on;
    private _ai = ["server", {
        params ["_at"];
        private _g = createGroup [west, true];
        private _ai = _g createUnit ["B_Soldier_F", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
        _ai disableAI "ALL";
        removeAllWeapons _ai;
        _ai addWeapon "agh_gun";
        _ai
    }, [(getPosASL _p1) vectorAdd [2, 0, 0]]] call skd_fnc_on;
    [{ deleteVehicle (_this select 0) }, [_ai], "server"] call skd_fnc_cleanup;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "REELING" }, "the server has the soldier's gun REELING", 5, [_ai]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" && { isNull (_this select 1) } }, "once the hook is back the soldier's gun is LOADED and the line is gone",
        (agh_gunRange / agh_reelSpeed) + 3, [_ai, _l2]] call skd_fnc_waitUntil;
    ["server", { (_this select 0) ammo "agh_gun" }, "==", 1, "the soldier's gun holds its hook", 5, [_ai]] call skd_fnc_expectOn;
}] call skd_fnc_step;
