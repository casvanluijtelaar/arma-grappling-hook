// @check PR-12 A player who joins late gets each rope up once, with its holder, and draws it as the others do
// @tags backend backend-m00 backend-rope PR-12 PLAT-08 MP-01 C5
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PR-12 and C5 (docs/placed-rope.md, "Placing" and "How the rope is drawn"). p1 puts the short rope B up
// and retrieves it, puts the long rope A up and gets on it from below. The late client p2 joins: it lists
// A alone, once, nothing of B, reads A's state and holder as the server does, and draws A through the
// hands of p1 as it sees them, as p1 does. The setup holds three games once p2 is in (spec/07-tech-stack.md,
// section 6.7, "Three games at most").

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["p1 puts rope B up and takes it down", {
    private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");
    ["p1", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;

private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on rope A from below", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 is HOLDING", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has p1 as the holder", 5, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2"] call skd_fnc_join;

["p2 lists rope A alone, once, and reads it and its holder as the server does", {
    ["p2", { !isNil "agh_rope_list" && { (_this select 0) in agh_rope_list } }, "p2 lists rope A", 30, [_a]] call skd_fnc_waitUntil;
    ["p2", { [count agh_rope_list, count agh_rope_drawn] }, "==", [1, 1], "p2 lists and draws one rope"] call skd_fnc_expectOn;
    [_a, ["p1", "p2"]] call (bk_rope get "expectAgree");
    ["p2", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "==", true, "p2 has p1 as the holder", 10, [_a, _p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p2 draws rope A through p1's hands as p1 does", {
    [_a, ["p1", "p2"], true] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p1 climbs down to the ground and retrieves rope A", {
    ["p1", { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1's climb ends", 5, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", _a] call (bk_rope get "retrieve");
    ["p2", { [count (agh_rope_list select { !isNull _x }), count agh_rope_drawn, agh_ropeCount] }, "==", [0, 0, 0], "p2 has no rope left", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;
