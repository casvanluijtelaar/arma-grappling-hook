// @check MP-06 The user, at a second client on a dedicated server, watches another player swing, walk the wall, push off, bound down, let go and get on again
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M02's look with a second player, carried to M06 (DEF-07; plan/milestones/m02.md, "G7 results"; MP-06): the swing,
// walking the wall, pushing off and letting go, from a watcher's seat. The stack of containers with the long rope at
// lip A; p1 gets on from the foot of the face and, once the user has p2's window, goes through a loop for 10 minutes at
// 10 m of rope above the hip: a push off straight out, a push off to the right, a walk to the left for 4 s and back, a
// walk to the right for 4 s and back, a bound down the wall (a push off with slide held), then down to 2 m above the
// ground, a let go, and on again. The swing onto a balcony is backend/g7/CLB-15-watch-a-step-off-onto-a-balcony. p2
// stands 12 m out from the face. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/MP-06-watch-a-swing-a-walk-and-a-push-off`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on and hangs 10 m below the top; p2 stands 12 m out from the face; p1 starts its loop", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
    ["p2", (_scene get "belowA") vectorAdd [0, -12, 0], 0] call skd_fnc_place;
    ["p1", {
        params ["_a", "_below"];
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [_a, _below] spawn {
            params ["_a", "_below"];
            private _s = call skd_lib_backend_swing;
            private _t0 = diag_tickTime;
            private _wait = { _this call (call skd_lib_backend_swing get "waitGame") };
            while { diag_tickTime - _t0 < 600 } do {
                if (isNil "agh_climb_hold") then {
                    player setPosASL _below;
                    [1] call _wait;
                    [player, _a] call (_s get "getOn");
                };
                [player, 10] call (_s get "toLen");
                [player] call agh_fnc_pushOff;
                [6] call _wait;
                [player, "right"] call agh_fnc_setSideInput;
                [player] call agh_fnc_pushOff;
                [player, "none"] call agh_fnc_setSideInput;
                [7] call _wait;
                [player, "left"] call agh_fnc_setSideInput;
                [4] call _wait;
                [player, "none"] call agh_fnc_setSideInput;
                [5] call _wait;
                [player, "right"] call agh_fnc_setSideInput;
                [4] call _wait;
                [player, "none"] call agh_fnc_setSideInput;
                [5] call _wait;
                [player, "slide"] call agh_fnc_setClimbInput;
                [player] call agh_fnc_pushOff;
                [1.5] call _wait;
                [player, "none"] call agh_fnc_setClimbInput;
                [5] call _wait;
                if (!isNil "agh_climb_hold") then {
                    [player, ((agh_climb_hold get "lenMax") - 1) max 10] call (_s get "toLen");
                    [player] call agh_fnc_letGo;
                };
                [4] call _wait;
            };
        };
        true
    }, [_a, _scene get "belowA"]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand 12 m out from a container stack on a dedicated server. p1, another player, hangs on a rope on its face and goes through a loop for 10 minutes: a push off straight out, a push off to the right, a walk along the wall to the left and to the right with a swing back each time, a bound down the wall, then down near the ground, a let go, and on again.",
    "1. Look whether p1 swings, walks and pushes off smoothly, on the path a climber takes, with no jumps back and forth, and lands back on the wall without bouncing.",
    "2. Look whether p1 falls from the let go as a soldier does and stands, and gets on again without snapping.",
    "3. Look whether the rope runs to p1's hip throughout.",
    "4. Walk nearer and further, up to about 50 m, and say whether it looks the same; tell the round what you see."
]] call skd_fnc_handOver;
