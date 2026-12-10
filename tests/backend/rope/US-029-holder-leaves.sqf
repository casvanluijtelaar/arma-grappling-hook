// @check US-029 A player who leaves while on the rope they put up frees it at once, the rope stays, and back in the game they use it from the scroll menu
// @tags backend backend-m03 backend-rope US-029 US-031 US-046 MP-02 MP-03 PLAT-09 PLAT-08 C7
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-029 1, US-031 1 and 2, MP-02, MP-03 and the leave half of PLAT-09 (docs/multiplayer.md,
// "Disconnect"), and US-046 3 for a player who joins while a rope is up. p1 places the long rope A, gets
// on from the top, and leaves the game with skd_fnc_leave while holding it. The server frees the rope at
// once, the climber's helper goes, and the rope stays up, unchanged, as the server and the headless client
// read it. p1 joins again: its new unit lists the rope once, reads its state as the server and draws it,
// and from the foot of the face gets on, lets go and retrieves it with the scroll menu's actions. A crash
// is the user's to check in G7 (DEF-05, backend/g7/US-029-crash-while-holding).

call skd_lib_backend_rope;
// p1 leaves, so the cleanups run on the server alone.
[[]] call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the top", {
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { count (allMissionObjects "agh_climbHelper") == 1 } },
        "p1 holds the rope on the server, hung from its helper", 10, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

private _want = [];
["p1 leaves while holding the rope: the server frees it at once and the rope stays", {
    ["p1"] call skd_fnc_leave;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 3, [_a]] call skd_fnc_waitUntil;
    ["server", { count (allMissionObjects "agh_climbHelper") == 0 }, "the climber's helper goes", 10] call skd_fnc_waitUntil;
    private _left = ["server", { isNull (_this select 0) || { agh_ropeCount != 1 } || { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) } },
        "the rope changed", 5, [_a]] call skd_fnc_tryWaitUntil;
    [_left, "==", false, "the rope stays up and free for 5 s"] call skd_fnc_expect;
    _want = [_a] call (bk_rope get "snap");
    [[_want select 2, _want select 3, _want select 5, _want select 7], "==", ["agh_placed_long", "placed", objNull, 1],
        "the rope keeps its item and source, free and counted"] call skd_fnc_expect;
    [_a, ["hc1"]] call (bk_rope get "expectAgree");
}] call skd_fnc_step;

["p1 joins again and has the rope as the server", {
    ["p1"] call skd_fnc_join;
    ["p1", { !isNull player && { alive player } }, "p1 is in the game", 60] call skd_fnc_waitUntil;
    ["p1", { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } }, "p1 draws the rope", 20, [_a]] call skd_fnc_waitUntil;
    ["p1", { [count agh_rope_list, (agh_rope_list select 0) isEqualTo (_this select 0)] }, "==", [1, true], "p1 lists the rope once", 10, [_a]] call skd_fnc_expectOn;
    [[_a] call (bk_rope get "snap"), "==", _want, "the server's rope is unchanged"] call skd_fnc_expect;
    ["p1", { [player, []] call (call skd_lib_backend_rope get "give"); true }] call skd_fnc_on;
    [_a, ["p1", "hc1"]] call (bk_rope get "expectAgree");
    [_a, ["p1"]] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["back in the game, p1 gets on, lets go and retrieves the rope from the scroll menu", {
    private _u = ["p1"] call skd_fnc_player;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot of the face", 10, [_u, _pos]] call skd_fnc_waitUntil;
    ["p1", _u, "Get on rope"] call skd_fnc_useAction;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _u]] call skd_fnc_waitUntil;
    ["p1", _u, "Let go of the rope"] call skd_fnc_useAction;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    private _pos2 = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 where p1 stands", 10, [_u, _pos2]] call skd_fnc_waitUntil;
    ["p1", _u, "Retrieve rope"] call skd_fnc_useAction;
    ["p1", { "agh_placed_long" in items player }, "p1 has the hook back", 10] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) && { agh_ropeCount == 0 } }, "the rope is gone on the server and the count is 0", 10, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;
