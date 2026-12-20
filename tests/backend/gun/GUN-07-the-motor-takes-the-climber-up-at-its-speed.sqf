// @check GUN-07 With the grapple gun in hand the motor takes a climber up and down any rope at the motor speed in its own pose, a tired one too, draws no stamina, and drawing the main weapon goes back to the hand climb
// @tags backend backend-m17 backend-gun GUN-07 CLB-04 CLB-03 US-003
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-07 and US-003 (docs/grapple-gun.md, "The motor"). p1 fires the long gun hook at lip A from 8 m out; the rope
// hangs free (GUN-02). At the face's foot p1 gets on it, the gun in hand, and stamina set low enough to be tired:
// climbing up for 2 s shortens the rope above the hip by agh_speedMotor a second, within 15%, in the motor's own pose
// (agh_rope_motor) and in no hand climb, and stamina does not fall; climbing down for 2 s lengthens it by the same.
// p1 then draws the rifle on the rope: climbing up for 2 s is a hand climb, no faster than agh_speedUp plus 15%, and never the
// motor's pose.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 rides the motor up and down, tired", {
    (["p1", _scene, 8] call (bk_gun get "catch")) params ["_a"];
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the face's foot", 10] call skd_fnc_waitUntil;
    private _on = ["p1", { _this call ((call skd_lib_backend_swing) get "getOn") }, [_p1, _a], 20] call skd_fnc_on;
    [_on, "==", true, "p1 gets on the gun's rope"] call skd_fnc_expect;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" }, "the gun is in hand on the rope", 10, [_p1]] call skd_fnc_waitUntil;
    private _ride = {
        params ["_input", ["_stamina", 3]];
        ["p1", {
            params ["_u", "_input", "_stamina"];
            _u setStamina _stamina;
            private _s0 = getStamina _u;
            private _l0 = agh_climb_hold get "len";
            [_u, _input] call agh_fnc_setClimbInput;
            private _t0 = diag_tickTime;
            private _anims = [];
            waitUntil { _anims pushBackUnique (toLowerANSI animationState _u); diag_tickTime - _t0 >= 2 || { isNil "agh_climb_hold" } };
            if (isNil "agh_climb_hold") exitWith { [0, 0, 0, 0, []] };
            private _l1 = agh_climb_hold get "len";
            private _t1 = diag_tickTime;
            [_u, "none"] call agh_fnc_setClimbInput;
            private _rate = abs (_l1 - _l0) / (_t1 - _t0);
            private _s1 = getStamina _u;
            // Where the body is drawn once the climber stops, for 2 s (M17-011).
            private _z0 = ((getPosASLVisual _u) select 2);
            private _zs = [];
            waitUntil { _zs pushBack (((getPosASLVisual _u) select 2) - _z0); diag_tickTime - _t1 >= 2 || { isNil "agh_climb_hold" } };
            [_rate, _s0, _s1, agh_speedMotor, _anims select { _x find "agh_rope" == 0 }, agh_speedUp, [selectMax _zs, selectMin _zs]]
        }, [_p1, _input, _stamina], 20] call skd_fnc_on
    };
    private _up = ["up"] call _ride;
    ["up: rate, stamina before, after, the motor speed", _up] call skd_fnc_evidence;
    [abs ((_up select 0) - (_up select 3)) / (_up select 3), "<", 0.15, "the motor takes p1 up at the motor speed, tired"] call skd_fnc_expect;
    [_up select 2, ">=", (_up select 1) - 0.01, "stamina does not fall"] call skd_fnc_expect;
    [((_up select 6) select 0) - ((_up select 6) select 1), "<=", 0.05, "stopped after the motor, the climber holds within 5 cm (M17-011)"] call skd_fnc_expect;
    [("agh_rope_motor" in (_up select 4)) && { ((_up select 4) findIf { _x find "agh_rope_up" == 0 }) < 0 }, "==", true, "the motor takes p1 up in its own pose, no hand climb (GUN-07)"] call skd_fnc_expect;
    // Higher up first, so 2 s down does not reach the ground.
    ["up"] call _ride;
    private _down = ["down"] call _ride;
    ["down: rate, stamina before, after, the motor speed", _down] call skd_fnc_evidence;
    [abs ((_down select 0) - (_down select 3)) / (_down select 3), "<", 0.15, "the motor takes p1 down at the motor speed"] call skd_fnc_expect;
    [("agh_rope_motor" in (_down select 4)) && { ((_down select 4) findIf { _x find "agh_rope_down" == 0 }) < 0 }, "==", true, "the motor takes p1 down in its own pose"] call skd_fnc_expect;
    ["p1", { (_this select 0) selectWeapon primaryWeapon (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", { currentWeapon (_this select 0) isEqualTo primaryWeapon (_this select 0) && { (_this select 0) getVariable ["agh_climbState", ""] isEqualTo "HOLDING" } && { toLowerANSI animationState (_this select 0) isEqualTo "agh_rope_rfl" } }, "p1 holds the rifle on the rope", 15, [_p1]] call skd_fnc_waitUntil;
    private _hand = ["up", 60] call _ride;
    ["up with the rifle: rate, stamina before, after, the motor speed, the animations, the hand climb speed", _hand] call skd_fnc_evidence;
    [_hand select 0, "<=", (_hand select 5) * 1.15, "with the rifle drawn p1 climbs no faster than the hand climb, its load and stamina taken (CLB-04)"] call skd_fnc_expect;
    [(_hand select 4) findIf { _x isEqualTo "agh_rope_motor" }, "<", 0, "with the rifle drawn the motor's pose is gone"] call skd_fnc_expect;
    [(_hand select 4) findIf { _x find "agh_rope_up" == 0 }, ">=", 0, "with the rifle drawn p1 climbs hand over hand"] call skd_fnc_expect;
}] call skd_fnc_step;
