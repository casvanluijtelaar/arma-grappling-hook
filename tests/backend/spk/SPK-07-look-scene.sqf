// @check SPK-07 The scene of the look at the laid ropes builds: every rope laid and drawn, none through anything solid, and off again after
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10
// @setups sp-cba dedicated-hc-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The scene SPK-07-ropes-over-the-targets hands to the user (backend_lay, "look"), without the hand over. And with the
// laid rope off, as every build has it, a landing is decided as ROPE-03 says and nothing of the queue runs.

call skd_lib_backend_lay;
private _landings = [];
["the scene stands and every rope is up", {
    (call (bk_lay get "look")) params ["_objs", "_all"];
    _landings = _all;
    [count _objs, "==", 9, "nine targets"] call skd_fnc_expect;
    [count _all, ">=", 20, "at least twenty ropes"] call skd_fnc_expect;
    [{ isNull (_x getOrDefault ["anchor", objNull]) } count _all, "==", 0, "every landing left a rope"] call skd_fnc_expect;
    private _bad = _all select { (([(_x get "result") select 0, _x get "past"] call (bk_lay get "through")) findIf { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } }) >= 0 };
    ["ropes through something solid", _bad apply { [_x get "origin", _x get "touched", (_x get "result") select 0] }] call skd_fnc_evidence;
    ["corners of each rope", _all apply { count ((_x get "result") select 0) }] call skd_fnc_evidence;
}] call skd_fnc_step;
["p1 draws every rope", {
    ["p1", { count agh_lay_drawn == (_this select 0) && { (keys agh_lay_drawn) findIf { (agh_lay_drawn get _x) findIf { isNull _x } >= 0 } < 0 } }, "p1 has every rope's objects", 20, [count _landings]] call skd_fnc_waitUntil;
    ["drawn objects on p1, frames a second", ["p1", { private _n = 0; { _n = _n + count _y } forEach agh_lay_drawn; [_n, diag_fps] }] call skd_fnc_on] call skd_fnc_evidence;
}] call skd_fnc_step;
["off, a landing is decided by the edge check and the queue stays empty", {
    agh_lay_live = false;
    call agh_fnc_layRemove;
    private _u = ["p1"] call skd_fnc_player;
    private _before = count agh_rope_list;
    private _l = _landings select 0;
    [_u, "agh_hook_long", _l get "origin", _l get "touched", _l get "normal", _l get "toward", _l get "origin", _l get "object"] call agh_fnc_landingDecide;
    [agh_lay_queue, "==", [], "nothing in the queue"] call skd_fnc_expect;
    [agh_lay_eh, "<", 0, "no handler runs for it"] call skd_fnc_expect;
    [count agh_rope_list, "==", _before + 1, "the rope is today's, on its anchor"] call skd_fnc_expect;
    { if ((getPosASL _x) distance (_l get "touched") < 3) then { [_x] call agh_fnc_ropeRemove } } forEach +agh_rope_list;
}] call skd_fnc_step;
