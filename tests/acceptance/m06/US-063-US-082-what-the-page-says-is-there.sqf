// @check US-063 US-082 The mod has the settings the README lists, the items the change note names with models and pictures of its own, none of the old items, no 40mm round, no need of Advanced Urban Rappelling, and no name or text with the release's name
// @tags acceptance acceptance-m06 US-063 US-082 DOC-01 DOC-04 CFG-01 GEN-04 ITM-03 M06-006
// @setups sp-cba
// @timeout 60
//
// DOC-01 ("every setting with its default and range") and README.md, "Settings": "Every setting is a
// CBA setting under Grappling hooks in Esc, Options, Addon Options, global: the server's value holds
// for every player", with its table, whose defaults and ranges are those of
// spec/04-functional-requirements.md, section 1. The rows below are the README's, so a change of
// either is brought here. Read from CBA's own list of settings (CBA_settings_default, CBA_A3 3.20.0,
// addons/settings/fnc_init.sqf): [default, setting, type, [min, max, ...], category, title, tooltip,
// 1 for a global setting, ...].
// 1. The mod has these settings and no other.
// 2. Each has the README's title, default and range, within 0.0001, for the engine's own rounding.
// 3. Each is global and in the category "Grappling hooks".
// The items and the names, from CHANGELOG.md's 0.1.0 and GEN-04: see each step. The gun's text does not
// say its rope ties the shooter (M06-006). The texts themselves are read by hand.

private _want = [
    ["agh_ropelengthshort", "Rope length, short version (m)", 15, 2, 100],
    ["agh_ropelengthlong", "Rope length, long version (m)", 30, 2, 100],
    ["agh_speedup", "Hand climb-up speed (m/s)", 0.6, 0.05, 2],
    ["agh_speeddown", "Hand climb-down speed (m/s)", 0.5, 0.05, 2],
    ["agh_speedslide", "Slide speed (m/s)", 3, 0.5, 6],
    ["agh_speedside", "Sideways speed along the face (m/s)", 1.2, 0.05, 2],
    ["agh_loadfloor", "Load factor floor", 0.3, 0, 1],
    ["agh_loadslowdown", "Load slowdown multiplier", 0.5, 0, 2],
    ["agh_roomheight", "Room to climb over: height (m)", 1.25, 0.5, 2],
    ["agh_roomdepth", "Room to climb over: depth (m)", 1.3, 0.3, 2],
    ["agh_roomwidth", "Room to climb over: width (m)", 0.6, 0.3, 1.5],
    ["agh_throwspeed", "Thrown hook launch speed (m/s)", 14, 5, 30],
    ["agh_gunspeed", "Grapple gun: launch speed (m/s)", 31.3, 10, 100],
    ["agh_speedmotor", "Grapple gun: motor speed (m/s)", 1, 0.2, 5],
    ["agh_edgetopnormal", "Edge: top normal (z)", 0.8, 0.5, 1],
    ["agh_edgetopdepth", "Edge: top depth (m)", 0.15, 0.05, 1],
    ["agh_edgedrop", "Edge: drop below the lip (m)", 1.5, 0.5, 5],
    ["agh_edgecatchheight", "Edge: catch height (m)", 1, 0.3, 2],
    ["agh_edgecatchdepth", "Edge: catch depth (m)", 3, 0.5, 10]
];
private _rows = ["p1", {
    private _names = ((allVariables CBA_settings_default) apply { toLower _x }) select { (_x find "agh_") == 0 };
    _names sort true;
    _names apply {
        private _d = CBA_settings_default getVariable _x;
        [_x, _d select 5, _d select 0, (_d select 3) select 0, (_d select 3) select 1, _d select 4, _d select 7]
    }
}] call skd_fnc_on;
["the mod's settings: [name, title, default, min, max, category, global]", _rows] call skd_fnc_evidence;

private _names = _want apply { _x select 0 };
_names sort true;
[_rows apply { _x select 0 }, "==", _names, "the mod's settings are the README's and no other"] call skd_fnc_expect;
private _off = [];
{
    _x params ["_name", "_title", "_default", "_min", "_max"];
    private _i = _rows findIf { (_x select 0) isEqualTo _name };
    if (_i >= 0) then {
        (_rows select _i) params ["", "_t", "_d", "_lo", "_hi", "_cat", "_global"];
        if (_t isNotEqualTo _title) then { _off pushBack [_name, "title", _t, _title] };
        { _x params ["_what", "_is", "_says"]; if (abs (_is - _says) > 0.0001) then { _off pushBack [_name, _what, _is, _says] } } forEach [["default", _d, _default], ["min", _lo, _min], ["max", _hi, _max]];
        if (_cat isNotEqualTo "Grappling hooks") then { _off pushBack [_name, "category", _cat] };
        if !(_global in [1, true]) then { _off pushBack [_name, "global", _global] };
    };
} forEach _want;
[_off, "==", [], "each has the README's title, default and range, and is global under Grappling hooks"] call skd_fnc_expect;

["the items the change note names are there, with the mod's own models and pictures", {
    private _rows = ["p1", {
        private _own = {
            params ["_path", "_ext"];
            private _p = toLower _path;
            if ((_p select [0, 1]) isEqualTo "\") then { _p = _p select [1] };
            if !((_p select [count _p - 4]) isEqualTo _ext) then { _p = _p + _ext };
            ((_p select [0, 13]) isEqualTo "z\agh\addons\") && { fileExists _p }
        };
        [["CfgMagazines", "agh_hook_short"], ["CfgMagazines", "agh_hook_long"], ["CfgMagazines", "agh_gunhook_short"], ["CfgMagazines", "agh_gunhook_long"], ["CfgWeapons", "agh_placed_short"], ["CfgWeapons", "agh_placed_long"], ["CfgWeapons", "agh_gun"]] apply {
            _x params ["_cfg", "_class"];
            private _c = configFile >> _cfg >> _class;
            [_class, getNumber (_c >> "scope"), [getText (_c >> "model"), ".p3d"] call _own, [getText (_c >> "picture"), ".paa"] call _own]
        }
    }] call skd_fnc_on;
    { [_x select [1, 3], "==", [2, true, true], format ["%1 is public, with a model and a picture of the mod's own that the game finds", _x select 0]] call skd_fnc_expect } forEach _rows;
}] call skd_fnc_step;

["what the update takes away is gone", {
    private _r = ["p1", {
        private _all = [];
        {
            private _c = configFile >> _x;
            for "_i" from 0 to (count _c - 1) do { if (isClass (_c select _i)) then { _all pushBack toLower configName (_c select _i) } };
        } forEach ["CfgMagazines", "CfgWeapons", "CfgAmmo", "CfgVehicles"];
        private _needs = [];
        {
            if (getNumber (_x >> "skipWhenMissingDependencies") != 1) then { { _needs pushBackUnique toLower _x } forEach getArray (_x >> "requiredAddons") };
        } forEach ("(toLower configName _x) find 'agh_' == 0" configClasses (configFile >> "CfgPatches"));
        [count _all, _all select { "grappling_hook" in _x || { "agh_40mm" in _x } }, _needs]
    }] call skd_fnc_on;
    _r params ["_read", "_old", "_needs"];
    ["[classes read, old items and 40mm rounds, addons the mod requires]", _r] call skd_fnc_evidence;
    [_read, ">", 5000, "the game's classes are read"] call skd_fnc_expect;
    [_old, "==", [], "no old item and no 40mm round is there"] call skd_fnc_expect;
    [count _needs, ">", 0, "the addons the mod requires are read"] call skd_fnc_expect;
    [_needs select { !((_x find "a3" == 0) || { _x find "cba_" == 0 } || { _x find "extended_eventhandlers" == 0 } || { _x find "agh_" == 0 }) }, "==", [], "the mod requires the game, CBA and itself alone"] call skd_fnc_expect;
}] call skd_fnc_step;

["no name or text holds the release's name, and the gun's text ties nobody", {
    private _r = ["p1", {
        private _names = [];
        private _texts = [];
        {
            {
                _names pushBack configName _x;
                { private _t = getText _x; if (_t isNotEqualTo "") then { _texts pushBackUnique _t } } forEach [_x >> "displayName", _x >> "displayNameShort", _x >> "descriptionShort", _x >> "name"];
            } forEach ("(toLower configName _x) find 'agh' == 0" configClasses _x);
        } forEach [configFile >> "CfgPatches", configFile >> "CfgVehicles", configFile >> "CfgWeapons", configFile >> "CfgMagazines", configFile >> "CfgAmmo", configFile >> "CfgSounds", configFile >> "CfgFunctions"];
        { private _d = CBA_settings_default getVariable _x; _names pushBack _x; _texts pushBackUnique (_d select 5) } forEach ((allVariables CBA_settings_default) select { "agh_" in _x });
        [_names, _texts, getText (configFile >> "CfgWeapons" >> "agh_gun" >> "descriptionShort")]
    }] call skd_fnc_on;
    _r params ["_names", "_texts", "_gun"];
    ["[names read, texts, the gun's text]", [count _names, _texts, _gun]] call skd_fnc_evidence;
    [count _names, ">", 20, "the mod's names are read"] call skd_fnc_expect;
    [(_names + _texts) select { private _t = toLower _x; (["advanced grappling", "advancedgrappling", "advanced_grappling"] findIf { _x in _t }) >= 0 }, "==", [], "none holds the release's name"] call skd_fnc_expect;
    [_texts select { private _t = toLower _x; (["bohemia", "ace3", "cba "] findIf { _x in _t }) >= 0 }, "==", [], "no text names Bohemia, CBA or ACE3"] call skd_fnc_expect;
    [_gun isNotEqualTo "", "==", true, "the gun has a description"] call skd_fnc_expect;
    [((toLower _gun) splitString " ,.;:!?()") arrayIntersect ["tie", "ties", "tied", "tether", "tethers"], "==", [], "the gun's description does not say its rope ties you"] call skd_fnc_expect;
}] call skd_fnc_step;
