// @check US-015 US-038 The Arsenal shows the grapple gun, the hooks of 15 m and 30 m, the gun's round and the 40mm round and no other hook, each with its name, weight, model and picture; p1 takes each from a crate, a saved kit gives them back, and what release 0.1.0 handed out puts up the rope of the item it became and comes back as it
// @tags acceptance acceptance-m07 US-015 US-038 ITM-01 ITM-02 ITM-03 ITM-04 M06-006
// @setups sp-cba
// @timeout 180
//
// US-015 criteria 1 and 2 and US-038 criteria 1 to 4; US-015's criterion 3 is in US-018's check. The kit is saved in the
// mission and not in the player's profile. Whether a picture says what it is, is the user's look.

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 118];
[100, 130, _g] call (_m14 get "block");
[[100, 112, _g]] call ((call skd_lib_acceptance_m17) get "standAt");

["what the Arsenal lists", {
    [{ (uiNamespace getVariable ["RscDisplayArsenal", displayNull]) closeDisplay 2 }, [], "p1"] call skd_fnc_cleanup;
    // In one frame, by isNil: read over many frames the Arsenal's thousands of entries take over 10 s.
    private _list = { isNil {
        private _d = uiNamespace getVariable ["RscDisplayArsenal", displayNull];
        private _rows = [];
        private _read = 0;
        {
            private _c = _x;
            if (ctrlType _c == 5) then { for "_i" from 0 to (lbSize _c) - 1 do { _read = _read + 1; if ("agh_" in toLower (_c lbData _i)) then { _rows pushBackUnique [_c lbData _i, _c lbText _i] } } };
            if (ctrlType _c == 102) then { for "_i" from 0 to ((lnbSize _c) select 0) - 1 do { _read = _read + 1; if ("agh_" in toLower (_c lnbData [_i, 0])) then { _rows pushBackUnique [_c lnbData [_i, 0], _c lnbText [_i, 1]] } } };
        } forEach (allControls _d);
        _rows sort true;
        acc_m07_list = [_read, _rows];
    }; acc_m07_list };
    ["p1", { ["Open", [true]] spawn BIS_fnc_arsenal; true }] call skd_fnc_on;
    ["p1", { ((lnbSize ((uiNamespace getVariable ["RscDisplayArsenal", displayNull]) displayCtrl 986)) param [0, 0]) > 100 }, "the Arsenal is open and its lists are filled", 40] call skd_fnc_waitUntil;
    private _r = ["p1", _list] call skd_fnc_on;
    ["[entries read, the mod's]", _r] call skd_fnc_evidence;
    [_r select 1, "==", [
        ["agh_40mm", "40 mm Grapple Round (100 m)"], ["agh_gun", "Grapple gun"], ["agh_gunhook_long", "Grapple Gun Round (100 m)"],
        ["agh_hook_long", "Grappling Hook (30 m)"], ["agh_hook_short", "Grappling Hook (15 m)"]
    ], "the Arsenal shows the gun, the two hooks and the two rounds, and nothing else of the mod"] call skd_fnc_expect;
    ["p1", { (uiNamespace getVariable ["RscDisplayArsenal", displayNull]) closeDisplay 2; true }] call skd_fnc_on;
    ["p1", { isNull (uiNamespace getVariable ["RscDisplayArsenal", displayNull]) && { call ((call skd_lib_acceptance_m00) get "standing") } }, "the Arsenal is closed", 15] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["each has its weight, model and picture", {
    private _rows = ["p1", {
        private _own = {
            params ["_path", "_ext"];
            private _p = toLower _path;
            if ((_p select [0, 1]) isEqualTo "\") then { _p = _p select [1] };
            if !((_p select [count _p - 4]) isEqualTo _ext) then { _p = _p + _ext };
            ((_p select [0, 13]) isEqualTo "z\agh\addons\") && { fileExists _p }
        };
        (["agh_hook_short", "agh_hook_long", "agh_gunhook_long", "agh_40mm", "agh_gun"] apply { [_x, configFile >> (["CfgMagazines", "CfgWeapons"] select (_x isEqualTo "agh_gun")) >> _x] }) apply {
            _x params ["_class", "_c"];
            [_class, if (_class isEqualTo "agh_gun") then { getNumber (_c >> "WeaponSlotsInfo" >> "mass") } else { getNumber (_c >> "mass") },
                if (_class isEqualTo "agh_gun") then { "" } else { getText (_c >> "displayNameShort") },
                [getText (_c >> "model"), ".p3d"] call _own, [getText (_c >> "picture"), ".paa"] call _own]
        }
    }] call skd_fnc_on;
    [_rows, "==", [
        ["agh_hook_short", 22, "Hook 15 m", true, true], ["agh_hook_long", 44, "Hook 30 m", true, true], ["agh_gunhook_long", 66, "Grapple 100 m", true, true],
        ["agh_40mm", 66, "40 mm Grapple", true, true], ["agh_gun", 110, "", true, true]
    ], "[class, mass, short name, a model and a picture of the mod's own that the game finds]"] call skd_fnc_expect;
}] call skd_fnc_step;

["from a crate, and in a saved kit", {
    params ["_g"];
    private _all = ["agh_hook_short", "agh_hook_long", "agh_gunhook_long", "agh_40mm"];
    private _crate = ["B_supplyCrate_F", [100, 113.5, _g]] call ((call skd_lib_acceptance_m02) get "make");
    private _loads = ["server", {
        params ["_c", "_all"];
        clearMagazineCargoGlobal _c; clearWeaponCargoGlobal _c; clearItemCargoGlobal _c; clearBackpackCargoGlobal _c;
        private _empty = loadAbs _c;
        { _c addMagazineCargoGlobal [_x, 1] } forEach _all;
        _c addWeaponCargoGlobal ["agh_gun", 1];
        (loadAbs _c) - _empty
    }, [_crate, _all]] call skd_fnc_on;
    [abs (_loads - 308), "<", 0.5, "the crate weighs what is in it"] call skd_fnc_expect;
    ["p1", { player addBackpack "B_AssaultPack_khk"; true }] call skd_fnc_on;
    {
        ["p1", { (_this select 1) in magazineCargo (_this select 0) }, "p1 has the crate's contents", 5, [_crate, _x]] call skd_fnc_waitUntil;
        ["p1", { params ["_c", "_i"]; player action ["TakeMagazine", _c, _i]; true }, [_crate, _x]] call skd_fnc_on;
        ["p1", { (_this select 0) in magazines player }, "==", true, format ["p1 takes %1 from the crate", _x], 5, [_x]] call skd_fnc_expectOn;
    } forEach _all;
    ["p1", { player action ["TakeWeapon", _this select 0, "agh_gun"]; true }, [_crate]] call skd_fnc_on;
    ["p1", { (handgunWeapon player) isEqualTo "agh_gun" }, "==", true, "p1 takes the gun from the crate", 5] call skd_fnc_expectOn;
    // Handed out loaded, with a spare.
    call ((call skd_lib_acceptance_m17) get "load");
    private _read = { private _x = magazines player; _x sort true; [handgunWeapon player, handgunMagazine player, _x] };
    ["p1", { player addMagazine "agh_gunhook_long"; [player, [missionNamespace, "acc_m07_kit"]] call BIS_fnc_saveInventory; removeAllWeapons player; { player removeMagazine _x } forEach (magazines player); true }] call skd_fnc_on;
    ["p1", _read, "==", ["", [], []], "p1 has nothing of it", 5] call skd_fnc_expectOn;
    ["p1", { [player, [missionNamespace, "acc_m07_kit"]] call BIS_fnc_loadInventory; true }] call skd_fnc_on;
    ["p1", _read, "==", ["agh_gun", ["agh_gunhook_long"], ["agh_40mm", "agh_gunhook_long", "agh_hook_long", "agh_hook_short"]], "the saved kit gives the gun loaded, the hooks, the 40mm round and the spare", 5] call skd_fnc_expectOn;
}, [_g]] call skd_fnc_step;

{
    [format ["%1 of release 0.1.0", _x select 0], {
        params ["_old", "_new", "_length", "_g"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        // Out of a crate and in a loadout.
        private _crate = ["B_supplyCrate_F", [110, 112, _g]] call ((call skd_lib_acceptance_m02) get "make");
        ["server", {
            params ["_c", "_old"];
            if (isClass (configFile >> "CfgMagazines" >> _old)) then { _c addMagazineCargoGlobal [_old, 1] } else { _c addItemCargoGlobal [_old, 1] };
            _old in (magazineCargo _c + itemCargo _c)
        }, "==", true, format ["a crate holds %1", _old], 5, [_crate, _old]] call skd_fnc_expectOn;
        deleteVehicle _crate;
        ["p1", { [[]] call ((call skd_lib_acceptance_m17) get "kit") }] call skd_fnc_on;
        ["p1", {
            params ["_old"];
            private _l = getUnitLoadout player;
            (_l select 3) set [1, [if (isClass (configFile >> "CfgMagazines" >> _old)) then { [_old, 1, 1] } else { [_old, 1] }]];
            player setUnitLoadout _l;
            player selectWeapon "agh_gun";
            true
        }, [_old]] call skd_fnc_on;
        ["p1", { (_this select 0) in (magazines player + items player) }, "==", true, format ["a loadout gives p1 %1", _old], 5, [_old]] call skd_fnc_expectOn;
        private _a = objNull;
        if (_old isEqualTo "agh_gunhook_short") then {
            [[100, 112, _g]] call (_m17 get "standAt");
            call (_m17 get "load");
            private _before = call (_m14 get "ropes");
            [[100, 125.05, _g + 8.9]] call (_m17 get "fire");
            _a = [_before] call (_m14 get "newRope");
        } else {
            _a = [[100, 125.6, _g + 9], 180, _old] call (_m14 get "place");
        };
        ["server", { ["agh_caught", "agh_length"] apply { (_this select 0) getVariable [_x, ""] } }, "==", [true, _length], format ["its hook holds, and its rope is %1 m long", _length], 3, [_a]] call skd_fnc_expectOn;
        [0.6] call ((call skd_lib_acceptance_m03) get "pass");
        [_a, _new] call ((call skd_lib_acceptance_m07) get "back");
    }, _x + [_g]] call skd_fnc_step;
} forEach [["agh_placed_short", "agh_hook_short", 15], ["agh_placed_long", "agh_hook_long", 30], ["agh_gunhook_short", "agh_gunhook_long", 100]];
