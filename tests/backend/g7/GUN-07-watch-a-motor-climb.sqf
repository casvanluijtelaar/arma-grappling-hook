// @check GUN-07 The user, at a second client on a dedicated server, watches another player ride the grapple gun's motor up a rope and slide down
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's look with a second player, carried to M06 (DEF-07; plan/milestones/m17.md, "What only more machines show";
// GUN-07, docs/grapple-gun.md): a climb by motor seen by another player. The stack of containers with the long rope at lip A;
// p1 holds the grapple gun, loaded. Once the user has p2's window, p1 goes through a loop for 10 minutes: gets on from
// the foot of the face with the gun in hand, rides the motor up 8 m, holds 4 s, slides down to the foot, and gets on
// again. p2 stands 12 m out from the face. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/GUN-07-watch-a-motor-climb`.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 with the gun in hand at the foot of the face; p2 12 m out; p1 starts its loop", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" }, "p1 holds the gun", 10, [_p1]] call skd_fnc_waitUntil;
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
                    player selectWeapon "agh_gun";
                    [1] call _wait;
                    [player, _a] call (_s get "getOn");
                };
                [player, "up", 8] call (call skd_lib_backend_rope get "climb");
                [4] call _wait;
                [player, "slide"] call agh_fnc_setClimbInput;
                private _t = diag_tickTime;
                waitUntil { isNil "agh_climb_hold" || { diag_tickTime - _t > 20 } };
                [3] call _wait;
            };
        };
        true
    }, [_a, _scene get "belowA"]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 12 m out from a container stack. p1, another player, gets on the rope on its face with the grapple gun in hand, rides the gun's motor 8 m up, holds, slides down to the foot and gets on again, for 10 minutes.",
    "1. Look whether p1 rides up seated in the harness under the rope, knees bent and lower legs hanging, feet off the face, at the motor's steady speed, with no jumps, and holds still where the motor stops.",
    "2. Look whether p1 slides down as a fast-roper does, upright under the hands, legs together and the rope between the boots.",
    "3. Listen: is the motor heard while p1 rides it?",
    "4. Walk nearer and further, up to about 50 m, and tell the round what you see."
]] call skd_fnc_handOver;
