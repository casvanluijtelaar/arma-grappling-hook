// @check US-057 The user, at a client that joined late, watches a climber climb, swing and stop
// @tags G7 G7-m03
// @setups dedicated-late-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M03's G7, a climber seen from a client that joined late (plan/milestones/m03.md; docs/milestones/m03.md,
// "G7"). In dedicated-late-cba, a look carried to M06 (DEF-07). p1 gets on the long rope A from the
// foot of the face; then p2 joins, and p1 climbs and holds in a loop, between 12 m and 15 m of rope above the hip, so never to the ground: up 3 m, hold 4 s, a push off, hold
// 6 s, down 3 m, hold 4 s, for 10 minutes. Each hold is the point the climber's own machine stops at; the
// user judges from p2 whether p1 stops there. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-late-cba backend/g7/US-057-watch-a-climber-after-joining-late`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on, p2 joins and stands 12 m out from the face, and p1 starts its climbing loop", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope", 10] call skd_fnc_waitUntil;
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } }, "p2 is in the game", 60] call skd_fnc_waitUntil;
    call (bk_rope get "g7NoThrowables");
    ["p2", (_scene get "belowA") vectorAdd [0, -12, 0], 0] call skd_fnc_place;
    ["p1", {
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [] spawn {
            private _t0 = diag_tickTime;
            private _wait = { params ["_s"]; private _t = diag_tickTime; waitUntil { diag_tickTime - _t > _s || { isNil "agh_climb_hold" } } };
            while { !isNil "agh_climb_hold" && { diag_tickTime - _t0 < 600 } } do {
                [player, 12, 0.6] call (call skd_lib_backend_swing get "toLen");
                [4] call _wait;
                if (isNil "agh_climb_hold") exitWith {};
                [player] call agh_fnc_pushOff;
                [6] call _wait;
                if (isNil "agh_climb_hold") exitWith {};
                [player, 15, 0.6] call (call skd_lib_backend_swing get "toLen");
                [4] call _wait;
            };
        };
        true
    }] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You joined late and watch p1, another player, on a rope on the face of a container stack in front of you, on a dedicated server.",
    "p1 climbs 3 m up, holds, pushes off the wall, swings back, holds, climbs 3 m down and holds, again and again for 10 minutes.",
    "Look whether p1 moves smoothly along the rope and on the swing, with no jumps back and forth.",
    "Look whether p1 stops at a point and stays there, without creeping or snapping to another point after stopping.",
    "Walk nearer and further, up to about 50 m, and say whether it looks the same."
]] call skd_fnc_handOver;
