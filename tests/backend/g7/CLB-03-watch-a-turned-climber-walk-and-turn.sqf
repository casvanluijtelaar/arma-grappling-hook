// @check CLB-03 The user, at a second client on a dedicated server, watches another player turn on the wall and walk and climb turned, and judges any dip
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The dip docs/milestones/m06.md, "What MP-06 leaves open", leaves to the user (MP-06, CLB-03): a climber turned more
// than 5.5 degrees from the wall, walking or turning on it, may be drawn up to about 0.1 m low for a few frames at each
// put of their pose on every other machine. The stack of containers with the long rope at lip A; once the user has
// p2's window, p1 goes through a loop for 10 minutes at 10 m of rope above the hip: turns 60 degrees to the right and
// back at rest, 3 degrees a frame; turns 60 degrees to the right, walks the wall to the right turned for 4 s and swings
// back, climbs 2 m up turned and 2 m down; turns 60 degrees to the left and does the same to the left; turns back to the
// wall and walks it to the right facing it for 4 s, for comparison. p2 stands 8 m out from the face. Run it alone with
// the user at the machine: `shakedown run --setup dedicated-two-cba backend/g7/CLB-03-watch-a-turned-climber-walk-and-turn`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on and hangs 10 m below the top; p2 stands 8 m out from the face; p1 starts its loop", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
    ["p2", (_scene get "belowA") vectorAdd [0, -8, 0], 0] call skd_fnc_place;
    ["p1", {
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [player] spawn {
            params ["_u"];
            private _s = call skd_lib_backend_swing;
            private _t0 = diag_tickTime;
            private _wait = { private _t = time; waitUntil { time - _t > _this || { isNil "agh_climb_hold" } } };
            // [degrees from facing the wall] call _turnTo: 3 degrees a frame, as backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall turns.
            private _turnTo = {
                params ["_to"];
                private _t = diag_tickTime;
                waitUntil {
                    private _now = agh_climb_hold getOrDefault ["turn", 0];
                    if (abs (_to - _now) > 1) then { [_u, (3 min abs (_to - _now)) * ([-1, 1] select (_to > _now))] call agh_fnc_ropeTurn };
                    isNil "agh_climb_hold" || { abs (_to - (agh_climb_hold getOrDefault ["turn", 0])) <= 1 } || { diag_tickTime - _t > 20 }
                };
            };
            while { !isNil "agh_climb_hold" && { diag_tickTime - _t0 < 600 } } do {
                60 call _turnTo;
                0 call _turnTo;
                3 call _wait;
                {
                    _x params ["_turn", "_side"];
                    _turn call _turnTo;
                    2 call _wait;
                    [_u, _side] call agh_fnc_setSideInput;
                    4 call _wait;
                    [_u, "none"] call agh_fnc_setSideInput;
                    5 call _wait;
                    [_u, "up"] call agh_fnc_setClimbInput;
                    3 call _wait;
                    [_u, "down"] call agh_fnc_setClimbInput;
                    3 call _wait;
                    [_u, "none"] call agh_fnc_setClimbInput;
                    3 call _wait;
                } forEach [[60, "right"], [-60, "left"]];
                0 call _turnTo;
                2 call _wait;
                [_u, "right"] call agh_fnc_setSideInput;
                4 call _wait;
                [_u, "none"] call agh_fnc_setSideInput;
                5 call _wait;
                [_u, 10] call (_s get "toLen");
            };
        };
        true
    }] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 8 m out from a container stack. p1, another player, hangs 10 m below the top of a rope on its face and, for 10 minutes: turns 60 degrees to the right and back at rest; turns right, walks the wall to the right so turned, swings back, climbs up and down turned; does the same turned to the left; then walks the wall facing it, for comparison.",
    "1. Watch p1 while turned and turning: other machines may draw a turned climber up to about 0.1 m low for a few frames each time the pose is put again, about once a walk loop or once in 0.15 s while turning. Do you see p1 dip or twitch? How often, and how much does it bother you, against the walk facing the wall at the end of each loop?",
    "2. Look whether p1's feet stay on the wall while the hips and upper body turn.",
    "3. Walk nearer, to about 3 m, and further, to about 50 m; tell the round whether the dip is acceptable for release (MP-06 leaves it to you)."
]] call skd_fnc_handOver;
