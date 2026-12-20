// @check GUN-06 A grapple gun hook fired at nothing stops where its rope runs out and falls there, a miss beyond reach, with its loose rope laid behind it
// @tags backend backend-m17 backend-gun GUN-06 GUN-04 ROPE-11 THR-03
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-06, GUN-04, ROPE-11 and THR-03 (docs/grapple-gun.md, docs/thrown-hook.md, "The loose rope"). p1 fires the
// short hook level over open ground: the server decides a miss outOfReach; the missed hook is made within 1 m of
// the rope's length from the shot's origin; it lies at rest, laid flat (agh_hook_laid, its shank across the
// ground); p1's loose rope lies tied at its eye, the game's rope at the short rope's length, and the mod runs no
// per-frame script for it (PERF-01; its cost in flight is backend/throw/ROPE-11-the-loose-rope-is-the-game-s-rope). The missed hook holds the short gun hook, and p1, who takes it, carries the short gun hook (GUN-04).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 fires the short gun hook level over open ground: it falls where its rope runs out", {
    private _open = _scene get "open";
    ["p1", _open, 180] call skd_fnc_place;
    ["p1", { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, "p1 stands still", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "the gun is loaded", 10, [_p1]] call skd_fnc_waitUntil;
    private _target = _open vectorAdd [0, -60, 1.6];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec", "_anchors", "_snd", "_holders"];
    ["the shot", _t] call skd_fnc_evidence;
    [_dec select [2, 2], "==", ["miss", "outOfReach"], "a miss beyond reach"] call skd_fnc_expect;
    [count _holders, "==", 1, "one missed hook"] call skd_fnc_expect;
    private _h = _holders param [0, objNull];
    private _d = (getPosASL _h) distance2D (_t get "origin");
    ["the missed hook's distance from the shot's origin", _d] call skd_fnc_evidence;
    [abs (_d - agh_ropeLengthShort), "<", 1.5, "it falls where the short rope runs out"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_hook_laid", false] }, "the server lays the missed hook at rest", 15, [_h]] call skd_fnc_waitUntil;
    private _up = ["server", { vectorDir (_this select 0) }, [_h]] call skd_fnc_on;
    [_up select 2, ">", 0.9, "the hook lies flat, its prongs on the ground"] call skd_fnc_expect;
    ["p1", { private _k = (_this select 0) getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } }, "p1's loose rope lies at rest", 20, [_h]] call skd_fnc_waitUntil;
    private _m = ["p1", {
        params ["_h"];
        private _r = _h getVariable ["agh_looseRope", objNull];
        if (isNull _r) exitWith { [-1, false, false] };
        private _eye = (getPosASL _h) vectorAdd ((vectorUp _h) vectorMultiply 0.17);
        [ropeLength _r, ((AGLToASL ((ropeEndPosition _r) select 0)) distance _eye) < 0.3, agh_loose_eh < 0]
    }, [_h]] call skd_fnc_on;
    ["the loose rope's length, its end at the hook's eye, the mod's per-frame handler gone", _m] call skd_fnc_evidence;
    [_m select 0, "==", agh_ropeLengthShort, "the loose rope is the game's rope at the short rope's length (ROPE-11)"] call skd_fnc_expect;
    [_m select 1, "==", true, "its end is tied at the missed hook's eye"] call skd_fnc_expect;
    [_m select 2, "==", true, "lying, it runs no per-frame script of the mod (PERF-01)"] call skd_fnc_expect;
    [{ deleteVehicle (_this select 0) }, [_h], "server"] call skd_fnc_cleanup;
    // Picked up, it is the gun hook fired (GUN-04, ITM-04).
    [["server", { magazineCargo (_this select 0) }, [_h]] call skd_fnc_on, "==", ["agh_gunhook_short"], "the missed hook holds the short gun hook"] call skd_fnc_expect;
    ["p1", (getPosASL _h) vectorAdd [0, -1, 0], 0] call skd_fnc_place;
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_gunhook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { "agh_gunhook_short" in magazines (_this select 0) }, "p1 picks up the short gun hook", 15, [_p1]] call skd_fnc_waitUntil;
    [["p1", { { _x in ["agh_hook_short", "agh_hook_long"] } count magazines (_this select 0) }, [_p1]] call skd_fnc_on, "==", 0, "and no thrown hook"] call skd_fnc_expect;
}] call skd_fnc_step;
