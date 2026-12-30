// @check US-028 The empty grapple gun launches nothing; it loads its round by the inventory and by the game's reload and fires it, loads nothing by itself, takes no grappling hook and no 40mm round, and its round taken out is no throwable, is offered by no Place hook, and loads again
// @tags acceptance acceptance-m17 acceptance-m07 US-028 ITM-04 GUN-01 GUN-06
// @setups sp-cba
// @timeout 200
//
// US-028 criteria 1 to 3; the dry click and the empty muzzle are the user's look. p1 stands on open ground and fires up
// and away.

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
    ["p1", { [isNil { acc_m17_shot get "fire" }, player ammo "agh_gun", currentWeapon player] }, "==", [true, 0, "agh_gun"], "after ten pulls nothing has left the gun in p1's hand", 1] call skd_fnc_expectOn;
}] call skd_fnc_step;

["it loads its round, fires it, and loads nothing by itself", {
    params ["_here"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { { player addMagazine _x } forEach ["agh_gunhook_long", "agh_gunhook_long"]; true }] call skd_fnc_on;
    [["agh_gunhook_long"] call (_m17 get "drag"), "==", ["agh_gunhook_long"], "dragged onto the gun, the round loads"] call skd_fnc_expect;
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [(_shot select 0) select [3, 2], "==", ["agh_gunhook_long", "agh_gun"], "the round leaves the gun"] call skd_fnc_expect;
    [3, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [player ammo "agh_gun", magazines player] }, "==", [0, ["agh_gunhook_long"]], "3 s later the gun is empty, the other round still carried", 1] call skd_fnc_expectOn;
    // The other by the game's reload, fired in the first frame the game lets p1, with nothing of the shot touched.
    private _m07 = call skd_lib_acceptance_m07;
    [["agh_gun"] call (_m07 get "snap"), "agh_gunhook_long", "loaded by the game's reload and fired at once"] call (_m07 get "firedNotThrown");
}, [_here]] call skd_fnc_step;

["a round taken out is a round again", {
    params ["_here"];
    private _m17 = call skd_lib_acceptance_m17;
    // On a roof's edge, where a hook could be placed.
    private _g = getTerrainHeightASL [100, 118];
    [100, 130, _g] call ((call skd_lib_acceptance_m14) get "block");
    [[100, 125.6, _g + 9], 180] call (_m17 get "standAt");
    ["p1", { player addMagazine "agh_gunhook_long"; true }] call skd_fnc_on;
    call (_m17 get "load");
    ["p1", { player removeHandgunItem "agh_gunhook_long"; player addMagazine "agh_gunhook_long"; true }] call skd_fnc_on;
    ["p1", { [player ammo "agh_gun", magazines player] }, "==", [0, ["agh_gunhook_long"]], "the round is out of the gun and carried", 3] call skd_fnc_expectOn;
    [1.2] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [(currentThrowable player) param [0, ""], (["Place hook (15 m)", "Place hook (30 m)"] findIf { [_x] call ((call skd_lib_acceptance_m00) get "offered") }) >= 0] }, "==", ["", false], "it is no throwable, and Place hook is not offered for it", 1] call skd_fnc_expectOn;
    ["p1", { player addMagazine "agh_hook_short"; true }] call skd_fnc_on;
    ["p1", { ["Place hook (15 m)"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", true, "there it is offered for a hook", 3] call skd_fnc_expectOn;
    ["p1", { player removeMagazine "agh_hook_short"; true }] call skd_fnc_on;
    [call (_m17 get "load"), "==", ["agh_gunhook_long"], "it loads again"] call skd_fnc_expect;
    [_here, 180] call (_m17 get "standAt");
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [(_shot select 0) select 3, "==", "agh_gunhook_long", "and fires"] call skd_fnc_expect;
}, [_here]] call skd_fnc_step;

["the gun takes nothing else", {
    private _m17 = call skd_lib_acceptance_m17;
    // The 15 m gun hook of release 0.1.0 is hidden and works as the round (spec/07-tech-stack.md, section 6.1).
    {
        private _list = _x apply { toLower _x };
        _list = _list arrayIntersect _list;
        _list sort true;
        [_list, "==", ["agh_gunhook_long", "agh_gunhook_short"], "the gun's magazines are its round and the hidden one of release 0.1.0"] call skd_fnc_expect;
    } forEach (["p1", { [getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "magazines"), compatibleMagazines "agh_gun"] }] call skd_fnc_on);
    private _others = ["agh_hook_short", "agh_hook_long", "agh_40mm"];
    {
        ["p1", { player addMagazine (_this select 0); true }, [_x]] call skd_fnc_on;
        [_x, false] call (_m17 get "drag");
        ["p1", { [player ammo "agh_gun", handgunMagazine player] }, "==", [0, []], format ["dragged onto it, %1 does not go into the gun", _x], 1] call skd_fnc_expectOn;
    } forEach ["agh_hook_short", "agh_40mm"];
    // Carried anew: the drag by script takes any magazine that does not fit away (tests/acceptance/docs/m17-suite.md).
    ["p1", { { player removeMagazine _x } forEach (magazines player); { player addMagazine _x } forEach _this; true }, _others] call skd_fnc_on;
    [false] call (_m17 get "load");
    ["p1", { private _c = magazines player; _c sort true; [player ammo "agh_gun", handgunMagazine player, _c] }, "==", [0, [], ["agh_40mm", "agh_hook_long", "agh_hook_short"]], "the reload puts neither a hook nor a 40mm round in, and p1 still carries them", 1] call skd_fnc_expectOn;
}] call skd_fnc_step;
