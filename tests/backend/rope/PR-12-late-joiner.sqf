// @check PR-12 A player who joins late gets each rope up once, with its holder, and draws it as the others do
// @tags backend backend-m00 backend-rope PR-12 PLAT-08 MP-01 C5
// @setups dedicated-cba dedicated-cba-ace
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PR-12 and C5 (docs/placed-rope.md, "Placing" and "How the rope is drawn"). p1 puts the short rope B up
// and retrieves it, and puts the long rope A up; p2 gets on A from below. The late client p3 joins: it
// lists A alone, once, nothing of B, reads A's state and holder as the server does, and draws A through
// the hands of p2 as it sees them.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p2 = ["p2"] call skd_fnc_player;

["p1 puts rope B up and takes it down", {
    private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");
    ["p1", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;

private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p2 gets on rope A from below", {
    ["p2", { _this call (call skd_lib_backend_rope get "give") }, [_p2, []]] call skd_fnc_on;
    ["p2", _scene get "belowA", 0] call skd_fnc_place;
    ["p2", { _this call agh_fnc_getOn; true }, [_p2, _a]] call skd_fnc_on;
    ["p2", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p2 is HOLDING", 10, [_p2]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has p2 as the holder", 5, [_a, _p2]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p3"] call skd_fnc_join;

["p3 lists rope A alone, once, and reads it and its holder as the server does", {
    ["p3", { !isNil "agh_rope_list" && { (_this select 0) in agh_rope_list } }, "p3 lists rope A", 30, [_a]] call skd_fnc_waitUntil;
    ["p3", { [count agh_rope_list, count agh_rope_drawn] }, "==", [1, 1], "p3 lists and draws one rope"] call skd_fnc_expectOn;
    [_a, ["p1", "p2", "p3"]] call (bk_rope get "expectAgree");
    ["p3", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "==", true, "p3 has p2 as the holder", 10, [_a, _p2]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p3 draws rope A through p2's hands as p1 and p2 do", {
    [_a, ["p1", "p2", "p3"], true] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p2 climbs down to the ground and retrieves rope A", {
    ["p2", { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_p2]] call skd_fnc_on;
    ["p2", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p2's climb ends", 5, [_p2]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p2", _a] call (bk_rope get "retrieve");
    ["p3", { [count (agh_rope_list select { !isNull _x }), count agh_rope_drawn, agh_ropeCount] }, "==", [0, 0, 0], "p3 has no rope left", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;
