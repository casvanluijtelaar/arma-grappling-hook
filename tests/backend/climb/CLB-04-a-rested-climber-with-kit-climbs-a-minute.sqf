// @check CLB-04 A rested climber drains a second of sprint each second of climbing up, so a rested climb lasts as long as a rested sprint, with and without the G7 kit, and a drain setting of 0 drains nothing
// @tags backend backend-m05 backend-climb CLB-04 US-012 US-022
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Without ACE, on the long rope down the stack of seven containers (docs/testing.md). p1 is rested the game's
// way, setFatigue 0, which gives it the most stamina the game lets it have with its load, and climbs up for
// 10 s from low on the rope, first with nothing, then with the kit of M05's G7 check (an MX, a P07 and a
// backpack). The stamina used is 10 s times agh_staminaDrain, the game's fatigue reads 1 less the stamina over
// that most, and how far a rested climb reaches, its stamina over the drain times its climb speed, is the
// evidence of M05's G7 stamina result. With agh_staminaDrain 0, climbing up drains nothing and never runs out.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

// [unit] call bk_climb10, on p1: rests the unit the game's way and climbs up 10 s. Returns the evidence.
["p1", { bk_climb10 = {
    params ["_u"];
    private _s = call skd_lib_backend_swing;
    [_u, 12] call (_s get "toLen");
    [1] call (_s get "waitGame");
    _u setFatigue 0;
    private _s0 = getStamina _u;
    agh_climb_hold set ["stamina", _s0];
    private _l0 = agh_climb_hold get "len";
    private _t0 = time;
    [_u, "up"] call agh_fnc_setClimbInput;
    [10] call (_s get "waitGame");
    [_u, "none"] call agh_fnc_setClimbInput;
    private _dt = time - _t0;
    private _s1 = getStamina _u;
    private _used = _s0 - _s1;
    private _speed = (_l0 - (agh_climb_hold get "len")) / _dt;
    private _reach = (_s0 / ((_used / _dt) max 0.001)) * _speed;
    [load _u call (_s get "r3"), _s0 call (_s get "r"), _used call (_s get "r"), _dt call (_s get "r"), (getFatigue _u) call (_s get "r3"), (1 - _s1 / _s0) call (_s get "r3"), _speed call (_s get "r3"), _reach call (_s get "r")]
}; true }] call skd_fnc_on;
private _label = "load, rested stamina, stamina used, seconds climbed, fatigue after, 1 - stamina over rested, climb speed m/s, metres a rested climb reaches";

["p1, rested with nothing, climbs up 10 s: a second of sprint each second, a minute and 36 m rested", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        removeAllWeapons _u;
        removeBackpack _u;
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1] };
        [_u] call bk_climb10
    }, [_p1, _a], 120] call skd_fnc_on;
    [_label, _r] call skd_fnc_evidence;
    _r params ["_load", "_s0", "_used", "_dt", "_f", "_share", "_speed", "_reach"];
    [_used, "~=", [_dt * agh_staminaDrain, 1], "each second of climbing up drains agh_staminaDrain seconds of sprint"] call skd_fnc_expect;
    [_f, "~=", [_share, 0.03], "the game's fatigue is the share of the rested stamina used, so nothing else drains it"] call skd_fnc_expect;
    [_reach, "~=", [_s0 / agh_staminaDrain * _speed, 1], "a rested climb reaches its stamina's seconds at the climb speed"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1, rested with the G7 kit, climbs up 10 s: a second of sprint each second, from the less stamina the game gives the load", {
    private _r = ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_weapons get "kit");
        [_u] call bk_climb10
    }, [_p1], 120] call skd_fnc_on;
    [_label, _r] call skd_fnc_evidence;
    _r params ["_load", "_s0", "_used", "_dt", "_f", "_share", "_speed", "_reach"];
    [_used, "~=", [_dt * agh_staminaDrain, 1], "each second of climbing up drains agh_staminaDrain seconds of sprint"] call skd_fnc_expect;
    [_f, "~=", [_share, 0.03], "the game's fatigue is the share of the rested stamina used, so nothing else drains it"] call skd_fnc_expect;
}] call skd_fnc_step;

["with agh_staminaDrain 0, climbing up drains nothing and never runs out", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _was = agh_staminaDrain;
        agh_staminaDrain = 0;
        _u setStamina 1;
        agh_climb_hold set ["stamina", 1];
        private _s0 = getStamina _u;
        [_u, "up"] call agh_fnc_setClimbInput;
        [3] call (_s get "waitGame");
        private _out = [agh_climb_hold get "input", agh_climb_hold get "tired", (getStamina _u) - _s0];
        [_u, "none"] call agh_fnc_setClimbInput;
        agh_staminaDrain = _was;
        _out
    }, [_p1], 60] call skd_fnc_on;
    ["climb up's input after 3 s, tired, stamina gained", _r] call skd_fnc_evidence;
    [[_r select 0, _r select 1], "==", ["up", false], "p1 still climbs and is never out of stamina"] call skd_fnc_expect;
    [_r select 2, ">=", -0.05, "climbing drains nothing"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
