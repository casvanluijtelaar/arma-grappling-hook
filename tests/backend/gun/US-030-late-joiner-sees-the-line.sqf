// @check US-030 A player who joins late sees a grapple gun line that is out with its rider, as the server has it, and never a line that went
// @tags backend backend-m04 backend-gun US-030 PLAT-08 MP-01 ROPE-05 C5
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-030 2, PLAT-08 for the grapple gun (docs/grapple-gun.md, "What every player sees"). Waits on another
// machine (DEF-07). p1 is on its line, 2 m up; then p2 joins. Before p2 can act it draws the line from its hook
// to p1's hands, within 1 m of the server's line, and lists it for no rope action. p1 climbs over, the line
// reels in, and p2 draws nothing of it and has its anchor gone. p2 leaves and joins again: no line is drawn,
// as the line's one join-in-progress entry went with it (C5).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
[["p1"]] call (bk_rope get "cleanup");
[["p1"]] call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _line = objNull;
["p1 is on its line, 2 m up, and p2 joins", {
    _line = (["p1", _scene] call (bk_gun get "onLine")) select 0;
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 2], 20] call skd_fnc_on;
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } }, "p2 is in the game", 60] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 draws the line with p1 on it, as the server has it, and lists it for no rope action", {
    [_line, ["p1", "p2"]] call (bk_gun get "expectDrawn");
    ["p2", { [(_this select 0) in agh_line_list, (_this select 0) in agh_rope_list, (_this select 0) getVariable ["agh_holder", objNull]] }, "==", [true, false, _p1],
        "p2 draws the line, lists it for no rope action and has p1 on it", 10, [_line]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 climbs over and the line reels in: p2 draws nothing of it", {
    ["p1", { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "AT_TOP" }, "p1 reaches the anchor", 60, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull (_this select 0) }, "the line's anchor is gone", (agh_gunRange / agh_reelSpeed) + 5, [_line]] call skd_fnc_waitUntil;
    ["p2", { isNull (_this select 0) && { agh_line_list isEqualTo [] } && { agh_line_drawn isEqualTo [] } }, "p2 draws nothing of the line", 5, [_line]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 joins again and draws no line", {
    ["p2"] call skd_fnc_leave;
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } }, "p2 is in the game", 60] call skd_fnc_waitUntil;
    ["p2", { [count agh_line_list, count (allMissionObjects "agh_line_anchor")] }, "==", [0, 0], "p2 draws no line and the game has none", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;
