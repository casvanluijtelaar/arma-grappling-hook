// @check GUN-06 A grapple gun hook fired at nothing flies on past its rope's length and lies where it comes down, a miss beyond reach, with all its loose rope and nothing left at the shooter
// @tags backend backend-m17 backend-gun GUN-06 GUN-04 ROPE-11 THR-03
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-06, GUN-04, ROPE-11 and THR-03 (docs/grapple-gun.md, docs/thrown-hook.md, "The loose rope"), the user's decision
// of 2026-12-20 that a hook's rope running out does not stop it in flight. p1 fires the short hook at a mark 60 m out over open
// ground: it flies on past the short rope's length, by more than 5 m, and touches the ground; the server decides a
// miss outOfReach; the missed hook is made within 2 m of where the hook was last seen in flight; it lies at rest, laid
// flat (agh_hook_laid); p1's loose rope lies tied at its eye, the game's rope at the short rope's length, and the mod
// runs no per-frame script for it (PERF-01). Within 3 m of where p1 fired from lies no missed hook, no loose rope's end
// and no bare hook the mod draws. The missed hook holds the short gun hook, and p1, who takes it, carries it (GUN-04).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 fires the short gun hook at a mark 60 m out over open ground: it flies on past its rope and lies where it comes down", {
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
    private _origin = _t get "origin";
    private _d = (getPosASL _h) distance2D _origin;
    ["the missed hook's distance from the shot's origin, and from where the hook was last seen", [_d, (getPosASL _h) distance2D (_t get "last")]] call skd_fnc_evidence;
    [_d, ">", agh_ropeLengthShort + 5, "the hook flew on past its rope's length: the rope did not stop it"] call skd_fnc_expect;
    [(getPosASL _h) distance2D (_t get "last"), "<", 2, "it lies where it came down"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_hook_laid", false] }, "the server lays the missed hook at rest", 15, [_h]] call skd_fnc_waitUntil;
    private _up = ["server", { vectorDir (_this select 0) }, [_h]] call skd_fnc_on;
    [_up select 2, ">", 0.9, "the hook lies flat, its prongs on the ground"] call skd_fnc_expect;
    ["p1", { private _k = (_this select 0) getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } }, "p1's loose rope lies at rest", 20, [_h]] call skd_fnc_waitUntil;
    private _m = ["p1", {
        params ["_h", "_origin"];
        private _r = _h getVariable ["agh_looseRope", objNull];
        if (isNull _r) exitWith { [-1, false, false, -1] };
        private _eye = (getPosASL _h) vectorAdd ((vectorUp _h) vectorMultiply 0.17);
        private _near = ((nearestObjects [ASLToAGL _origin, ["agh_hook_holder", "agh_hook_flying", "agh_loose_end"], 3, true]) + (allSimpleObjects [] select {
            ((getModelInfo _x) select 0) in ["hook_bare.p3d", "hook_bare_fly.p3d"] && { ((getPosASL _x) distance2D _origin) < 3 }
        }));
        [ropeLength _r, ((AGLToASL ((ropeEndPosition _r) select 0)) distance _eye) < 0.3, agh_loose_eh < 0, count _near]
    }, [_h, _origin]] call skd_fnc_on;
    ["the loose rope's length, its end at the hook's eye, the mod's per-frame handler gone, the mod's hook objects within 3 m of the origin", _m] call skd_fnc_evidence;
    [_m select 0, "==", agh_ropeLengthShort, "the loose rope is the game's rope at the short rope's length (ROPE-11)"] call skd_fnc_expect;
    [_m select 1, "==", true, "its end is tied at the missed hook's eye"] call skd_fnc_expect;
    [_m select 2, "==", true, "lying, it runs no per-frame script of the mod (PERF-01)"] call skd_fnc_expect;
    [_m select 3, "==", 0, "nothing of the hook is left where p1 fired from"] call skd_fnc_expect;
    [{ deleteVehicle (_this select 0) }, [_h], "server"] call skd_fnc_cleanup;
    // Picked up, it is the gun hook fired (GUN-04, ITM-04).
    [["server", { magazineCargo (_this select 0) }, [_h]] call skd_fnc_on, "==", ["agh_gunhook_short"], "the missed hook holds the short gun hook"] call skd_fnc_expect;
    ["p1", (getPosASL _h) vectorAdd [0, -1, 0], 0] call skd_fnc_place;
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_gunhook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { "agh_gunhook_short" in magazines (_this select 0) }, "p1 picks up the short gun hook", 15, [_p1]] call skd_fnc_waitUntil;
    [["p1", { { _x in ["agh_hook_short", "agh_hook_long"] } count magazines (_this select 0) }, [_p1]] call skd_fnc_on, "==", 0, "and no thrown hook"] call skd_fnc_expect;
}] call skd_fnc_step;
