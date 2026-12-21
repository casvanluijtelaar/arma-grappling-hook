// @check THR-03 Eight short hooks thrown onto open ground one after another are each taken back with Take while the thrower has room; a hook that does not fit stays where it lies, whole, until room is made
// @tags backend backend-m17 backend-throw THR-03 ROPE-11 US-016 US-025
// @setups sp-cba
// @timeout 420

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-03 and US-016 criterion 3, the user's look at US-076 of 2026-12-21: a hook lying on open ground, its rope tied,
// sometimes offered no Take. The game offers and performs Take only for an item that fits in the taker's inventory, and
// the user's p1 carried 101 % of the most a soldier carries. p1, in a light kit with a carryall and eight short
// hooks, throws them one after another onto open ground 25 m away, each 12 m east of the last, and each is a miss with
// one missed hook. p1 then takes each back with the game's Take from 1.5 m, in the order thrown: each time p1 carries
// one more short hook, and the missed hook and its loose rope are gone. Then, with the pack filled so a short hook does
// not fit, p1 throws one more and tries to take it: the missed hook stays where it lies with the hook in it and its
// loose rope tied; once the pack is emptied, Take takes it.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _x0 = 1000;
private _y0 = 975;
private _n = 8;
[{ if (!isNull player) then { clearAllItemsFromBackpack player } }, [], "p1"] call skd_fnc_cleanup;

["p1 wears a light kit, a carryall, and carries eight short hooks", {
    ["p1", {
        params ["_u"];
        removeAllWeapons _u;
        removeVest _u;
        { _u removeItemFromUniform _x } forEach uniformItems _u;
        removeBackpackGlobal _u;
        _u addBackpackGlobal "B_Carryall_khk";
        { _u removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { !isNull backpackContainer (_this select 0) }, "p1 wears the carryall", 10, [_p1]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_u", "_n"];
        for "_i" from 1 to _n do { _u addMagazine "agh_hook_short" };
        [{ _x == "agh_hook_short" } count ((magazinesAmmoFull _u) apply { _x select 0 }), load _u]
    }, [_p1, _n]] call skd_fnc_on;
    ["short hooks carried, load", _r] call skd_fnc_evidence;
    [_r select 0, "==", _n, "p1 carries eight short hooks"] call skd_fnc_expect;
}] call skd_fnc_step;

private _holders = [];
["p1 throws the eight hooks one after another onto open ground: each is a miss with one missed hook", {
    for "_i" from 0 to (_n - 1) do {
        private _px = _x0 + 12 * _i;
        [[_px, _y0, getTerrainHeightASL [_px, _y0]], 180] call (bk_throw get "stand");
        private _target = [_px, _y0 - 25, getTerrainHeightASL [_px, _y0 - 25]];
        (["agh_hook_short", _target, 30] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new"];
        [_dec select [2, 1], "==", ["miss"], format ["throw %1 misses", _i + 1]] call skd_fnc_expect;
        [_new apply { magazineCargo _x }, "==", [["agh_hook_short"]], format ["throw %1 leaves one missed hook, holding the short hook", _i + 1]] call skd_fnc_expect;
        _holders pushBack (_new param [0, objNull]);
    };
    { ["server", { (_this select 0) getVariable ["agh_hook_laid", false] }, "the server lays the missed hook at rest", 15, [_x]] call skd_fnc_waitUntil } forEach _holders;
}] call skd_fnc_step;

["p1 takes each back with Take, in the order thrown", {
    private _got = [];
    {
        private _h = _x;
        [(getPosASL _h) vectorAdd [0, 1.5, 0], 180] call (bk_throw get "stand");
        private _c0 = ["p1", { { _x == "agh_hook_short" } count ((magazinesAmmoFull (_this select 0)) apply { _x select 0 }) }, [_p1]] call skd_fnc_on;
        ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
        ["p1", { params ["_u", "_c0"]; ({ _x == "agh_hook_short" } count ((magazinesAmmoFull _u) apply { _x select 0 })) == _c0 + 1 }, format ["p1 takes hook %1 and carries one more short hook", _forEachIndex + 1], 15, [_p1, _c0]] call skd_fnc_waitUntil;
        ["server", { isNull (_this select 0) }, format ["missed hook %1 is gone", _forEachIndex + 1], 15, [_h]] call skd_fnc_waitUntil;
        _got pushBack (_forEachIndex + 1);
    } forEach _holders;
    ["p1", { count agh_loose == 0 }, "every loose rope is gone with its hook", 10] call skd_fnc_waitUntil;
    ["hooks taken back", _got] call skd_fnc_evidence;
}] call skd_fnc_step;

["with no room for it, a hook stays where it lies, whole; with room made, Take takes it", {
    private _px = _x0 + 12 * _n;
    [[_px, _y0, getTerrainHeightASL [_px, _y0]], 180] call (bk_throw get "stand");
    ["p1", { params ["_u"]; _u removeMagazines "agh_hook_short"; _u addMagazine "agh_hook_short"; true }, [_p1]] call skd_fnc_on;
    private _target = [_px, _y0 - 25, getTerrainHeightASL [_px, _y0 - 25]];
    (["agh_hook_short", _target, 30] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new"];
    private _h = _new param [0, objNull];
    [isNull _h, "==", false, "the throw leaves a missed hook"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_hook_laid", false] }, "the server lays the missed hook at rest", 15, [_h]] call skd_fnc_waitUntil;
    [(getPosASL _h) vectorAdd [0, 1.5, 0], 180] call (bk_throw get "stand");
    private _full = ["p1", {
        params ["_u"];
        private _i = 0;
        while { (_u canAdd "agh_hook_short") && { _i < 200 } } do { _u addItemToBackpack "30Rnd_65x39_caseless_mag"; _i = _i + 1 };
        while { (_u canAdd "agh_hook_short") && { _i < 260 } } do { _u addItemToUniform "30Rnd_65x39_caseless_mag"; _i = _i + 1 };
        [_u canAdd "agh_hook_short", load _u]
    }, [_p1]] call skd_fnc_on;
    ["a short hook fits, load", _full] call skd_fnc_evidence;
    [_full select 0, "==", false, "a short hook does not fit in p1's inventory"] call skd_fnc_expect;
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    // The game's Take of an item that does not fit does nothing; 3 s is long past a Take that does (under 1 s above).
    ["p1", { params ["_u", "_t0"]; time - _t0 > 3 }, "3 s pass", 10, [_p1, ["p1", { time }] call skd_fnc_on]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_u", "_h"];
        private _k = _h getVariable ["agh_loose_key", -1];
        [!isNull _h, magazineCargo _h, "agh_hook_short" in ((magazinesAmmoFull _u) apply { _x select 0 }), _k >= 0 && { _k in agh_loose }]
    }, [_p1, _h]] call skd_fnc_on;
    ["the missed hook there, what it holds, p1 carries a short hook, its loose rope there", _r] call skd_fnc_evidence;
    [_r, "==", [true, ["agh_hook_short"], false, true], "the hook stays where it lies, whole, with its rope, and p1 carries none"] call skd_fnc_expect;
    ["p1", { clearAllItemsFromBackpack (_this select 0); { (_this select 0) removeItemFromUniform _x } forEach uniformItems (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { "agh_hook_short" in ((magazinesAmmoFull (_this select 0)) apply { _x select 0 }) }, "with room made, p1 takes the hook", 15, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) }, "the missed hook is gone", 15, [_h]] call skd_fnc_waitUntil;
}] call skd_fnc_step;
