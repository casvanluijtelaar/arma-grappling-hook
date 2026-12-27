// @check ROPE-08 The loose rope's end, the anchor and the hook in flight have no room for a weapon, a magazine, an item or a backpack
// @tags backend backend-m06 backend-throw ROPE-08 ROPE-11
// @setups sp-cba sp-cba-ace
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-08 (docs/thrown-hook.md, "The loose rope"). A loose rope hangs from an agh_loose_end, a transport class, and a
// transport takes weapons, magazines and backpacks in unless its class says it does not. Each class of the mod's own a
// player never sees is made beside p1 and asked whether it takes one of each in.

["none of the mod's hidden objects takes an item in", {
    private _rows = ["p1", {
        ["agh_loose_end", "agh_anchor", "agh_hook_flying"] apply {
            private _o = createVehicle [_x, player modelToWorld [0, 2, 0], [], 0, "CAN_COLLIDE"];
            private _takes = ["arifle_MX_F", "30Rnd_65x39_caseless_mag", "FirstAidKit", "B_AssaultPack_rgr"] select { _o canAdd _x };
            private _cfg = configOf _o;
            private _row = [_x, isNull _o, _takes, maxLoad _o, ["transportMaxWeapons", "transportMaxMagazines", "transportMaxBackpacks"] apply { getNumber (_cfg >> _x) }];
            deleteVehicle _o;
            _row
        }
    }] call skd_fnc_on;
    ["each class: [class, not made, what it takes in, its load, its room for weapons, magazines, backpacks]", _rows] call skd_fnc_evidence;
    {
        _x params ["_class", "_none", "_takes", "_load", "_room"];
        [_none, "==", false, format ["%1 is made", _class]] call skd_fnc_expect;
        [_takes, "==", [], format ["%1 takes nothing in", _class]] call skd_fnc_expect;
        [[_load, _room], "==", [0, [0, 0, 0]], format ["%1 has no room", _class]] call skd_fnc_expect;
    } forEach _rows;
}] call skd_fnc_step;
