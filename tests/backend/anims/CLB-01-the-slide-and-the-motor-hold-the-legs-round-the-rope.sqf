// @check CLB-01 GUN-07 Sliding and riding the grapple gun's motor, the climber holds the legs round the rope below the hip, in a pose of their own, off the face; holding still, the feet are back on the wall
// @tags backend backend-m17 backend-anims CLB-01 GUN-07 US-003 US-076
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-01 and GUN-07 (research/15-real-rope-positions.md, docs/animations.md), the user's look at US-076 of 2026-12-21:
// "the animation for sliding down, or going up with the gun, should probably be something with you legs around or near
// the rope". p1 gets on the long rope A from the face's foot, the gun in hand, rides the motor up for 5 s and then
// holds still; then draws the rifle and slides 1 s, each measured from 0.4 s in. While riding the motor, p1 plays agh_rope_motor, and while
// sliding agh_rope_slide_rfl; in both the body is not drawn out from the rope (drawOut 0) and the balls of both feet are
// within 0.45 m across the ground of the rope below the hip, and more than 0.2 m off the face. Holding still in between,
// the feet are back within 0.15 m of the face.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the face's foot with the gun in hand", {
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the face's foot", 10] call skd_fnc_waitUntil;
    private _on = ["p1", { _this call ((call skd_lib_backend_swing) get "getOn") }, [_p1, _a], 20] call skd_fnc_on;
    [_on, "==", true, "p1 gets on the rope"] call skd_fnc_expect;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" }, "the gun is in hand on the rope", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

// [input, seconds] on p1: moves for that long and measures, from 0.4 s in, the states played, the largest
// drawOut, the farthest ball of a foot from the rope below the hip across the ground, and the nearest one to the face.
private _move = {
    params ["_input", "_secs"];
    ["p1", {
        params ["_u", "_input", "_secs"];
        private _k = call skd_lib_backend_weapons;
        _u setStamina 60;
        [_u, _input] call agh_fnc_setClimbInput;
        private _t0 = diag_tickTime;
        private _anims = [];
        private _draw = 0;
        private _fromRope = 0;
        private _offFace = 9;
        waitUntil {
            if (diag_tickTime - _t0 > 0.4 && { !isNil "agh_climb_hold" }) then {
                _anims pushBackUnique (toLowerANSI animationState _u);
                _draw = _draw max (agh_climb_hold getOrDefault ["drawOut", 0]);
                private _hang = agh_climb_hold get "hang";
                {
                    _fromRope = _fromRope max ((_u modelToWorldVisualWorld (_u selectionPosition _x)) distance2D _hang);
                } forEach ["lefttoebase", "righttoebase"];
                _offFace = _offFace min (selectMin ([_u] call (_k get "feetOff")));
            };
            diag_tickTime - _t0 >= _secs || { isNil "agh_climb_hold" }
        };
        [_u, "none"] call agh_fnc_setClimbInput;
        [_anims, round (_draw * 100) / 100, round (_fromRope * 100) / 100, round (_offFace * 100) / 100]
    }, [_p1, _input, _secs], 30] call skd_fnc_on
};

["riding the motor up, p1 holds the legs round the rope, off the face", {
    private _r = ["up", 5] call _move;
    ["states, the largest drawOut, the farthest foot from the rope, the nearest foot to the face", _r] call skd_fnc_evidence;
    [_r select 0, "==", ["agh_rope_motor"], "p1 rides the motor in its own pose"] call skd_fnc_expect;
    [_r select 1, "==", 0, "the body is not drawn out from the rope"] call skd_fnc_expect;
    [_r select 2, "<=", 0.45, "both feet are within 0.45 m of the rope below the hip"] call skd_fnc_expect;
    [_r select 3, ">", 0.2, "both feet are off the face"] call skd_fnc_expect;
}] call skd_fnc_step;

["holding still, the feet are back on the wall", {
    private _r = ["p1", {
        params ["_u"];
        private _k = call skd_lib_backend_weapons;
        private _t0 = diag_tickTime;
        waitUntil { diag_tickTime - _t0 > 2 };
        [toLowerANSI animationState _u, round ((agh_climb_hold getOrDefault ["drawOut", 0]) * 100) / 100, ([_u] call (_k get "feetOff")) apply { round (_x * 100) / 100 }]
    }, [_p1], 20] call skd_fnc_on;
    ["the state, drawOut, the feet from the face", _r] call skd_fnc_evidence;
    [selectMax (_r select 2), "<=", 0.15, "both feet are back within 0.15 m of the face"] call skd_fnc_expect;
}] call skd_fnc_step;

["sliding with the rifle, p1 holds the legs round the rope, off the face", {
    ["p1", { (_this select 0) selectWeapon primaryWeapon (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", { toLowerANSI animationState (_this select 0) isEqualTo "agh_rope_rfl" }, "p1 holds the rifle on the rope", 15, [_p1]] call skd_fnc_waitUntil;
    private _r = ["slide", 1] call _move;
    ["states, the largest drawOut, the farthest foot from the rope, the nearest foot to the face", _r] call skd_fnc_evidence;
    [_r select 0, "==", ["agh_rope_slide_rfl"], "p1 slides in the slide's pose"] call skd_fnc_expect;
    [_r select 1, "==", 0, "the body is not drawn out from the rope"] call skd_fnc_expect;
    [_r select 2, "<=", 0.45, "both feet are within 0.45 m of the rope below the hip"] call skd_fnc_expect;
    [_r select 3, ">", 0.2, "both feet are off the face"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
