// @check US-028 The empty grapple gun launches nothing; it loads a thrown hook, short or long, as a magazine, the last-fired version first, takes no placed hook and no 40mm round, never loads by itself, and a hook taken out of it can be thrown
// @tags acceptance acceptance-m17 US-028 ITM-04 GUN-01 GUN-06
// @setups sp-cba
// @timeout 240
//
// US-028 criteria 1 to 3 and ITM-04 (the dry click and the empty muzzle are the user's in G7).
// p1 stands on open ground at [100, 90] with the gun in hand:
// 1. Empty, with no hook carried, it pulls the trigger ten times (the engine's own fire): no hook
//    leaves, and the gun holds nothing.
// 2. Carrying the short hook, it drags it onto the gun (the game's LoadMagazine, as the
//    inventory's drag does): the gun holds agh_hook_short. Carrying the long one too, it drags
//    the long onto the gun: the gun holds agh_hook_long and the short is back in the inventory.
// 3. It fires the long hook up and away: it leaves as agh_hook_long. For 3 s after, with the short
//    hook carried, the gun stays empty: the mod loads nothing by itself.
// 4. Given another long hook, carried after the short one, the reload key (agh_fnc_gunReload)
//    loads the long hook, the version last fired.
// 5. agh_gun's magazines are agh_hook_short and agh_hook_long alone; dragging a 40mm round onto
//    it leaves the long hook in it.
// 6. The short hook, taken out of the gun by the swap in 2, is thrown with the game's throw.

private _m17 = call skd_lib_acceptance_m17;
[[]] call (_m17 get "begin");
private _here = [100, 90, getTerrainHeightASL [100, 90]];
[_here, 180] call (_m17 get "standAt");

["the empty gun launches nothing", {
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "arm") }, [[]]] call skd_fnc_on;
    for "_n" from 1 to 10 do {
        ["p1", { player forceWeaponFire ["agh_gun", "agh_single"]; true }] call skd_fnc_on;
        [0.2, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    };
    private _r = ["p1", { [isNil { acc_m17_shot get "fire" }, handgunMagazine player, player ammo "agh_gun", currentWeapon player] }] call skd_fnc_on;
    ["after ten pulls: [nothing fired, the gun's magazine, ammo, weapon in hand]", _r] call skd_fnc_evidence;
    [_r select 3, "==", "agh_gun", "p1 has the gun in hand"] call skd_fnc_expect;
    [_r select 0, "==", true, "no hook leaves the empty gun"] call skd_fnc_expect;
    [(_r select 1) isEqualTo [] || { (_r select 2) == 0 }, "==", true, "the gun holds nothing"] call skd_fnc_expect;
}] call skd_fnc_step;

["the gun takes the hooks as magazines", {
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_hook_short"; true }] call skd_fnc_on;
    private _in = ["agh_hook_short"] call (_m17 get "drag");
    [_in, "==", ["agh_hook_short"], "dragged onto the gun, the short hook loads"] call skd_fnc_expect;
    ["p1", { player addMagazine "agh_hook_long"; true }] call skd_fnc_on;
    _in = ["agh_hook_long"] call (_m17 get "drag");
    private _inv = ["p1", { magazines player }] call skd_fnc_on;
    ["after the swap: the gun's magazine, the inventory", [_in, _inv]] call skd_fnc_evidence;
    [_in, "==", ["agh_hook_long"], "dragged onto the gun, the long hook takes the short one's place"] call skd_fnc_expect;
    [_inv, "==", ["agh_hook_short"], "the short hook is back in the inventory"] call skd_fnc_expect;
}] call skd_fnc_step;

["fired, the gun loads nothing by itself", {
    params ["_here"];
    private _m17 = call skd_lib_acceptance_m17;
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [(_shot select 0) select 3, "==", "agh_hook_long", "the long hook leaves the gun"] call skd_fnc_expect;
    [3, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player ammo "agh_gun", magazines player] }] call skd_fnc_on;
    ["3 s after the shot: [ammo, magazines]", _r] call skd_fnc_evidence;
    [_r select 0, "==", 0, "the gun stays empty: the mod loads nothing by itself"] call skd_fnc_expect;
}, [_here]] call skd_fnc_step;

["the reload key loads the version last fired first", {
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_hook_long"; magazines player }] call skd_fnc_on;
    private _in = call (_m17 get "load");
    private _inv = ["p1", { magazines player }] call skd_fnc_on;
    ["reloaded: the gun's magazine, the inventory", [_in, _inv]] call skd_fnc_evidence;
    [_in, "==", ["agh_hook_long"], "the reload key loads the long hook, last fired, though the short one comes first"] call skd_fnc_expect;
}] call skd_fnc_step;

["the gun takes nothing but the hooks", {
    private _m17 = call skd_lib_acceptance_m17;
    private _cfg = ["p1", { [getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "magazines"), compatibleMagazines "agh_gun"] }] call skd_fnc_on;
    ["agh_gun's magazines and compatible magazines", _cfg] call skd_fnc_evidence;
    {
        private _list = _x apply { toLower _x };
        [_list arrayIntersect _list, "==", ["agh_hook_short", "agh_hook_long"], "agh_gun takes the two thrown hooks alone"] call skd_fnc_expect;
    } forEach _cfg;
    ["p1", { player addMagazine "1Rnd_HE_Grenade_shell"; true }] call skd_fnc_on;
    private _in = ["1Rnd_HE_Grenade_shell", false] call (_m17 get "drag");
    ["after dragging a 40mm round onto the gun: its magazine", _in] call skd_fnc_evidence;
    [_in, "==", ["agh_hook_long"], "the gun takes no 40mm round"] call skd_fnc_expect;
    ["p1", { player removeMagazine "1Rnd_HE_Grenade_shell"; true }] call skd_fnc_on;
}] call skd_fnc_step;

["a hook taken out of the gun is thrown", {
    params ["_here"];
    ["p1", { "agh_hook_short" in magazines player }, "p1 carries the short hook taken out of the gun", 3] call skd_fnc_waitUntil;
    private _shot = ["p1", "agh_hook_short", _here vectorAdd [0, -10, 0]] call ((call skd_lib_acceptance_m01) get "throw");
    ["the throw", _shot] call skd_fnc_evidence;
    [(_shot select 0) select 3, "==", "agh_hook_short", "p1 throws the short hook taken out of the gun"] call skd_fnc_expect;
}, [_here]] call skd_fnc_step;
