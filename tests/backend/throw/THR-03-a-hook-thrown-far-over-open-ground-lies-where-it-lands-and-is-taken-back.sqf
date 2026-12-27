// @check THR-03 A short hook thrown far over open ground flies its whole throw past its rope's length, lies where it lands with its rope, leaves nothing at the thrower, and is taken back with Take
// @tags backend backend-m17 backend-throw THR-03 ROPE-11 US-016 US-025
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-03, ROPE-11 and US-016 criterion 3, the user's look at US-076 of 2026-12-20: a short hook thrown at open ground
// could not be taken back, and a second hook with its rope lay at the throwing spot; and the user's decision that a
// hook's rope running out does not stop it in flight. p1 throws the short hook onto open ground 25 m away. The server
// decides a miss outOfReach; one missed hook is made, within 2 m of where the hook was last seen in flight and more than
// 5 m past the short rope's length from the throw's origin; it holds the short hook and is laid at rest; p1's loose rope
// lies tied at its eye. On p1, within 3 m of the throw's origin, lies no missed hook, no loose rope's end and no bare
// hook the mod draws. p1 takes the hook back with the game's Take: p1 carries the short hook, and the missed hook and its
// loose rope are gone.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _x0 = 1000;
private _y0 = 960;
private _ground = getTerrainHeightASL [_x0, _y0];

private _h = objNull;
private _origin = [];
["p1 throws the short hook 25 m over open ground: it flies past its rope and lies where it lands", {
    [[_x0, _y0, _ground], 180] call (bk_throw get "stand");
    ["p1", { (_this select 0) removeMagazines "agh_hook_short"; true }, [_p1]] call skd_fnc_on;
    private _target = [_x0, _y0 - 25, getTerrainHeightASL [_x0, _y0 - 25]];
    (["agh_hook_short", _target, 30] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new", "_snd"];
    _origin = _t get "origin";
    ["the throw's origin, the hook's last position, the report", [_origin, _t get "last", _t get "report"]] call skd_fnc_evidence;
    [_dec, "==", [_p1, "agh_hook_short", "miss", "outOfReach"], "a miss beyond reach"] call skd_fnc_expect;
    [count _anchors, "==", 0, "no rope"] call skd_fnc_expect;
    [_new apply { magazineCargo _x }, "==", [["agh_hook_short"]], "one missed hook, holding the short hook"] call skd_fnc_expect;
    _h = _new param [0, objNull];
    private _d = (getPosASL _h) distance2D _origin;
    ["the missed hook's distance from the origin, and from where the hook was last seen", [_d, (getPosASL _h) distance2D (_t get "last")]] call skd_fnc_evidence;
    [_d, ">", agh_ropeLengthShort + 5, "the hook flew on past its rope's length: the rope did not stop it"] call skd_fnc_expect;
    [(getPosASL _h) distance2D (_t get "last"), "<", 2, "it lies where it landed"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_hook_laid", false] }, "the server lays the missed hook at rest", 15, [_h]] call skd_fnc_waitUntil;
    ["p1", { private _k = (_this select 0) getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } }, "p1's loose rope lies at rest", 20, [_h]] call skd_fnc_waitUntil;
    private _m = ["p1", {
        params ["_h", "_origin"];
        private _r = _h getVariable ["agh_looseRope", objNull];
        private _eye = (getPosASL _h) vectorAdd ((vectorUp _h) vectorMultiply 0.17);
        private _near = ((nearestObjects [ASLToAGL _origin, ["agh_hook_holder", "agh_hook_flying", "agh_loose_end"], 3, true]) + (allSimpleObjects [] select {
            ((getModelInfo _x) select 0) in ["hook_bare.p3d", "hook_bare_fly.p3d"] && { ((getPosASL _x) distance2D _origin) < 3 }
        })) apply { [typeOf _x, (getModelInfo _x) select 0, getPosASL _x] };
        [!isNull _r && { ((AGLToASL ((ropeEndPosition _r) select 0)) distance _eye) < 0.3 }, _near, count agh_loose]
    }, [_h, _origin]] call skd_fnc_on;
    ["the loose rope tied at the hook's eye, the mod's hook objects within 3 m of the origin, p1's loose ropes", _m] call skd_fnc_evidence;
    [_m select 0, "==", true, "the loose rope lies tied at the missed hook's eye (ROPE-11)"] call skd_fnc_expect;
    [_m select 1, "==", [], "nothing of the hook is left where p1 threw from"] call skd_fnc_expect;
    [_m select 2, "==", 1, "p1 has one loose rope, the missed hook's"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 takes the hook back with the game's Take", {
    [(getPosASL _h) vectorAdd [0, 1, 0], 180] call (bk_throw get "stand");
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { "agh_hook_short" in magazines (_this select 0) }, "p1 carries the short hook again", 15, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) }, "the emptied missed hook is gone", 15, [_h]] call skd_fnc_waitUntil;
    ["p1", { count agh_loose == 0 }, "its loose rope is gone with it", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;
