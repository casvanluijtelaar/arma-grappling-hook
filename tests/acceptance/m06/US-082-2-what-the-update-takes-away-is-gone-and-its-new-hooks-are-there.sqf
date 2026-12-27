// @check US-082-2 Release 0.1.0 has none of the old Advanced Grappling's item classes and no 40mm round, needs neither Advanced Urban Rappelling nor any mod but CBA, has the new hooks to throw, and a rope the server sets to 100 m
// @tags acceptance acceptance-m06 US-082 DOC-04 US-081 DOC-03
// @setups sp-cba
// @timeout 90
//
// US-082 criterion 2 and DOC-04: "the old item classes are gone, the 40mm round returns in a later
// release, and Advanced Urban Rappelling is not required"; US-081 criterion 2: CBA is required and
// ACE3 optional. What the release's note says is read by hand
// (tests/acceptance/docs/m06-suite.md, "The Workshop page and the change note"); this holds that the
// mod is so. The old classes are those of research/01-advanced-grappling.md, section 1.
// 1. Grenade_Grappling_Hook and 1Rnd_Grappling_Hook_shell are in no config class of magazines,
//    weapons, ammunition or vehicles, nor is any class of the old names' "grappling_hook".
// 2. The hooks that take their place, agh_hook_short and agh_hook_long, are public magazines.
// 3. No 40mm round: neither agh_40mm_short nor agh_40mm_long is there, and no launcher's magazine
//    well (CBA_40mm_M203, UGL_40x36) and no muzzle of the MX 3GL takes a magazine of the mod's.
// 4. Every addon the mod's addons require is the game's, CBA's or the mod's own, but for an addon
//    that skips itself where what it needs is missing (skipWhenMissingDependencies); and Advanced
//    Urban Rappelling is not loaded in this session, in which the mod runs.
// 5. The mod's version is 0.1.0, the one the release's key is named after (agh_0.1.0.bikey).
// 6. The long rope set to 100 m on the server hangs 100 m long.

private _r = ["p1", {
    private _all = [];
    {
        private _c = configFile >> _x;
        for "_i" from 0 to (count _c - 1) do { if (isClass (_c select _i)) then { _all pushBack toLower configName (_c select _i) } };
    } forEach ["CfgMagazines", "CfgWeapons", "CfgAmmo", "CfgVehicles"];
    private _wells = [];
    {
        { _wells append ((getArray _x) apply { toLower _x }) } forEach (configProperties [configFile >> "CfgMagazineWells" >> _x, "isArray _x", true]);
    } forEach ["CBA_40mm_M203", "UGL_40x36"];
    private _mx = [];
    { if (_x isNotEqualTo "this") then { _mx append ((compatibleMagazines ["arifle_MX_GL_F", _x]) apply { toLower _x }) } } forEach (getArray (configFile >> "CfgWeapons" >> "arifle_MX_GL_F" >> "muzzles"));
    private _needs = [];
    {
        if (getNumber (_x >> "skipWhenMissingDependencies") != 1) then { { _needs pushBackUnique toLower _x } forEach getArray (_x >> "requiredAddons") };
    } forEach ("(toLower configName _x) find 'agh_' == 0" configClasses (configFile >> "CfgPatches"));
    _needs sort true;
    [
        count _all,
        _all select { "grappling_hook" in _x },
        ["agh_hook_short", "agh_hook_long"] apply { getNumber (configFile >> "CfgMagazines" >> _x >> "scope") },
        _all select { "agh_40mm" in _x || { "agh_ammo_40mm" in _x } },
        [count _wells, count _mx, (_wells + _mx) select { _x find "agh_" == 0 }],
        _needs,
        (("true" configClasses (configFile >> "CfgPatches")) apply { toLower configName _x }) select { _x find "aur_" == 0 || { "rappel" in _x } },
        getText (configFile >> "CfgPatches" >> "agh_main" >> "versionStr")
    ]
}] call skd_fnc_on;
["[classes read, old classes, the new hooks' scope, 40mm classes of the mod, [magazines in the 40mm wells, the MX 3GL's, the mod's among them], addons the mod requires, rappelling addons loaded, the mod's version]", _r] call skd_fnc_evidence;
_r params ["_read", "_old", "_scope", "_forty", "_wells", "_needs", "_aur", "_version"];
[_read, ">", 5000, "the game's classes are read"] call skd_fnc_expect;
[_old, "==", [], "no class of the old Advanced Grappling's items is left"] call skd_fnc_expect;
[_scope, "==", [2, 2], "agh_hook_short and agh_hook_long are public"] call skd_fnc_expect;
[_forty, "==", [], "the mod has no 40mm round"] call skd_fnc_expect;
[(_wells select 0) > 0 && { (_wells select 1) > 0 }, "==", true, "the 40mm launchers' magazines are read"] call skd_fnc_expect;
[_wells select 2, "==", [], "no 40mm launcher takes a magazine of the mod's"] call skd_fnc_expect;
[count _needs, ">", 0, "the addons the mod requires are read"] call skd_fnc_expect;
[_needs select { !((_x find "a3" == 0) || { _x find "cba_" == 0 } || { _x find "extended_eventhandlers" == 0 } || { _x find "agh_" == 0 }) }, "==", [], "the mod requires no addon but the game's, CBA's and its own"] call skd_fnc_expect;
[_aur, "==", [], "Advanced Urban Rappelling is not loaded"] call skd_fnc_expect;
[_version, "==", "0.1.0", "the mod's version is the one the key is named after"] call skd_fnc_expect;

["a long rope set to 100 m hangs 100 m long", {
    call ((call skd_lib_acceptance_m00) get "cleanup");
    private _was = ["server", { agh_ropeLengthLong }] call skd_fnc_on;
    [{ ["agh_ropeLengthLong", _this select 0, 1, "server"] call CBA_settings_fnc_set }, [_was], "server"] call skd_fnc_cleanup;
    ["server", { ["agh_ropeLengthLong", 100, 1, "server"] call CBA_settings_fnc_set; true }] call skd_fnc_on;
    ["p1", { agh_ropeLengthLong }, "==", 100, "p1 has the long rope at 100 m", 5] call skd_fnc_expectOn;
    private _top = call ((call skd_lib_acceptance_m00) get "scene");
    private _a = [_top] call ((call skd_lib_acceptance_m00) get "putUp");
    [["p1", { (_this select 0) getVariable ["agh_length", -1] }, [_a]] call skd_fnc_on, "==", 100, "the rope is 100 m long"] call skd_fnc_expect;
}] call skd_fnc_step;
