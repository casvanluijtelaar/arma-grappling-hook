// @check PLAT-04 The user, at a second client on a dedicated server, watches another player go through every rope state with a weapon in hand
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M05's look with a second player, carried to M06 (DEF-07; PLAT-04, CLB-03, docs/animations.md, "Every machine shows
// the climber's state"): every rope state, the hip and the turn on the wall, which other machines draw from the states
// the server relays, from a second player's seat. The stack of containers with the long rope at lip A; p1 carries an MX
// and a P07 and, once the user has p2's window, goes through the loop backend/g7/CLB-03-a-climber-seen-and-the-models
// gives its soldier, for 10 minutes: to 14 m of rope above the hip, holds, switches to the pistol and back, turns 115
// degrees to the right and climbs up turned, turns 115 degrees to the left and climbs down turned, turns back to the
// wall, walks the wall to the left and swings back, pushes off, climbs to 8 m and slides. p2 stands 10 m out from the
// face. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/PLAT-04-watch-every-rope-state-from-a-second-seat`.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 with an MX gets on at the foot of the face; p2 stands 10 m out; p1 starts its loop", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit"); (_this select 0) selectWeapon primaryWeapon (_this select 0); true }, [_p1], 20] call skd_fnc_on;
    ["p2", (_scene get "belowA") vectorAdd [0, -10, 0], 0] call skd_fnc_place;
    ["p1", {
        params ["_a"];
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [player, _a] spawn {
            params ["_u", "_a"];
            private _s = call skd_lib_backend_swing;
            if !([_u, _a] call (_s get "getOn")) exitWith {};
            private _t0 = diag_tickTime;
            private _wait = { private _t = time; waitUntil { time - _t > _this || { isNil "agh_climb_hold" } } };
            // [degrees from facing the wall] call _turnTo: turns as fast as a player looks round, 90 degrees a second.
            private _turnTo = {
                params ["_to"];
                private _frame = diag_frameNo;
                private _t = time;
                waitUntil {
                    if (diag_frameNo > _frame && { !isNil "agh_climb_hold" }) then {
                        _frame = diag_frameNo;
                        private _left = _to - (agh_climb_hold get "turn");
                        private _step = 90 * diag_deltaTime;
                        [_u, (_left min _step) max -_step] call agh_fnc_ropeTurn;
                    };
                    isNil "agh_climb_hold" || { abs (_to - (agh_climb_hold get "turn")) < 1 } || { time - _t > 8 }
                };
            };
            while { !isNil "agh_climb_hold" && { diag_tickTime - _t0 < 600 } } do {
                [_u, 14] call (_s get "toLen");
                6 call _wait;
                _u selectWeapon handgunWeapon _u;
                6 call _wait;
                _u selectWeapon primaryWeapon _u;
                4 call _wait;
                115 call _turnTo;
                2 call _wait;
                [_u, "up"] call agh_fnc_setClimbInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                -115 call _turnTo;
                2 call _wait;
                [_u, "down"] call agh_fnc_setClimbInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                0 call _turnTo;
                [_u, "left"] call agh_fnc_setSideInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setSideInput;
                6 call _wait;
                [_u] call agh_fnc_pushOff;
                8 call _wait;
                [_u, 8] call (_s get "toLen");
                [_u, "slide"] call agh_fnc_setClimbInput;
                2 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                6 call _wait;
            };
        };
        true
    }, [_a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 10 m out from a container stack. p1, another player, climbs the rope on its face in a loop for 10 minutes: climbs, holds, switches to the pistol and back, turns to both sides and climbs turned, walks the wall, pushes off and swings, slides.",
    "1. Look whether you see p1 in each state as on p1's own machine: hanging from the rope at the hip, leaning back with the feet on the wall, walking it up, down and sideways, the weapon in hand throughout; turned to either side the feet stay on the wall while hips and upper body turn.",
    "2. Look whether the rope runs to p1's hip and hangs down from it, and no move snaps into the next.",
    "3. Walk nearer and further, up to about 50 m, and tell the round what you see."
]] call skd_fnc_handOver;
