// @check US-028 The empty grapple gun launches nothing and clicks dry, takes no placed hook, gives a hook taken out to throw, and is dropped tied without the rope changing
// @tags backend backend-m17 backend-gun US-028 ITM-04 GUN-01
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-028 (docs/grapple-gun.md, "Loading"). p1 has the grapple gun in hand with no hook in it and a short hook in the
// inventory, and pulls the trigger four times: nothing leaves (no FiredMan), the gun holds no round, the mod loads
// nothing, and the gun's config has a dry sound. The gun's magazines name no placed hook and no 40mm round, and the
// game's load action given a placed hook leaves the gun empty. A loaded short hook taken out of the gun is a short
// hook in the inventory, which the game's throw throws. Fired at the face below lip A and tied on foot, p1 drops the
// gun: the rope stays up with p1 its holder on foot, and its state is as it was. That the empty gun shows no hook in
// its muzzle is the model's (the selection hook, hidden by the source isEmpty, docs/assets.md), which a script cannot
// read, and the user's to see in G7.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_soundPlayed"] call skd_fnc_record;
["server", "agh_decided"] call skd_fnc_record;

["the empty gun: the trigger launches nothing, the gun clicks dry and the mod loads nothing", {
    ["p1", _scene, 8] call (bk_gun get "stand");
    private _r = ["p1", {
        params ["_u"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        _u addWeapon "agh_gun";
        _u addMagazine "agh_hook_short";
        _u selectWeapon "agh_gun";
        private _t = diag_tickTime;
        waitUntil { currentWeapon _u isEqualTo "agh_gun" || { diag_tickTime - _t > 10 } };
        sleep 1.5;
        bk_us028Shots = 0;
        private _eh = _u addEventHandler ["FiredMan", { bk_us028Shots = bk_us028Shots + 1 }];
        for "_i" from 1 to 4 do {
            _u forceWeaponFire ["agh_gun", "agh_single"];
            private _t1 = diag_tickTime;
            waitUntil { diag_tickTime - _t1 > 0.7 };
        };
        _u removeEventHandler ["FiredMan", _eh];
        [currentWeapon _u, bk_us028Shots, _u ammo "agh_gun", handgunMagazine _u, "agh_hook_short" in magazines _u,
            (getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "drySound")) param [0, ""]]
    }, [_p1], 30] call skd_fnc_on;
    ["the weapon in hand, the shots, rounds in the gun, its magazine, the short hook still carried, the dry sound", _r] call skd_fnc_evidence;
    [_r select 0, "==", "agh_gun", "the gun is in hand"] call skd_fnc_expect;
    [_r select 1, "==", 0, "nothing launches"] call skd_fnc_expect;
    [[_r select 2, _r select 3], "==", [0, []], "the gun stays empty: the mod loads nothing"] call skd_fnc_expect;
    [_r select 4, "==", true, "the short hook stays in the inventory"] call skd_fnc_expect;
    [_r select 5, "!=", "", "the gun clicks dry: it has a dry sound"] call skd_fnc_expect;
    [count (["server", "agh_decided"] call skd_fnc_events), "==", 0, "no hook was decided"] call skd_fnc_expect;
}] call skd_fnc_step;

["the gun takes no placed hook and no 40mm round", {
    private _r = ["p1", {
        params ["_u"];
        _u addItem "agh_placed_short";
        private _mags = (compatibleMagazines "agh_gun") apply { toLowerANSI _x };
        // The game's load action given the placed hook, as a drag of it onto the gun.
        _u action ["loadMagazine", _u, _u, 0, 0, "agh_gun", "agh_gun"];
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 2 };
        [_mags, _u ammo "agh_gun", handgunMagazine _u]
    }, [_p1], 20] call skd_fnc_on;
    ["the gun's magazines, its rounds and magazine after a load given a placed hook", _r] call skd_fnc_evidence;
    [(_r select 0) select { (_x find "placed") >= 0 || { (_x find "40mm") >= 0 } || { (_x find "1rnd") >= 0 } }, "==", [], "no placed hook and no 40mm round among the gun's magazines"] call skd_fnc_expect;
    [_r select 1, "==", 0, "the gun stays empty"] call skd_fnc_expect;
}] call skd_fnc_step;

["a short hook taken out of the gun is a short hook again, which the game's throw throws", {
    ["p1", { [_this select 0, "agh_hook_short"] call (call skd_lib_backend_gun get "load") }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "the short hook loads", 15, [_p1]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_u"];
        private _before = { _x isEqualTo "agh_hook_short" } count magazines _u;
        // Out of the gun into the inventory, as the inventory's drag out of the gun does.
        _u removeHandgunItem "agh_hook_short";
        _u addMagazine "agh_hook_short";
        [_before, { _x isEqualTo "agh_hook_short" } count magazines _u, _u ammo "agh_gun"]
    }, [_p1]] call skd_fnc_on;
    ["short hooks carried before and after, rounds in the gun", _r] call skd_fnc_evidence;
    [[(_r select 1) - (_r select 0), _r select 2], "==", [1, 0], "the hook is in the inventory and the gun empty"] call skd_fnc_expect;
    private _stood = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _target = _stood vectorAdd [6, -4, 0];
    _target set [2, getTerrainHeightASL _target];
    private _thrown = ["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, "agh_hook_short", _target, 30], 30] call skd_fnc_on;
    ["the throw", _thrown] call skd_fnc_evidence;
    [(createHashMapFromArray _thrown) getOrDefault ["thrown", false], "==", true, "the hook leaves the hand"] call skd_fnc_expect;
    private _dec = ["server", "agh_decided", 10] call skd_fnc_waitEvent;
    [_dec select 1, "==", "agh_hook_short", "the server decides the thrown short hook"] call skd_fnc_expect;
}] call skd_fnc_step;

["fired and tied on foot, p1 drops the gun: the rope stays as it was, p1 its holder on foot", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_a"];
    private _before = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_onFoot", false], (_this select 0) getVariable ["agh_foot_len", -1], agh_ropeCount] }, [_a]] call skd_fnc_on;
    ["p1", {
        params ["_u"];
        private _h = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _h setPosASL getPosASL _u;
        _u action ["DropWeapon", _h, "agh_gun"];
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { handgunWeapon (_this select 0) isEqualTo "" }, "p1 drops the gun", 10, [_p1]] call skd_fnc_waitUntil;
    private _changed = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_onFoot", false], (_this select 0) getVariable ["agh_foot_len", -1], agh_ropeCount] isNotEqualTo (_this select 1) }, "the rope changed", 3, [_a, _before]] call skd_fnc_tryWaitUntil;
    ["the rope's holder, on foot, length on foot and the rope count before the drop", _before] call skd_fnc_evidence;
    [_changed, "==", false, "the rope stays as it was for 3 s after the drop"] call skd_fnc_expect;
    [["p1", { !isNil "agh_foot_hold" }] call skd_fnc_on, "==", true, "p1 still holds it on foot"] call skd_fnc_expect;
    ["server", { { deleteVehicle _x } forEach nearestObjects [_this select 0, ["GroundWeaponHolder"], 4]; true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;
