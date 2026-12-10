// @check SPK-08 On a dedicated server the swing reaches the server and the headless client smoothly, and the climber draws the server's rope
// @tags backend backend-m02 SPK-08 MP-06 MP-01 CLB-14
// @setups dedicated-hc-cba
// @timeout 400

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's watcher, as far as this machine runs it: the setups with a second player wait on another machine
// (plan/deferred/07-multi-player-setups-on-another-machine.md, DEF-07). p1 climbs on a dedicated server and
// pushes off straight and to the side, and walks the wall. On the server and the headless client, which see
// p1 only through the engine's sync, p1's drawn position (getPosASLVisual) is read every frame: from one frame
// to the next it changes by no more than 0.1 m more or less than it changed the frame before, over more than
// 100 frames of each swing (MP-06). p1 reads its own drawn rope ten times a second and the server its rope,
// each with the server's clock: every point p1 draws lies within 0.5 m of the server's rope at the nearest
// reading in time, half the bar of MP-01. A second client's and a late joiner's view wait on DEF-07.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from below and climbs to 10 m above the hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

private _watchStart = {
    {
        [_x, {
            params ["_u"];
            bk_watch = [];
            bk_watchU = _u;
            bk_watchEh = addMissionEventHandler ["EachFrame", { bk_watch pushBack (getPosASLVisual bk_watchU) }];
            true
        }, [_p1]] call skd_fnc_on;
    } forEach ["server", "hc1"];
    ["server", {
        params ["_a"];
        bk_srvRope = [];
        bk_srvRopeA = _a;
        bk_srvRopeEh = [{ bk_srvRope pushBack [time, [bk_srvRopeA, [bk_srvRopeA] call agh_fnc_ropeHands] call agh_fnc_ropePose] }, 0.1] call CBA_fnc_addPerFrameHandler;
        true
    }, [_a]] call skd_fnc_on;
    ["p1", {
        params ["_a"];
        bk_cliRope = [];
        bk_cliRopeA = _a;
        bk_cliRopeEh = [{ bk_cliRope pushBack [serverTime, +(bk_cliRopeA getVariable ["agh_ropeDrawn", []])] }, 0.1] call CBA_fnc_addPerFrameHandler;
        true
    }, [_a]] call skd_fnc_on;
};
private _watchStop = {
    params ["_name"];
    private _jumps = [];
    {
        private _r = [_x, {
            removeMissionEventHandler ["EachFrame", bk_watchEh];
            private _worst = 0;
            for "_i" from 2 to (count bk_watch - 1) do {
                private _d1 = (bk_watch select (_i - 1)) vectorDiff (bk_watch select (_i - 2));
                private _d2 = (bk_watch select _i) vectorDiff (bk_watch select (_i - 1));
                _worst = _worst max (vectorMagnitude (_d2 vectorDiff _d1));
            };
            [count bk_watch, round (_worst * 1000) / 1000]
        }] call skd_fnc_on;
        _jumps pushBack [_x, _r];
        [format ["%1: frames, worst change of a frame's step, on %2", _name, _x], _r] call skd_fnc_evidence;
        [_r select 0, ">", 100, format ["%1 read more than 100 frames", _x]] call skd_fnc_expect;
        [_r select 1, "<=", 0.1, format ["on %1 the climber's drawn position never jumps by more than 0.1 m", _x]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
    private _srv = ["server", { [bk_srvRopeEh] call CBA_fnc_removePerFrameHandler; bk_srvRope }] call skd_fnc_on;
    private _cli = ["p1", { [bk_cliRopeEh] call CBA_fnc_removePerFrameHandler; bk_cliRope }] call skd_fnc_on;
    private _apart = 0;
    private _n = 0;
    {
        _x params ["_t", "_pts"];
        if (_pts isNotEqualTo []) then {
            private _best = -1;
            private _bt = 1e9;
            { if (abs ((_x select 0) - _t) < _bt) then { _bt = abs ((_x select 0) - _t); _best = _forEachIndex } } forEach _srv;
            if (_best >= 0 && { _bt <= 0.1 }) then {
                _apart = _apart max ([_pts, (_srv select _best) select 1] call (bk_rope get "apart"));
                _n = _n + 1;
            };
        };
    } forEach _cli;
    [format ["%1: readings of p1's rope matched in time, furthest apart from the server's", _name], [_n, round (_apart * 100) / 100]] call skd_fnc_evidence;
    [_n, ">", 20, "p1's rope was read against the server's more than 20 times"] call skd_fnc_expect;
    [_apart, "<=", 0.5, "every point p1 draws lies within 0.5 m of the server's rope"] call skd_fnc_expect;
};

{
    _x params ["_name", "_code"];
    [_name, {
        call _watchStart;
        ["p1", _code, [_p1], 60] call skd_fnc_on;
        [_name] call _watchStop;
    }] call skd_fnc_step;
} forEach [
    ["a push off straight out", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u] call agh_fnc_pushOff;
        [6] call (_s get "waitGame");
    }],
    ["a push off to the right", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, "right"] call agh_fnc_setSideInput;
        [_u] call agh_fnc_pushOff;
        [_u, "none"] call agh_fnc_setSideInput;
        [6] call (_s get "waitGame");
    }],
    ["walking the wall left and swinging back", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, "left"] call agh_fnc_setSideInput;
        [4] call (_s get "waitGame");
        [_u, "none"] call agh_fnc_setSideInput;
        [4] call (_s get "waitGame");
    }]
];

["p1 slides to the ground and retrieves the rope from the top", {
    ["p1", { [_this select 0, "slide"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 reaches the ground", 20, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
