// @check ITM-03 The thrown, gun and placed hooks, the hook in flight, the missed hook and the grapple gun have the mod's own models and pictures, which the game loads
// @tags backend backend-m05 backend-items ITM-03 THR-03 GUN-01 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ITM-03 (docs/assets.md). Every item's model and picture, and the hooks' ammunition models, are the mod's own
// files below \z\agh\addons, and each is there. On every machine the hook's model and the gun's model load
// as objects whose visible parts have the size they are made: the hook about 0.4 m tall, the gun about 0.4 m long, along
// the model's x axis, which the game points a hand weapon's barrel down (GUN-01). A missed hook's
// ground holder with a thrown hook in it shows on every machine. p1 takes the grapple gun in hand.

private _classes = [
    ["CfgMagazines", "agh_hook_short", "hook"], ["CfgMagazines", "agh_hook_long", "hook"],
    ["CfgMagazines", "agh_gunhook_short", "hook"], ["CfgMagazines", "agh_gunhook_long", "hook"],
    ["CfgWeapons", "agh_placed_short", "hook"], ["CfgWeapons", "agh_placed_long", "hook"],
    ["CfgWeapons", "agh_gun", "gun"], ["CfgAmmo", "agh_ammo_hook", "hook"]
];

["each item names the mod's own model and picture, and each file is there, on every machine", {
    {
        private _r = [_x, {
            params ["_classes"];
            private _bad = [];
            {
                _x params ["_root", "_class", "_kind"];
                private _c = configFile >> _root >> _class;
                private _model = getText (_c >> "model");
                if (_model select [0, 1] isNotEqualTo "\") then { _model = "\" + _model };
                if ((toLowerANSI _model select [0, 14]) isNotEqualTo "\z\agh\addons\" || { !fileExists _model } || { (_model find (_kind + ".p3d")) < 0 }) then { _bad pushBack [_class, _model] };
                if (_root isNotEqualTo "CfgAmmo") then {
                    private _pic = getText (_c >> "picture");
                    if ((toLowerANSI _pic select [0, 14]) isNotEqualTo "\z\agh\addons\" || { !fileExists _pic }) then { _bad pushBack [_class, _pic] };
                };
            } forEach _classes;
            _bad
        }, [_classes]] call skd_fnc_on;
        [format ["models and pictures at fault on %1", _x], _r] call skd_fnc_evidence;
        [_r, "==", [], format ["on %1 every model and picture is the mod's own and is there", _x]] call skd_fnc_expect;
    } forEach (call skd_fnc_machines);
}] call skd_fnc_step;

["the thrown and the gun hooks each have a name and a picture of their own (ITM-04)", {
    private _r = ["p1", {
        private _mags = ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
        [_mags apply { getText (configFile >> "CfgMagazines" >> _x >> "displayName") }, _mags apply { toLowerANSI getText (configFile >> "CfgMagazines" >> _x >> "picture") }]
    }] call skd_fnc_on;
    ["the hooks' names and pictures", _r] call skd_fnc_evidence;
    { [count (_x arrayIntersect _x), "==", 4, "four hooks, four of each"] call skd_fnc_expect } forEach _r;
}] call skd_fnc_step;

["the hook's and the gun's models load at the size they are made, on every machine", {
    {
        private _r = [_x, {
            private _size = {
                params ["_model"];
                private _o = createSimpleObject [_model, [0, 0, 1000], true];
                private _bb = 0 boundingBoxReal _o;
                private _info = getModelInfo _o;
                deleteVehicle _o;
                [_info select 0, ((_bb select 1) vectorDiff (_bb select 0)) apply { round (_x * 100) / 100 }]
            };
            [["\z\agh\addons\items\data\hook.p3d"] call _size, ["\z\agh\addons\gun\data\gun.p3d"] call _size]
        }] call skd_fnc_on;
        [format ["model name and size on %1", _x], _r] call skd_fnc_evidence;
        _r params ["_hook", "_gun"];
        [_hook select 0, "==", "hook.p3d", format ["%1 loads the hook", _x]] call skd_fnc_expect;
        [(_hook select 1) select 2, "~=", [0.41, 0.06], format ["on %1 the hook is about 0.4 m tall", _x]] call skd_fnc_expect;
        [_gun select 0, "==", "gun.p3d", format ["%1 loads the gun", _x]] call skd_fnc_expect;
        [(_gun select 1) select 0, "~=", [0.43, 0.06], format ["on %1 the gun is about 0.4 m long", _x]] call skd_fnc_expect;
    } forEach (call skd_fnc_machines);
}] call skd_fnc_step;

["a missed hook's ground holder with a thrown hook in it shows on every machine, and p1 takes the gun in hand", {
    private _p1 = ["p1"] call skd_fnc_player;
    private _pos = (getPosASL _p1) vectorAdd [3, 3, 0.5];
    private _h = ["server", {
        params ["_pos"];
        private _h = createVehicle ["agh_hook_holder", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
        _h addMagazineCargoGlobal ["agh_hook_short", 1];
        _h
    }, [_pos]] call skd_fnc_on;
    {
        [_x, { !isNull (_this select 0) && { "agh_hook_short" in magazineCargo (_this select 0) } }, format ["%1 sees the missed hook", _x], 10, [_h]] call skd_fnc_waitUntil;
    } forEach (call skd_fnc_machines);
    ["server", { deleteVehicle (_this select 0); true }, [_h]] call skd_fnc_on;
    private _r = ["p1", {
        params ["_u"];
        _u addWeapon "agh_gun";
        _u selectWeapon "agh_gun";
        private _t = diag_tickTime;
        waitUntil { currentWeapon _u isEqualTo "agh_gun" || { diag_tickTime - _t > 10 } };
        private _w = currentWeapon _u;
        _u removeWeapon "agh_gun";
        _w
    }, [_p1], 30] call skd_fnc_on;
    [_r, "==", "agh_gun", "p1 holds the grapple gun"] call skd_fnc_expect;
}] call skd_fnc_step;
