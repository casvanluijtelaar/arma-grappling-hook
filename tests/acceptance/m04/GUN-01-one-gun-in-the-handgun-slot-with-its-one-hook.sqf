// @check GUN-01 The grapple gun is one weapon of the handgun slot, takes its one hidden hook alone, is loaded by the server when taken up, and fires its hook
// @tags acceptance acceptance-m04 GUN-01 ITM-04 US-003
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// GUN-01 and the classes of spec/07-tech-stack.md, 6.1, as docs/grapple-gun.md, "The items",
// gives them. The config: agh_gun is a handgun (type 2) named "Grapple gun", weighing 5 kg
// (mass 110, section 2 "Weights"), with the one fire mode agh_single, taking agh_gun_hook alone;
// agh_gun_hook is hidden (scope 1), one round of agh_ammo_gun. A soldier that takes the gun up
// has it in the handgun slot, and a P07 taken up after it leaves one handgun; the server has the
// gun LOADED within 0.5 s of seeing it carried (docs/grapple-gun.md, "The gun's state") and its
// machine one round in it. p1 fires it with the engine's fire and the hook leaves the muzzle at
// 80 m/s; the server has it HOOK_OUT. The shot's sound, the firing animation and the recoil are
// the user's in G7.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];

["the gun's config", {
    private _c = ["p1", {
        private _w = configFile >> "CfgWeapons" >> "agh_gun";
        private _mg = configFile >> "CfgMagazines" >> "agh_gun_hook";
        [getNumber (_w >> "type"), getText (_w >> "displayName"), getNumber (_w >> "WeaponSlotsInfo" >> "mass"), getArray (_w >> "modes"), compatibleMagazines "agh_gun", getNumber (_mg >> "scope"), getNumber (_mg >> "count"), getText (_mg >> "ammo"), getNumber (_w >> "scope")]
    }] call skd_fnc_on;
    ["[agh_gun type, display name, mass, modes, magazines it takes, agh_gun_hook scope, count, ammo, agh_gun scope]", _c] call skd_fnc_evidence;
    [_c select 0, "==", 2, "agh_gun is a weapon of the handgun slot (type 2)"] call skd_fnc_expect;
    [_c select 1, "==", "Grapple gun", "its display name is Grapple gun"] call skd_fnc_expect;
    [_c select 2, "==", 110, "it weighs 5 kg, mass 110"] call skd_fnc_expect;
    [_c select 3, "==", ["agh_single"], "it has the one fire mode agh_single"] call skd_fnc_expect;
    [_c select 4, "==", ["agh_gun_hook"], "it takes the magazine agh_gun_hook alone"] call skd_fnc_expect;
    [_c select [5, 3], "==", [1, 1, "agh_ammo_gun"], "agh_gun_hook is hidden (scope 1), one round of agh_ammo_gun"] call skd_fnc_expect;
    [_c select 8, "==", 2, "the gun itself shows among weapons (scope 2)"] call skd_fnc_expect;
}] call skd_fnc_step;

["a soldier that takes the gun up has it in the handgun slot, loaded by the server within 0.5 s", {
    ([] call ((call skd_lib_acceptance_m03) get "other")) params ["_who", "_other"];
    [{ if (!isNil "acc_m04_carryEh") then { removeMissionEventHandler ["EachFrame", acc_m04_carryEh]; acc_m04_carryEh = nil } }, [], "server"] call skd_fnc_cleanup;
    ["server", {
        params ["_u"];
        acc_m04_carry = -1; acc_m04_load = -1;
        acc_m04_carryEh = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_u"];
            if (acc_m04_carry < 0 && { (handgunWeapon _u) isEqualTo "agh_gun" }) then { acc_m04_carry = diag_tickTime };
            if (acc_m04_load < 0 && { (_u getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }) then { acc_m04_load = diag_tickTime };
            if (acc_m04_carry >= 0 && { acc_m04_load >= 0 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
        }, [_u]];
        true
    }, [_other]] call skd_fnc_on;
    [_who, { params ["_u"]; removeAllWeapons _u; _u addWeapon "hgun_P07_F"; _u addWeapon "agh_gun"; true }, [_other]] call skd_fnc_on;
    ["server", { acc_m04_carry >= 0 && { acc_m04_load >= 0 } }, "the server sees the gun carried and has it LOADED", 10] call skd_fnc_waitUntil;
    private _t = ["server", { [acc_m04_carry, acc_m04_load] }] call skd_fnc_on;
    [_who, { ((_this select 0) ammo "agh_gun") == 1 }, "the soldier's machine has one round in the gun", 5, [_other]] call skd_fnc_waitUntil;
    private _slot = [_who, { params ["_u"]; [handgunWeapon _u, (weapons _u) select { getNumber (configFile >> "CfgWeapons" >> _x >> "type") == 2 }] }, [_other]] call skd_fnc_on;
    ["on the server's clock [carried, LOADED]; [handgun, handguns carried]", [_t, _slot]] call skd_fnc_evidence;
    [(_t select 1) - (_t select 0), "<=", 0.5, "the server has the gun LOADED within 0.5 s of seeing it carried"] call skd_fnc_expect;
    [_slot select 0, "==", "agh_gun", "the gun is in the handgun slot"] call skd_fnc_expect;
    [count (_slot select 1), "==", 1, "the soldier carries one handgun: the gun takes the sidearm's slot"] call skd_fnc_expect;
    [_who, { params ["_u"]; _u addWeapon "hgun_P07_F"; [handgunWeapon _u, (weapons _u) select { getNumber (configFile >> "CfgWeapons" >> _x >> "type") == 2 }] }, [_other]] call skd_fnc_on;
    private _after = [_who, { params ["_u"]; (weapons _u) select { getNumber (configFile >> "CfgWeapons" >> _x >> "type") == 2 } }, [_other]] call skd_fnc_on;
    ["handguns the soldier carries after a P07 is taken up too", _after] call skd_fnc_evidence;
    [count _after, "==", 1, "a sidearm taken up after the gun leaves one weapon in the handgun slot"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires the gun and its hook leaves the muzzle", {
    params ["_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    private _unit = ["p1"] call skd_fnc_player;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    (["p1", { [handgunWeapon player, (weapons player) select { getNumber (configFile >> "CfgWeapons" >> _x >> "type") == 2 }] }] call skd_fnc_on) params ["_hg", "_hgs"];
    [[_hg, _hgs], "==", ["agh_gun", ["agh_gun"]], "p1 carries the gun in the handgun slot, and no sidearm"] call skd_fnc_expect;
    (([_top, _fy] call (_m4 get "skyShot")) select 0) params ["_fire"];
    ["the shot: [tick, muzzle ASL, velocity, magazine, right hand, feet]", _fire] call skd_fnc_evidence;
    [_fire select 3, "==", "agh_gun_hook", "the gun fires its own hook, agh_gun_hook"] call skd_fnc_expect;
    [abs ((vectorMagnitude (_fire select 2)) - 80), "<", 2, "the hook leaves the muzzle at 80 m/s"] call skd_fnc_expect;
    private _gs = ["server", { (missionNamespace getVariable ["acc_m04_gs", []]) apply { _x select 1 } }] call skd_fnc_on;
    ["the gun's states on the server since before the shot", _gs] call skd_fnc_evidence;
    ["HOOK_OUT" in _gs, "==", true, "the server has the gun HOOK_OUT after the shot"] call skd_fnc_expect;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy]] call skd_fnc_step;
