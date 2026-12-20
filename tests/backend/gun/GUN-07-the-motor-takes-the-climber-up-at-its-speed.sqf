// @check GUN-07 With the grapple gun in hand the motor takes a climber up and down any rope at the motor speed, a tired one too, and draws no stamina
// @tags backend backend-m17 backend-gun GUN-07 CLB-04
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-07 (docs/grapple-gun.md, "The motor"). p1 fires the long gun hook at lip A from 3 m out, walks to the face and
// gets on with climb up, the gun in hand, and stamina set low enough to be tired: climbing up for 2 s shortens the
// rope above the hip by agh_speedMotor a second, within 15%, and stamina does not fall; climbing down for 2 s
// lengthens it by the same.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 rides the motor up and down, tired", {
    (["p1", _scene, 8] call (bk_gun get "onFoot")) params ["_a"];
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { !isNil "agh_foot_hold" && { [_this select 0, agh_foot_hold get "anchor"] call agh_fnc_footAtWall } }, "p1 is at the wall", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 gets on the rope", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" }, "the gun is in hand on the rope", 10, [_p1]] call skd_fnc_waitUntil;
    private _ride = {
        params ["_input"];
        ["p1", {
            params ["_u", "_input"];
            _u setStamina 3;
            private _s0 = getStamina _u;
            private _l0 = agh_climb_hold get "len";
            [_u, _input] call agh_fnc_setClimbInput;
            private _t0 = diag_tickTime;
            waitUntil { diag_tickTime - _t0 >= 2 || { isNil "agh_climb_hold" } };
            if (isNil "agh_climb_hold") exitWith { [0, 0, 0, 0] };
            private _l1 = agh_climb_hold get "len";
            [_u, "none"] call agh_fnc_setClimbInput;
            [abs (_l1 - _l0) / (diag_tickTime - _t0), _s0, getStamina _u, agh_speedMotor]
        }, [_p1, _input], 20] call skd_fnc_on
    };
    private _up = ["up"] call _ride;
    ["up: rate, stamina before, after, the motor speed", _up] call skd_fnc_evidence;
    [abs ((_up select 0) - (_up select 3)) / (_up select 3), "<", 0.15, "the motor takes p1 up at the motor speed, tired"] call skd_fnc_expect;
    [_up select 2, ">=", (_up select 1) - 0.01, "stamina does not fall"] call skd_fnc_expect;
    private _down = ["down"] call _ride;
    ["down: rate, stamina before, after, the motor speed", _down] call skd_fnc_evidence;
    [abs ((_down select 0) - (_down select 3)) / (_down select 3), "<", 0.15, "the motor takes p1 down at the motor speed"] call skd_fnc_expect;
}] call skd_fnc_step;
