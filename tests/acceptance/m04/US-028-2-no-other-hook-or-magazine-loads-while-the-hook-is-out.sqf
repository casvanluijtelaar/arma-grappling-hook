// @check US-028-2 While the gun's hook is out, neither a spare hook nor another magazine can be loaded into it, by the inventory or a reload
// @tags acceptance acceptance-m04 US-028 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-028 criterion 2 and ITM-04. The gun takes the magazine agh_gun_hook alone (its config, GUN-01).
// p1 fires past the range, and while p1 reads the gun REELING, p1's machine puts a spare
// agh_gun_hook in its inventory and reloads (the engine's reload, as the reload key does): the
// spare is gone from the inventory within 1 s (docs/grapple-gun.md: within half a second, on the
// server's watch, the network's time on top), and the gun holds no round in any frame until the
// server has it LOADED. Then a P07's magazine is put in and reloaded: the gun still holds no
// round, nor the P07 magazine. Once the server loads the gun it holds one round of its hook, and
// the P07 magazine is still in the inventory.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["a spare hook and a P07 magazine do not load while the hook is out", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    [_top, _fy] call (_m4 get "skyShot");
    ["p1", { (player getVariable ["agh_gunState", ""]) isEqualTo "REELING" }, "p1 reads the gun REELING", 5] call skd_fnc_waitUntil;
    ["p1", {
        acc_m04_rows = [];
        acc_m04_spareAt = diag_tickTime;
        acc_m04_rowsEh = addMissionEventHandler ["EachFrame", {
            if (count acc_m04_rows < 3000) then { acc_m04_rows pushBack [diag_tickTime, player ammo "agh_gun", "agh_gun_hook" in magazines player, currentMagazine player, player getVariable ["agh_gunState", ""]] };
        }];
        player addMagazine "agh_gun_hook";
        reload player;
        true
    }] call skd_fnc_on;
    [{ if (!isNil "acc_m04_rowsEh") then { removeMissionEventHandler ["EachFrame", acc_m04_rowsEh]; acc_m04_rowsEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    private _gone = ["p1", { !("agh_gun_hook" in magazines player) }, "the spare hook goes from the inventory", 3] call skd_fnc_tryWaitUntil;
    private _took = ["p1", { private _i = acc_m04_rows findIf { !(_x select 2) && { (_x select 0) > acc_m04_spareAt } }; if (_i < 0) then { -1 } else { ((acc_m04_rows select _i) select 0) - acc_m04_spareAt } }] call skd_fnc_on;
    ["the spare hook gone; s from it put in on p1's clock", [_gone, _took]] call skd_fnc_evidence;
    [_gone && { _took >= 0 } && { _took <= 1 }, "==", true, "a spare hook in the inventory goes within 1 s"] call skd_fnc_expect;
    ["p1", { player addMagazine "16Rnd_9x21_Mag"; reload player; true }] call skd_fnc_on;
    [3] call (_m4 get "pass");
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the server loads the gun once its hook is back", 15, [_unit]] call skd_fnc_waitUntil;
    ["p1", { (player ammo "agh_gun") == 1 }, "p1's gun holds its hook", 5] call skd_fnc_waitUntil;
    private _r = ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m04_rowsEh]; acc_m04_rowsEh = nil;
        private _i = acc_m04_rows findIf { (_x select 4) isEqualTo "LOADED" };
        private _before = if (_i < 0) then { acc_m04_rows } else { acc_m04_rows select [0, _i] };
        [count _before, _before select { (_x select 1) != 0 }, (acc_m04_rows apply { _x select 3 }) arrayIntersect (acc_m04_rows apply { _x select 3 }), "16Rnd_9x21_Mag" in magazines player, currentMagazine player, player ammo "agh_gun"]
    }] call skd_fnc_on;
    ["[frames before LOADED, those with a round in the gun, the gun's magazines seen, the P07 magazine still carried, the gun's magazine now, rounds now]", _r] call skd_fnc_evidence;
    [_r select 0, ">", 10, "frames were read while the hook was out"] call skd_fnc_expect;
    [_r select 1, "==", [], "no frame before the server loads it has a round in the gun"] call skd_fnc_expect;
    ["16Rnd_9x21_Mag" in (_r select 2), "==", false, "the P07 magazine never goes into the gun"] call skd_fnc_expect;
    [_r select [3, 3], "==", [true, "agh_gun_hook", 1], "loaded by the server, the gun holds one round of its hook and the P07 magazine is still carried"] call skd_fnc_expect;
}, [_top, _fy, _unit]] call skd_fnc_step;
