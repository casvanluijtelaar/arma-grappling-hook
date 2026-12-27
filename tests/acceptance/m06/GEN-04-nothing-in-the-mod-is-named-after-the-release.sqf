// @check GEN-04 No class, setting, key or text of the mod holds the release's name, Advanced Grappling, nor the name of Bohemia, CBA or ACE3
// @tags acceptance acceptance-m06 GEN-04 US-063
// @setups sp-cba
// @timeout 60
//
// GEN-04: "No class name, file name, setting or text in the mod depends on the release name", the
// release being Advanced Grappling (plan/milestones/m06.md, "Goal"). Read in the game: the name of
// every class of CfgPatches, CfgVehicles, CfgWeapons, CfgMagazines, CfgAmmo, CfgSounds, CfgFunctions
// and CfgMovesMaleSdr's states that begins with agh, the display name and description of each, the
// names, titles and tooltips of the mod's CBA settings and the names of its keys. None holds
// "advanced grappling" with or without the space, nor "bohemia", "ace3" or "cba" as a word in a
// text a player reads (US-063 criterion 3, for what the game shows). File names are G2's
// (docs/building.md, "The name check"), and the release's name, logo and pictures the user's in G7.

private _r = ["p1", {
    private _names = [];
    private _texts = [];
    {
        {
            _names pushBack configName _x;
            { private _t = getText _x; if (_t isNotEqualTo "") then { _texts pushBackUnique _t } } forEach [_x >> "displayName", _x >> "displayNameShort", _x >> "descriptionShort", _x >> "name", _x >> "Library" >> "libTextDesc"];
        } forEach ("(toLower configName _x) find 'agh' == 0" configClasses _x);
    } forEach [configFile >> "CfgPatches", configFile >> "CfgVehicles", configFile >> "CfgWeapons", configFile >> "CfgMagazines", configFile >> "CfgAmmo", configFile >> "CfgSounds", configFile >> "CfgFunctions", configFile >> "CfgMovesMaleSdr" >> "States"];
    private _settings = (allVariables CBA_settings_default) select { "agh_" in _x };
    {
        _names pushBack _x;
        private _d = CBA_settings_default getVariable [_x, []];
        { if (_x isEqualType "" && { _x isNotEqualTo "" }) then { _texts pushBackUnique _x } } forEach (flatten [_d select { _x isEqualType [] || { _x isEqualType "" } }]);
    } forEach _settings;
    private _keys = ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"];
    {
        private _k = ["Grappling hooks", _x] call CBA_fnc_getKeybind;
        if (!isNil "_k") then { { if (_x isEqualType "" && { _x isNotEqualTo "" }) then { _texts pushBackUnique _x } } forEach (flatten [(_k select [0, 4]) select { _x isEqualType "" || { _x isEqualType [] } }]) };
    } forEach _keys;
    { _texts pushBackUnique ((player actionParams _x) select 0) } forEach ((actionIDs player) select { "agh" in toLower str ((player actionParams _x) select 7) });
    [count _names, count _settings, _texts, _names]
}] call skd_fnc_on;
["[names read, settings among them, texts read]", _r select [0, 3]] call skd_fnc_evidence;
private _bad = {
    params ["_list", "_words"];
    _list select { private _t = toLower _x; (_words findIf { _x in _t }) >= 0 }
};
[_r select 0, ">", 20, "the mod's classes are read"] call skd_fnc_expect;
[_r select 1, ">", 5, "the mod's settings are read"] call skd_fnc_expect;
[count (_r select 2), ">", 15, "the mod's texts are read"] call skd_fnc_expect;
[[(_r select 3) + (_r select 2), ["advanced grappling", "advancedgrappling", "advanced_grappling"]] call _bad, "==", [], "no name and no text holds the release's name"] call skd_fnc_expect;
[[_r select 2, ["bohemia", "ace3", "cba "]] call _bad, "==", [], "no text a player reads names Bohemia, CBA or ACE3"] call skd_fnc_expect;
