// @check ITM-03 The thrown and placed hooks, the missed hook and the grapple gun each have a model and a picture of the mod's own, files the game finds
// @tags acceptance acceptance-m05 ITM-03
// @setups sp-cba
// @timeout 60
//
// M05's exit criterion: the thrown and placed hooks, the missed hook and the grapple gun have the
// mod's own models and pictures (ITM-03: the picture shows a hook or a gun). Whether they read as
// what they are is the user's look in G7; this check holds that each is the mod's own, a file
// below the mod's prefix z\agh\addons (spec/07-tech-stack.md, section 3), and one the game finds
// (fileExists). The classes are those of spec/07-tech-stack.md, section 6.1: the thrown hooks'
// magazines and their ammunition in flight, the gun hooks, the placed hooks, the grapple gun, and the missed hook,
// which lies as the thrown hook's magazine in its ground holder. The holder's own model is the
// game's ground holder and is left out.

private _items = [
    ["CfgMagazines", "agh_hook_short", true],
    ["CfgMagazines", "agh_hook_long", true],
    ["CfgMagazines", "agh_gunhook_short", true],
    ["CfgMagazines", "agh_gunhook_long", true],
    ["CfgAmmo", "agh_ammo_hook", false],
    ["CfgWeapons", "agh_placed_short", true],
    ["CfgWeapons", "agh_placed_long", true],
    ["CfgWeapons", "agh_gun", true]
];

private _rows = ["p1", {
    private _own = {
        params ["_path", "_ext"];
        private _p = toLower _path;
        if ((_p select [0, 1]) isEqualTo "\") then { _p = _p select [1] };
        if !((_p select [count _p - 4]) isEqualTo _ext) then { _p = _p + _ext };
        [_p, (_p select [0, 13]) isEqualTo "z\agh\addons\", fileExists _p]
    };
    (_this select 0) apply {
        _x params ["_cfg", "_class", "_pic"];
        private _c = configFile >> _cfg >> _class;
        [_class, isClass _c,
            [getText (_c >> "model"), ".p3d"] call _own,
            if (_pic) then { [getText (_c >> "picture"), ".paa"] call _own } else { [] }]
    }
}, [_items]] call skd_fnc_on;
["each item: [class, in the config, [model, the mod's own, found], [picture, the mod's own, found]]", _rows] call skd_fnc_evidence;

{
    _x params ["_class", "_isClass", "_model", "_picture"];
    [_isClass, "==", true, format ["%1 is in the game's config", _class]] call skd_fnc_expect;
    [[_model select 1, _model select 2], "==", [true, true], format ["%1's model %2 is the mod's own and the game finds it", _class, _model select 0]] call skd_fnc_expect;
    if (_picture isNotEqualTo []) then {
        [[_picture select 1, _picture select 2], "==", [true, true], format ["%1's picture %2 is the mod's own and the game finds it", _class, _picture select 0]] call skd_fnc_expect;
    };
} forEach _rows;
