// @check US-028-3 Once the hook is back the gun fires again, and nothing was taken from the inventory to load it
// @tags acceptance acceptance-m04 US-028 ITM-04 GUN-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-028 criterion 3 and ITM-04's "needs nothing to fire but its own hook". p1 carries the gun, a
// P07 magazine, a hand grenade, a smoke grenade and a first aid kit. It fires past the range; once
// the server has the gun LOADED its machine has one round in the gun, and p1's magazines and items
// are what they were before the shot. Then the trigger fires the gun again: the hook leaves the
// muzzle and the server has it HOOK_OUT.

private _m4 = call skd_lib_acceptance_m04;
([["16Rnd_9x21_Mag", "HandGrenade", "SmokeShell"], ["FirstAidKit"]] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["the hook comes back and nothing is taken from the inventory", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    private _inv = { private _m = magazines player; _m sort true; private _i = items player; _i sort true; [_m, _i] };
    private _before = ["p1", _inv] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    [_top, _fy] call (_m4 get "skyShot");
    ["p1", _unit] call (_m4 get "loaded");
    private _after = ["p1", _inv] call skd_fnc_on;
    ["p1's [magazines, items] before the shot and once the gun is loaded again", [_before, _after]] call skd_fnc_evidence;
    [count (_before select 0), ">=", 3, "p1 carries the magazines the check gave it (the check's staging)"] call skd_fnc_expect;
    [_after, "==", _before, "loading the gun took nothing from p1's inventory"] call skd_fnc_expect;
    ["p1", { player ammo "agh_gun" }, "==", 1, "the gun holds one round", 3] call skd_fnc_expectOn;
}, [_top, _fy, _unit]] call skd_fnc_step;

["the gun fires again", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    (([_top, _fy] call (_m4 get "skyShot")) select 0) params ["_fire"];
    [_fire select 3, "==", "agh_gun_hook", "the hook leaves the muzzle"] call skd_fnc_expect;
    ["server", { "HOOK_OUT" in ((missionNamespace getVariable ["acc_m04_gs", []]) apply { _x select 1 }) }, "the server has the gun HOOK_OUT again", 5] call skd_fnc_waitUntil;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;
