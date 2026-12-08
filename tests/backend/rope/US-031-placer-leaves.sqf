// @check US-031 A rope stays, free, when the player who placed it leaves, and another player gets on, lets go and retrieves it
// @tags backend backend-m00 backend-rope US-031 PLAT-09 P3
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-031 1 and 2 and the leave half of PLAT-09 (P3); a crash waits on DEF-05. p1 places the short rope B
// and leaves with skd_fnc_leave. The rope stays up and free, read and drawn alike by p2; p2 gets on from
// the top, lets go and retrieves it.

call skd_lib_backend_rope;
// p1 leaves, so the cleanups run on the server and p2 alone.
[["p2"]] call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p2 = ["p2"] call skd_fnc_player;
private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");

["p1"] call skd_fnc_leave;

["rope B stays up and free, and p2 reads and draws it as the server", {
    private _left = ["server", { isNull (_this select 0) || { agh_ropeCount != 1 } || { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) } },
        "the rope changed", 5, [_b]] call skd_fnc_tryWaitUntil;
    [_left, "==", false, "the rope is not taken down"] call skd_fnc_expect;
    [[isNull _b, agh_ropeCount, _b getVariable ["agh_holder", 0]], "==", [false, 1, objNull], "the rope is up, counted and free"] call skd_fnc_expect;
    [_b, ["p2"]] call (bk_rope get "expectAgree");
    [_b, ["p2"]] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p2 gets on from the top and lets go", {
    ["p2", { _this call (call skd_lib_backend_rope get "give") }, [_p2, []]] call skd_fnc_on;
    ["p2", _scene get "onTopB", 180] call skd_fnc_place;
    ["p2", { _this call agh_fnc_getOn; true }, [_p2, _b]] call skd_fnc_on;
    ["p2", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p2 is AT_TOP", 10, [_p2]] call skd_fnc_waitUntil;
    ["p2", { _this call (call skd_lib_backend_rope get "keepAlive"); [_this select 0] call agh_fnc_letGo; ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, [_p2]] call skd_fnc_on;
    ["p2", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p2 lands", 15, [_p2]] call skd_fnc_waitUntil;
    ["p2", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p2]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_b]] call skd_fnc_waitUntil;
    ["p2", { if !(lifeState (_this select 0) in ["HEALTHY", "INJURED"]) then { _this call (call skd_lib_backend_rope get "heal") }; lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p2 is healed and awake", 15, [_p2]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 retrieves the rope from the top", {
    ["p2", _scene get "onTopB", 180] call skd_fnc_place;
    ["p2", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;
