// @check US-029 A player who leaves while on the grapple gun's line takes the line with them, and nothing of it is left on the edge
// @tags backend backend-m04 backend-gun US-029 MP-02 PLAT-09 GUN-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-029 3, MP-02 and the leave half of PLAT-09 for the grapple gun (docs/grapple-gun.md, "Getting off"). p1
// is on its line, 2 m up, and leaves the game with skd_fnc_leave. The server takes the line down at once: no
// line is left on the server, no reel is left, and the headless client draws nothing and has the line's
// anchor gone. p1 joins again and its new unit sees no line. A crash is the user's to check in G7 (DEF-05).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
[[]] call (bk_rope get "cleanup");
[[]] call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _line = objNull;
["p1 is on its line, 2 m up", {
    _line = (["p1", _scene] call (bk_gun get "onLine")) select 0;
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 2], 20] call skd_fnc_on;
    ["server", { count (allMissionObjects "agh_climbHelper") == 1 }, "p1 hangs from its helper", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 leaves: the line goes at once, and nothing of it is left", {
    ["p1"] call skd_fnc_leave;
    ["server", { isNull (_this select 0) || { (_this select 0) getVariable ["agh_rope_removed", false] } }, "the server takes the line down", 3, [_line]] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) && { agh_gun_reels isEqualTo [] } && { count (allMissionObjects "agh_climbHelper") == 0 } },
        "the line's anchor, every reel and the helper are gone", 10, [_line]] call skd_fnc_waitUntil;
    ["hc1", { isNull (_this select 0) }, "the headless client has the line gone", 10, [_line]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 joins again and sees no line", {
    ["p1"] call skd_fnc_join;
    ["p1", { !isNull player && { alive player } }, "p1 is in the game", 60] call skd_fnc_waitUntil;
    ["p1", { [count agh_line_list, count (allMissionObjects "agh_line_anchor")] }, "==", [0, 0], "p1 draws no line and the game has none", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;
