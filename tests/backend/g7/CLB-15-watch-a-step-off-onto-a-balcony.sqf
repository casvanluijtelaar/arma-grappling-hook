// @check CLB-15 The user, at a second client on a dedicated server, watches another player swing onto a balcony and step off the rope there
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M17's look with a second player, carried to M06 (DEF-07; plan/milestones/m17.md, "What only more machines show";
// CLB-15, CLB-16): a climber who steps off the rope onto a balcony, seen by another player. The stack of containers
// with the long rope at lip A and a balcony, a container against the face 5.4 m up whose west end is 0.5 m east of the
// rope, as backend/climb/CLB-16-a-swing-onto-a-balcony-takes-the-climber-off-the-rope builds it. Once the user has p2's
// window, p1 goes through a loop for 10 minutes: gets on from the top beside the anchor, climbs down until its feet are just above
// the balcony's floor, swings east onto it and stands there off the rope, waits 6 s, and is put back on the top. p2 stands
// 14 m out from the face. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/CLB-15-watch-a-step-off-onto-a-balcony`.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _faceY = 1040 - 1.24;
private _bx = (_onTop select 0) + 3.5;
private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
_balcony enableSimulationGlobal false;
_balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
{
    [_x, { !isNull (_this select 0) && { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.5 } }, format ["%1 has the balcony", _x], 20, [_balcony, [_bx, _faceY - 1.3]]] call skd_fnc_waitUntil;
} forEach ["p1", "p2"];
private _topB = ([[_bx, _faceY - 1.5], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
[_topB - _ground, ">", 6, "the balcony's top is well above the ground"] call skd_fnc_expect;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");

["p2 stands 14 m out from the face; p1 starts its loop onto the balcony", {
    ["p2", (_scene get "belowA") vectorAdd [2, -14, 0], 0] call skd_fnc_place;
    ["p1", {
        params ["_a", "_topB", "_onTop"];
        if (!isNil "bk_g7Loop") then { terminate bk_g7Loop };
        bk_g7Loop = [player, _a, _topB, _onTop] spawn {
            params ["_u", "_a", "_topB", "_onTop"];
            private _s = call skd_lib_backend_swing;
            private _t0 = diag_tickTime;
            private _wait = { _this call (call skd_lib_backend_swing get "waitGame") };
            while { diag_tickTime - _t0 < 600 && { alive _u } && { _u isEqualTo player } } do {
                // From the top beside the anchor, as the balcony beside the rope stops a climb up from its foot below it.
                _u setDir 180;
                _u setPosASL _onTop;
                [1] call _wait;
                if ([_u, _a] call (_s get "getOn")) then {
                    [_u, ((getPosASL _a) select 2) - (_topB + 0.03) - 1, 1.5] call (_s get "toLen");
                    [2] call _wait;
                    if (!isNil "agh_climb_hold") then {
                        agh_climb_hold set ["vel", [3.5, 0, 0]];
                        agh_climb_hold set ["atRest", false];
                    };
                };
                [8] call _wait;
                // A swing that did not end on the balcony lets go onto it or the ground, unhurt.
                if (!isNil "agh_climb_hold") then {
                    _u allowDamage false;
                    [_u] call agh_fnc_letGo;
                    [4] call _wait;
                    _u allowDamage true;
                };
            };
        };
        true
    }, [_a, _topB, _onTop]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand on a dedicated server 14 m out from a container stack with a balcony on its face. p1, another player, gets on the rope at the top, climbs down until its feet are just over the balcony's floor, swings to the right onto the balcony and stands there off the rope; then starts again, for 10 minutes.",
    "1. Look whether p1's swing onto the balcony is smooth, and whether p1's feet come down on the balcony's floor and p1 stands there, as at a rope's foot, with no snap or fall.",
    "2. Look whether the rope stays hanging where it was once p1 is off it.",
    "3. Walk nearer and further and tell the round what you see."
]] call skd_fnc_handOver;
