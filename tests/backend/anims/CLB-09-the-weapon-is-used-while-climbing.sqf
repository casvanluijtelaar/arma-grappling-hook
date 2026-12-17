// @check CLB-09 Climbing, sliding and walking the wall, the rifle or the sidearm stays in the climber's hand and fires, and a switch plays on the move
// @tags backend backend-m05 backend-anims CLB-09 CLB-03 US-008
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-09 and US-008 (docs/animations.md). Both hands are free of the rope. p1 hangs on the long rope, first with
// the MX in hand, then with the P07, and climbs up, climbs down, slides and walks the wall left in turn. In each
// move the trigger is pulled and the weapon fires; the MX in hand stays within 0.3 m of the right hand, and slung
// while the P07 is in hand it stays within 0.6 m of the chest, so it never floats off the body. Climbing, p1 takes
// the P07 for the MX: the game's switch plays and the climb goes on.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;

["p1 gets on with the MX in hand and hangs at rest with 8 m of rope above its hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 8] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        "on"
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "on", "p1 is on the rope with the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

// [unit, body point] call bk_moves, on p1: plays each move 2 s, pulling the trigger each half second. Returns, for
// each, the states seen, the greatest distance of the rifle's proxy from the body point and the rounds fired.
["p1", { bk_moves = {
    params ["_u", "_point"];
    private _s = call skd_lib_backend_swing;
    private _out = [];
    {
        _x params ["_input", "_len"];
        [_u, _len] call (_s get "toLen");
        private _w = currentWeapon _u;
        if ((_u ammo _w) < 10) then { _u setAmmo [_w, 1e6] };
        private _before = _u ammo _w;
        if (_input isEqualTo "left") then { [_u, _input] call agh_fnc_setSideInput } else { [_u, _input] call agh_fnc_setClimbInput };
        private _t = time;
        private _far = 0;
        private _seen = [];
        private _pull = time;
        waitUntil {
            private _st = animationState _u;
            if !(_st in _seen) then { _seen pushBack _st };
            if (time - _pull > 0.5) then { _pull = time; _u forceWeaponFire [_w, currentWeaponMode _u] };
            _far = _far max ((_u selectionPosition "proxy:\a3\characters_f\proxies\weapon.001") distance (_u selectionPosition _point));
            time - _t > 2
        };
        private _fired = _before - (_u ammo _w);
        [_u, "none"] call agh_fnc_setClimbInput;
        [_u, "none"] call agh_fnc_setSideInput;
        _out pushBack [_input, _seen, _far call (_s get "r"), _fired];
    } forEach [["up", 12], ["down", 8], ["slide", 8], ["left", 10]];
    _out
}; true }] call skd_fnc_on;

["with the MX in hand, it stays in hand and fires in every move", {
    private _r = ["p1", { [_this select 0, "righthand"] call bk_moves }, [_p1], 60] call skd_fnc_on;
    ["move, states, greatest metres of the MX from the right hand, rounds fired", _r] call skd_fnc_evidence;
    {
        [_x select 2, "<=", 0.3, format ["%1: the MX stays in hand", _x select 0]] call skd_fnc_expect;
        [_x select 3, ">", 0, format ["%1: the MX fires", _x select 0]] call skd_fnc_expect;
    } forEach _r;
}] call skd_fnc_step;

["climbing, p1 switches to the P07 and climbs on", {
    private _r = ["p1", {
        params ["_u", "_w"];
        private _s = call skd_lib_backend_swing;
        [_u, 12] call (_s get "toLen");
        private _from = agh_climb_hold get "len";
        [_u, "up"] call agh_fnc_setClimbInput;
        [0.5] call (_s get "waitGame");
        _u selectWeapon _w;
        private _seen = [];
        private _t = time;
        waitUntil {
            private _st = animationState _u;
            if !(_st in _seen) then { _seen pushBack _st };
            [_u, "agh_rope_up_pst"] call (call skd_lib_backend_weapons get "climbing") || { time - _t > 6 }
        };
        private _took = time - _t;
        [_u, "none"] call agh_fnc_setClimbInput;
        [_seen, currentWeapon _u, _took call (_s get "r"), (_from - (agh_climb_hold get "len")) call (_s get "r")]
    }, [_p1, _kit select 1], 60] call skd_fnc_on;
    ["states seen, weapon in hand, seconds to climb with the P07, metres climbed", _r] call skd_fnc_evidence;
    _r params ["_seen", "_w", "_took", "_up"];
    [_w, "==", _kit select 1, "the P07 is in hand"] call skd_fnc_expect;
    [_took, "<", 5, "p1 climbs with the P07 in hand"] call skd_fnc_expect;
    [_seen findIf { (_x select [0, 9]) isNotEqualTo "agh_rope_" }, "==", -1, "p1 never left the mod's states"] call skd_fnc_expect;
    [_seen findIf { _x in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end"] }, ">=", 0, "the mod's switch state played"] call skd_fnc_expect;
    // Half a second before the switch and the switch itself, at 0.3 m/s with p1's load.
    [_up, ">", 0.2 * (0.5 + _took), "the climb went on through the switch"] call skd_fnc_expect;
}] call skd_fnc_step;

["with the P07 in hand, it fires in every move and the MX stays slung on the back", {
    private _r = ["p1", { [_this select 0, "spine3"] call bk_moves }, [_p1], 60] call skd_fnc_on;
    ["move, states, greatest metres of the MX from the chest, rounds fired", _r] call skd_fnc_evidence;
    {
        [_x select 2, "<=", 0.6, format ["%1: the MX stays on the back", _x select 0]] call skd_fnc_expect;
        [_x select 3, ">", 0, format ["%1: the P07 fires", _x select 0]] call skd_fnc_expect;
    } forEach _r;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
