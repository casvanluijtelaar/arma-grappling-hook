// @check SPK-08 On a dedicated server the swing reaches the server and the headless client smoothly, and the climber draws the server's rope
// @tags backend backend-m02 SPK-08 MP-06 MP-01 CLB-14
// @setups dedicated-hc-cba
// @timeout 400

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's watcher on the server and the headless client; a second player who watches is DEF-07's
// (plan/deferred/07-multi-player-setups-on-another-machine.md). p1 climbs on a dedicated server and
// pushes off straight and to the side, and walks the wall. On the server and the headless client, which see
// p1 only through the engine's sync, p1's drawn position (getPosASLVisual) is read every frame: from one frame
// to the next it changes by no more than 0.1 m more or less than it changed the frame before, over more than
// 100 frames of each swing (MP-06). p1 reads its own drawn rope ten times a second and the server its rope,
// each with the server's clock: every point p1 draws lies within 1 m of the server's rope at the nearest
// reading in time, the bar of MP-01. The server sees p1 a moment late, so at a push off's speed the two lie
// 0.25 to 0.53 m apart, at the spike's half of the bar (docs/milestones/m02.md, SPK-08). A second client's
// and a late joiner's view wait on DEF-07.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from below and climbs to 10 m above the hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

// The bar is a change of a frame's step, so it scales with the watcher's frame time: a push off starts at
// 3 m/s from rest, a step of 0.12 m in a frame at 25 frames a second. A watcher still loading after its start
// runs at about that; the swing is watched once it runs above 35.
private _watchStart = {
    {
        [_x, { diag_fps > 35 }, format ["%1 runs above 35 frames a second", _x], 60] call skd_fnc_waitUntil;
    } forEach ["server", "hc1"];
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
        bk_srvRopeEh = [{ bk_srvRope pushBack [serverTime, [bk_srvRopeA, [bk_srvRopeA] call agh_fnc_ropeHands] call agh_fnc_ropePose, [getPosASLVisual (bk_srvRopeA getVariable ["agh_holder", objNull]), [bk_srvRopeA] call agh_fnc_ropeHands]] }, 0.1] call CBA_fnc_addPerFrameHandler;
        true
    }, [_a]] call skd_fnc_on;
    ["p1", {
        params ["_a"];
        bk_cliRope = [];
        bk_cliRopeA = _a;
        bk_cliRopeEh = [{ bk_cliRope pushBack [serverTime, +(bk_cliRopeA getVariable ["agh_ropeDrawn", []]), [getPosASLVisual player, [bk_cliRopeA] call agh_fnc_ropeHands]] }, 0.1] call CBA_fnc_addPerFrameHandler;
        true
    }, [_a]] call skd_fnc_on;
};
private _watchStop = {
    params ["_name"];
    private _jumps = [];
    {
        private _r = [_x, {
            removeMissionEventHandler ["EachFrame", bk_watchEh];
            // A frame that draws the climber where the frame before did is a frame the engine did not move them in:
            // a watcher that draws more frames a second than the engine steps a remote unit draws every other frame
            // still, and the step after it doubled. The steps are taken between the places the watcher draws.
            private _seen = [];
            { if (_seen isEqualTo [] || { (_x distance (_seen select -1)) > 0.0001 }) then { _seen pushBack _x } } forEach bk_watch;
            private _worst = 0;
            private _big = [];
            for "_i" from 2 to (count _seen - 1) do {
                private _d1 = (_seen select (_i - 1)) vectorDiff (_seen select (_i - 2));
                private _d2 = (_seen select _i) vectorDiff (_seen select (_i - 1));
                private _j = vectorMagnitude (_d2 vectorDiff _d1);
                _worst = _worst max _j;
                if (_j > 0.05 && { count _big < 12 }) then {
                    _big pushBack ([_i, vectorMagnitude _d1, vectorMagnitude _d2, _j] apply { round (_x * 1000) / 1000 });
                };
            };
            [count bk_watch, round (_worst * 1000) / 1000, _big]
        }] call skd_fnc_on;
        _jumps pushBack [_x, _r];
        [format ["%1: frames, worst change of a frame's step, on %2", _name, _x], _r] call skd_fnc_evidence;
        [_r select 0, ">", 100, format ["%1 read more than 100 frames", _x]] call skd_fnc_expect;
        [_r select 1, "<=", 0.1, format ["on %1 the climber's drawn position never jumps by more than 0.1 m", _x]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
    private _srv = ["server", { [bk_srvRopeEh] call CBA_fnc_removePerFrameHandler; bk_srvRope }] call skd_fnc_on;
    private _cli = ["p1", { [bk_cliRopeEh] call CBA_fnc_removePerFrameHandler; bk_cliRope }] call skd_fnc_on;
    private _apart = 0;
    private _worstAt = [];
    private _n = 0;
    {
        _x params ["_t", "_pts", "_me"];
        if (_pts isNotEqualTo []) then {
            private _best = -1;
            private _bt = 1e9;
            { if (abs ((_x select 0) - _t) < _bt) then { _bt = abs ((_x select 0) - _t); _best = _forEachIndex } } forEach _srv;
            if (_best >= 0 && { _bt <= 0.1 }) then {
                private _ap = [_pts, (_srv select _best) select 1] call (bk_rope get "apart");
                if (_ap > _apart) then { _worstAt = [_me, (_srv select _best) select 2] };
                _apart = _apart max _ap;
                _n = _n + 1;
            };
        };
    } forEach _cli;
    [format ["%1: readings of p1's rope matched in time, furthest apart from the server's", _name], [_n, round (_apart * 100) / 100]] call skd_fnc_evidence;
    [format ["%1: at the furthest apart: p1 and its hip as p1 sees them, as the server sees them", _name], _worstAt] call skd_fnc_evidence;
    [_n, ">", 20, "p1's rope was read against the server's more than 20 times"] call skd_fnc_expect;
    [_apart, "<=", 1, "every point p1 draws lies within 1 m of the server's rope (MP-01)"] call skd_fnc_expect;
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
