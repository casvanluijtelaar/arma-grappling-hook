// @check CLB-04 The game's own stamina, through the rope states' values: climbing up, climbing down, walking the wall and a push off drain at half the sprint rate, holding recovers as standing, sliding keeps it, and a rested climb with the G7 kit is measured
// @tags backend backend-m05 backend-climb CLB-04 CLB-11 CLB-12 US-012 US-022
// @setups sp-cba
// @timeout 420

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Without ACE, on the long rope down the stack of seven containers (docs/testing.md). The mod drains and gives
// back no stamina of its own: the game does, by the stamina value of the rope state the climber is in
// (addons/anims). Each climb state's rate is measured as the change of getStamina over game time while p1 is
// in it: climbing up, climbing down and walking the wall drain half a second of sprint each second (the
// vanilla sprint drains 1), holding on recovers about as standing still does (1.09 a second on the ground,
// research/05-engine-player-on-rope.md, section 6), sliding keeps it, and a push off drains at the climbing
// rate while it lasts. Then p1, rested the game's way with the kit of M05's G7 check (an MX, a P07 and a
// backpack), climbs up from the foot of the rope at the default speed until it runs out of stamina or reaches
// the top: how far a rested climb goes, measured, or measured to the top and carried on at the measured
// rates, is the evidence M05's G7 stamina result records.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

// [unit, seconds] call bk_rate, on p1: after 0.3 s for the state to settle, the change of stamina a second of
// game time over the seconds, and the climb state and animation state at the end.
["p1", { bk_rate = {
    params ["_u", "_secs"];
    private _s = call skd_lib_backend_swing;
    [0.3] call (_s get "waitGame");
    private _s0 = getStamina _u;
    private _t0 = time;
    [_secs] call (_s get "waitGame");
    private _rate = ((getStamina _u) - _s0) / ((time - _t0) max 0.01);
    [_rate call (_s get "r"), _u getVariable ["agh_climbState", ""], animationState _u]
}; true }] call skd_fnc_on;

["p1 gets on at the foot; sliding keeps stamina, holding recovers it, climbing up and down drain half a second of sprint each second", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1] };
        [_u, 8] call (_s get "toLen");
        _u setFatigue 0;
        _u setStamina 20;
        [_u, "slide"] call agh_fnc_setClimbInput;
        private _slide = [_u, 1.2] call bk_rate;
        [_u, "none"] call agh_fnc_setClimbInput;
        private _hold = [_u, 3] call bk_rate;
        _u setStamina 20;
        [_u, "up"] call agh_fnc_setClimbInput;
        private _up = [_u, 3] call bk_rate;
        [_u, "down"] call agh_fnc_setClimbInput;
        private _down = [_u, 3] call bk_rate;
        [_u, "none"] call agh_fnc_setClimbInput;
        [_slide, _hold, _up, _down, load _u call (_s get "r3")]
    }, [_p1, _a], 120] call skd_fnc_on;
    ["[stamina a second, climb state, animation] sliding, holding, climbing up, climbing down; load", _r] call skd_fnc_evidence;
    _r params ["_slide", "_hold", "_up", "_down"];
    [[_slide select 1, _hold select 1, _up select 1, _down select 1], "==", ["SLIDING", "HOLDING", "CLIMBING_UP", "CLIMBING_DOWN"], "p1 is in each climb state as measured"] call skd_fnc_expect;
    [_slide select 0, "~=", [0, 0.05], "sliding neither drains nor recovers stamina"] call skd_fnc_expect;
    [_hold select 0, "~=", [1.05, 0.15], "holding on recovers stamina as standing still does"] call skd_fnc_expect;
    [_up select 0, "~=", [-0.5, 0.06], "climbing up drains half a second of sprint each second"] call skd_fnc_expect;
    [_down select 0, "~=", [-0.5, 0.06], "climbing down drains half a second of sprint each second"] call skd_fnc_expect;
}] call skd_fnc_step;

["at the face, walking the wall drains as climbing up, and a push off drains at that rate while it lasts", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, 6] call (_s get "toLen");
        _u setStamina 20;
        [_u, "right"] call agh_fnc_setSideInput;
        private _side = [_u, 2] call bk_rate;
        [_u, "none"] call agh_fnc_setSideInput;
        [_u, 6] call (_s get "toLen");
        _u setStamina 20;
        private _s0 = getStamina _u;
        private _t0 = time;
        [_u] call agh_fnc_pushOff;
        private _pushed = agh_climb_hold get "pushing";
        private _t = diag_tickTime;
        waitUntil { !(agh_climb_hold get "pushing") || { diag_tickTime - _t > 15 } };
        private _dt = time - _t0;
        private _used = _s0 - getStamina _u;
        [_side, _pushed, _dt call (_s get "r"), _used call (_s get "r"), (_used / (_dt max 0.01)) call (_s get "r")]
    }, [_p1], 90] call skd_fnc_on;
    ["walking the wall [stamina a second, climb state, animation]; pushed, seconds of the push off, stamina it used, a second", _r] call skd_fnc_evidence;
    _r params ["_side", "_pushed", "_dt", "_used", "_perSec"];
    [_side select 1, "==", "MOVING_SIDEWAYS", "p1 walks the wall"] call skd_fnc_expect;
    [_side select 0, "~=", [-0.5, 0.08], "walking the wall drains half a second of sprint each second"] call skd_fnc_expect;
    [_pushed, "==", true, "p1 pushes off"] call skd_fnc_expect;
    [_perSec, "~=", [0.5, 0.12], "a push off drains about half a second of sprint each second it lasts"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1, rested with the G7 kit, climbs up from the foot at the default speed: how far a rested climb goes", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u] call (call skd_lib_backend_weapons get "kit");
        // 1 m above the lowest the hands reach, where climbing down would put p1 on the ground.
        [_u, (agh_climb_hold get "lenMax") - 1] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [-1] };
        _u setFatigue 0;
        [0.5] call (_s get "waitGame");
        private _s0 = getStamina _u;
        private _l0 = agh_climb_hold get "len";
        private _t0 = time;
        [_u, "up"] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "tired" } || { (agh_climb_hold get "state") isEqualTo "AT_TOP" } || { diag_tickTime - _t > 150 } };
        if (isNil "agh_climb_hold") exitWith { [-1] };
        private _dt = time - _t0;
        private _s1 = getStamina _u;
        private _end = agh_climb_hold get "state";
        private _tired = agh_climb_hold get "tired";
        private _input = agh_climb_hold get "input";
        [_u, "none"] call agh_fnc_setClimbInput;
        private _climbed = _l0 - (agh_climb_hold get "len");
        private _rate = (_s0 - _s1) / (_dt max 0.01);
        private _speed = _climbed / (_dt max 0.01);
        private _reach = [_climbed + _s1 / (_rate max 0.001) * _speed, _climbed] select _tired;
        [load _u call (_s get "r3"), _s0 call (_s get "r"), _dt call (_s get "r"), _climbed call (_s get "r"), _s1 call (_s get "r"), _end, _tired, _input,
            _rate call (_s get "r3"), _speed call (_s get "r3"), _reach call (_s get "r"), (_s0 / 0.5 * _speed) call (_s get "r")]
    }, [_p1], 200] call skd_fnc_on;
    ["load, rested stamina, seconds climbed, metres climbed, stamina left, state at the end, out of stamina, climb up's input then, stamina a second, climb speed m/s, metres a rested climb reaches, rested stamina over half a sprint at that speed", _r] call skd_fnc_evidence;
    _r params ["_load", "_s0", "_dt", "_climbed", "_s1", "_end", "_tired", "_input", "_rate", "_speed", "_reach", "_want"];
    [_rate, "~=", [0.5, 0.05], "a rested climb drains half a second of sprint each second"] call skd_fnc_expect;
    [_reach, "~=", [_want, 1], "a rested climb reaches its stamina's seconds at half the sprint rate, at the climb speed"] call skd_fnc_expect;
    if (_tired) then { [_input, "==", "none", "running out ends the climb up"] call skd_fnc_expect };
}] call skd_fnc_step;

["p1 climbs down, lets go and retrieves the rope", {
    ["p1", { [_this select 0, 16] call (call skd_lib_backend_swing get "toLen"); true }, [_p1], 60] call skd_fnc_on;
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
