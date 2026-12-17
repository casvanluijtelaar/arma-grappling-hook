// @check CLB-01 The climbing animation plays at the pace of the climb, at the default speed and tuned slower or faster
// @tags backend backend-m05 backend-anims CLB-01 CLB-03
// @setups sp-cba sp-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-01 (docs/animations.md, "The pace of the climb"). p1, carrying nothing, gets on the long rope from
// the foot and climbs up and down for 1.5 s each at climb speeds of 0.15, 0.3, the default and 1.2 m/s. In
// each it plays a pace of the climbing state of that way, and the state's loops a second times the 0.6 m of
// rope a loop takes lie within a quarter of the speed it climbs at, so its feet keep their place on the wall. At the default speed, 0.6 m/s, unloaded, that is the state of one loop a second.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 climbs up and down at four speeds, each in the climbing state of its pace", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        // Nothing carried, so the climb runs at the speed set (CLB-04); the reset gives p1 its kit back.
        removeAllWeapons _u;
        removeBackpack _u;
        removeVest _u;
        removeHeadgear _u;
        private _t = diag_tickTime;
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 14] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        private _up = agh_speedUp;
        private _down = agh_speedDown;
        private _out = [];
        {
            private _speed = _x;
            {
                agh_speedUp = _speed;
                agh_speedDown = _speed;
                [_u, _x] call agh_fnc_setClimbInput;
                _t = diag_tickTime;
                waitUntil { diag_tickTime - _t > 1.5 };
                private _state = animationState _u;
                private _rate = abs (agh_climb_hold getOrDefault ["lenRate", 0]);
                // A walk's animation is 33.25 loops long (docs/animations.md).
                private _loops = 33.25 * getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _state >> "speed");
                _out pushBack [_x, _speed, _state, round (_rate * 1000) / 1000, _loops];
                [_u, "none"] call agh_fnc_setClimbInput;
                _t = diag_tickTime;
                waitUntil { diag_tickTime - _t > 0.3 };
            } forEach ["up", "down"];
        } forEach [0.15, 0.3, _up, 1.2];
        agh_speedUp = _up;
        agh_speedDown = _down;
        [_u, "none"] call agh_fnc_setClimbInput;
        [_up, _out]
    }, [_p1, _a], 90] call skd_fnc_on;
    ["default climb-up speed; each climb: way, speed set, state, climb m/s, state's loops a second", _r] call skd_fnc_evidence;
    [_r isEqualType [], "==", true, "p1 got on"] call skd_fnc_expect;
    _r params ["_default", "_out"];
    {
        _x params ["_way", "_speed", "_state", "_rate", "_loops"];
        private _move = "agh_rope_" + _way + "_";
        [_state select [0, count _move], "==", _move, format ["climbing %1 at %2 m/s p1 is in a climbing state of that way", _way, _speed]] call skd_fnc_expect;
        [_loops * 0.6, ">=", _rate * 0.75, format ["climbing %1 at %2 m/s the steps keep up with the climb", _way, _speed]] call skd_fnc_expect;
        [_loops * 0.6, "<=", _rate * 1.25, format ["climbing %1 at %2 m/s the steps go no faster than the climb", _way, _speed]] call skd_fnc_expect;
        if (_way isEqualTo "up" && { _speed == _default }) then {
            [_state, "==", "agh_rope_up_100", "at the default climb-up speed p1 climbs a loop a second"] call skd_fnc_expect;
        };
    } forEach _out;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", {
        params ["_u"];
        [_u] call agh_fnc_letGo;
        [_u] call (call skd_lib_backend_rope get "stopKeepAlive");
        [_u] call (call skd_lib_backend_rope get "heal");
        // Room in the inventory for the hook the retrieve gives back.
        _u addBackpack "B_AssaultPack_rgr";
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
