// @check US-028 The empty grapple gun launches nothing; it loads its own gun hooks, short or long, as magazines, by the inventory and the game's reload, takes no thrown hook and no 40mm round, never loads by itself, and a gun hook taken out of it is no throwable and loads again
// @tags acceptance acceptance-m17 US-028 ITM-04 GUN-01 GUN-06
// @setups sp-cba
// @timeout 300
//
// US-028 criteria 1 to 3 and ITM-04 (the dry click and the empty muzzle are the user's in G7).
// p1 stands on open ground at [100, 90] with the gun in hand:
// 1. Empty, with no hook carried, it pulls the trigger ten times (the engine's own fire): no hook
//    leaves, and the gun holds nothing.
// 2. Carrying the short gun hook, it drags it onto the gun (the game's LoadMagazine, as the
//    inventory's drag does): the gun holds agh_gunhook_short. Carrying the long one too, it drags
//    the long onto the gun: the gun holds agh_gunhook_long and the short is back in the inventory.
//    That short gun hook, taken out of the gun, is no throwable: the game's throwable
//    (currentThrowable) is not it, and none of p1's magazines is a thrown hook (ITM-04).
// 3. It fires the long hook up and away: it leaves as agh_gunhook_long. For 3 s after, with the
//    short gun hook carried, the gun stays empty: the mod loads nothing by itself.
// 4. Given another long gun hook, carried after the short one, the reload by script
//    (agh_fnc_gunReload, spec/07, section 6.5) loads the long one, the version last fired.
// 5. agh_gun's magazines, and the game's compatible magazines of it, are agh_gunhook_short and
//    agh_gunhook_long alone; dragging a thrown hook or a 40mm round onto it leaves the long gun
//    hook in it.
// 6. Fired again and carrying the short and the long thrown hook and no gun hook, the game's
//    reload and agh_fnc_gunReload leave the gun empty and both thrown hooks carried ("a thrown hook
//    does not load into the gun", ITM-04). Given back the short gun hook of 2, the game's reload
//    (the engine's `reload`) loads it (US-028 criteria 2 and 3), and it fires.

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

["the gun takes the gun hooks as magazines", {
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    private _in = ["agh_gunhook_short"] call (_m17 get "drag");
    [_in, "==", ["agh_gunhook_short"], "dragged onto the gun, the short gun hook loads"] call skd_fnc_expect;
    ["p1", { player addMagazine "agh_gunhook_long"; true }] call skd_fnc_on;
    _in = ["agh_gunhook_long"] call (_m17 get "drag");
    private _inv = ["p1", { [magazines player, currentThrowable player] }] call skd_fnc_on;
    ["after the swap: the gun's magazine, [the inventory, currentThrowable]", [_in, _inv]] call skd_fnc_evidence;
    [_in, "==", ["agh_gunhook_long"], "dragged onto the gun, the long gun hook takes the short one's place"] call skd_fnc_expect;
    [_inv select 0, "==", ["agh_gunhook_short"], "the short gun hook is back in the inventory, a gun hook again"] call skd_fnc_expect;
    [(_inv select 1) param [0, ""], "!=", "agh_gunhook_short", "the short gun hook taken out of the gun is not p1's throwable"] call skd_fnc_expect;
}] call skd_fnc_step;

["fired, the gun loads nothing by itself", {
    params ["_here"];
    private _m17 = call skd_lib_acceptance_m17;
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [(_shot select 0) select 3, "==", "agh_gunhook_long", "the long gun hook leaves the gun"] call skd_fnc_expect;
    [3, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player ammo "agh_gun", magazines player] }] call skd_fnc_on;
    ["3 s after the shot: [ammo, magazines]", _r] call skd_fnc_evidence;
    [_r select 0, "==", 0, "the gun stays empty: the mod loads nothing by itself"] call skd_fnc_expect;
}, [_here]] call skd_fnc_step;

["the reload by script loads the version last fired first", {
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_long"; magazines player }] call skd_fnc_on;
    private _in = call (_m17 get "scriptLoad");
    private _inv = ["p1", { magazines player }] call skd_fnc_on;
    ["reloaded: the gun's magazine, the inventory", [_in, _inv]] call skd_fnc_evidence;
    [_in, "==", ["agh_gunhook_long"], "agh_fnc_gunReload loads the long gun hook, last fired, though the short one comes first"] call skd_fnc_expect;
}] call skd_fnc_step;

["the gun takes nothing but the gun hooks", {
    private _m17 = call skd_lib_acceptance_m17;
    private _cfg = ["p1", { [getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "magazines"), compatibleMagazines "agh_gun"] }] call skd_fnc_on;
    ["agh_gun's magazines and compatible magazines", _cfg] call skd_fnc_evidence;
    {
        private _list = _x apply { toLower _x };
        _list = _list arrayIntersect _list;
        _list sort true;
        [_list, "==", ["agh_gunhook_long", "agh_gunhook_short"], "agh_gun takes the two gun hooks alone"] call skd_fnc_expect;
    } forEach _cfg;
    {
        ["p1", { player addMagazine (_this select 0); true }, [_x]] call skd_fnc_on;
        private _in = [_x, false] call (_m17 get "drag");
        [format ["after dragging %1 onto the gun: its magazine", _x], _in] call skd_fnc_evidence;
        [_in, "==", ["agh_gunhook_long"], format ["the gun takes no %1", _x]] call skd_fnc_expect;
        ["p1", { player removeMagazine (_this select 0); true }, [_x]] call skd_fnc_on;
    } forEach ["agh_hook_short", "1Rnd_HE_Grenade_shell"];
}] call skd_fnc_step;

["no thrown hook loads by the reload; a gun hook taken out loads again", {
    params ["_here"];
    private _m17 = call skd_lib_acceptance_m17;
    [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    ["p1", {
        acc_m17_kept = (magazines player) select { _x isEqualTo "agh_gunhook_short" };
        { player removeMagazine _x } forEach acc_m17_kept;
        player addMagazine "agh_hook_short"; player addMagazine "agh_hook_long";
        true
    }] call skd_fnc_on;
    private _a = [false] call (_m17 get "load");
    private _b = [false] call (_m17 get "scriptLoad");
    private _r = ["p1", { [player ammo "agh_gun", handgunMagazine player, magazines player] }] call skd_fnc_on;
    ["with thrown hooks alone, after the game's reload and agh_fnc_gunReload: [ammo, the gun's magazine, magazines]", [_a, _b, _r]] call skd_fnc_evidence;
    [(_r select [0, 2]), "==", [0, []], "neither the game's reload nor agh_fnc_gunReload loads a thrown hook into the gun"] call skd_fnc_expect;
    private _thrown = (_r select 2) select { _x in ["agh_hook_short", "agh_hook_long"] };
    _thrown sort true;
    [_thrown, "==", ["agh_hook_long", "agh_hook_short"], "both thrown hooks are still carried"] call skd_fnc_expect;
    ["p1", { { player removeMagazine _x } forEach ["agh_hook_short", "agh_hook_long"]; { player addMagazine _x } forEach acc_m17_kept; true }] call skd_fnc_on;
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_short"], "the game's reload loads the short gun hook taken out of the gun in step 2"] call skd_fnc_expect;
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [((_shot select 0) select [3, 2]), "==", ["agh_gunhook_short", "agh_gun"], "it fires"] call skd_fnc_expect;
}, [_here]] call skd_fnc_step;
