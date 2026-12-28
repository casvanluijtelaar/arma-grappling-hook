// @check SPK-07 The scene of the look at the laid ropes builds: every rope laid and drawn, none through anything solid, and off again after
// @tags backend backend-m14 backend-lay SPK-07 ROPE-10
// @setups sp-cba sp-altis-cba dedicated-hc-cba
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
    [agh_ropeCount, "==", count _all, "each counts as a rope (CFG-03)"] call skd_fnc_expect;
    [{ isNull (_x getOrDefault ["anchor", objNull]) } count _all, "==", 0, "every landing left a rope"] call skd_fnc_expect;
    private _bad = _all select { (([(_x get "result") select 0, _x get "past"] call (bk_lay get "through")) findIf { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } }) >= 0 };
    ["ropes through something solid", _bad apply { [_x get "origin", _x get "touched", (_x get "result") select 0] }] call skd_fnc_evidence;
    ["corners of each rope", _all apply { count ((_x get "result") select 0) }] call skd_fnc_evidence;
}] call skd_fnc_step;
["p1 draws every rope", {
    ["p1", { count agh_rope_drawn == (_this select 0) && { (values agh_rope_drawn) findIf { ((_x select 1) + (_x select 2) + [_x select 6]) findIf { isNull _x } >= 0 } < 0 } }, "p1 has every rope's objects", 20, [count _landings]] call skd_fnc_waitUntil;
    ["drawn objects on p1, frames a second", ["p1", { private _n = 0; { _n = _n + count (_y select 1) + count (_y select 2) + 1 } forEach agh_rope_drawn; [_n, diag_fps] }] call skd_fnc_on] call skd_fnc_evidence;
}] call skd_fnc_step;
["off, a landing is decided by the edge check and the queue stays empty", {
    agh_lay_live = false;
    call (bk_lay get "clear");
    private _u = ["p1"] call skd_fnc_player;
    ["server", { agh_ropeCount == 0 }, "the laid ropes are gone from the count", 10] call skd_fnc_waitUntil;
    private _before = agh_ropeCount;
    // One of the landings the edge check of ROPE-03 calls a catch.
    private _i = _landings findIf { ([_x get "touched", _x get "toward", _x get "origin", objNull, _x get "object"] call agh_fnc_findEdge) select 0 };
    [_i, ">=", 0, "a landing the edge check catches"] call skd_fnc_expect;
    private _l = _landings select _i;
    bk_decided = [];
    private _eh = ["agh_decided", { bk_decided pushBack (_this select [2, 2]) }] call CBA_fnc_addEventHandler;
    [_u, "agh_hook_long", _l get "origin", _l get "touched", _l get "normal", _l get "toward", _l get "origin", _l get "object"] call agh_fnc_landingDecide;
    ["agh_decided", _eh] call CBA_fnc_removeEventHandler;
    [agh_lay_queue, "==", [], "nothing in the queue"] call skd_fnc_expect;
    [agh_lay_eh, "<", 0, "no handler runs for it"] call skd_fnc_expect;
    [bk_decided param [0, []], "==", ["catch", ""], "the edge check decides it, a catch"] call skd_fnc_expect;
    ["server", { agh_ropeCount == (_this select 0) }, "the rope is today's, on its anchor", 10, [_before + 1]] call skd_fnc_waitUntil;
    { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach ((allMissionObjects "agh_anchor") select { (getPosASL _x) distance (_l get "touched") < 3 });
}] call skd_fnc_step;
