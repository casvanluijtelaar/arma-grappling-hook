// @check SPK-08 The climber's swing on a straight face: push off, walk the wall, rest, let go, long frames and cost
// @tags backend backend-m02 SPK-08 CLB-14 CLB-11 CLB-12 CLB-02 PERF-02 US-074
// @setups sp-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08 (plan/implementation-plan.md, section 4) on the straight face of seven stacked containers, 18.5 m
// high (docs/testing.md): p1 gets on the long rope from below and, driven by agh_fnc_setClimbInput,
// agh_fnc_setSideInput, agh_fnc_pushOff and agh_fnc_letGo on its own machine, holds on, pushes off straight
// out with 10 m and 3 m above the hands and to each side, walks the wall and lets go of it, pushes off with
// slide held, takes one forced frame of 0.5 s mid-swing, and lets go mid-swing; the same push off is stepped
// at 20 and 60 frames a second; and the swing, its keep-out and the look for a top are costed. Every reading
// is kept as evidence; the pass is SPK-08's.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

private _pushStep = {
    params ["_name", "_len", "_side", "_want", "_wantBack"];
    [_name, {
        private _r = ["p1", {
            params ["_u", "_len", "_side"];
            private _s = call skd_lib_backend_swing;
            private _got = [_u, _len] call (_s get "toLen");
            [_u, true] call (_s get "record");
            if (_side isNotEqualTo "none") then { [_u, _side] call agh_fnc_setSideInput };
            [_u] call agh_fnc_pushOff;
            if (_side isNotEqualTo "none") then { [_u, "none"] call agh_fnc_setSideInput };
            [8] call (_s get "waitGame");
            private _log = call (_s get "stop");
            private _side2 = 0;
            private _right = [-((agh_climb_hold get "out") select 1), (agh_climb_hold get "out") select 0, 0];
            { _side2 = _side2 max abs (((_x select 2) vectorDiff ((_log select 0) select 2)) vectorDotProduct _right) } forEach _log;
            ([_log] call (_s get "pushOut")) + [_got, _side2 call (_s get "r"), count _log]
        }, [_p1, _len, _side], 120] call skd_fnc_on;
        _r params ["_out", "_back", "_stretch", "_body", "_away", "_got", "_sideways", "_frames"];
        [format ["push off %1 with %2 m above the hands", _side, _len], createHashMapFromArray [
            ["out", _out], ["back", _back], ["stretch", _stretch], ["body", _body], ["awayAfter", _away],
            ["len", _got], ["sideways", _sideways], ["frames", _frames]]] call skd_fnc_evidence;
        [_got, "~=", [_len, 0.1], "the climber hangs at the length"] call skd_fnc_expect;
        if (_want > 0) then {
            [_out, "~=", [_want, 0.3], format ["the push off goes %1 m out", _want]] call skd_fnc_expect;
            [_back, "~=", [_wantBack, 0.5], format ["the climber is back on the face within %1 s", _wantBack]] call skd_fnc_expect;
        } else {
            [_sideways, ">", 0.5, "the push off to the side swings the climber along the face"] call skd_fnc_expect;
        };
        [_stretch, "<=", 0.01, "the hands are never further from the top than the length above them"] call skd_fnc_expect;
        [_body, ">=", 0.25, "no part of the body comes closer than 0.25 m to the face or a corner"] call skd_fnc_expect;
        [_away, "<=", 0.1, "back on the face, nothing moves away from it faster than 0.1 m/s"] call skd_fnc_expect;
    }] call skd_fnc_step;
};

["p1 gets on from below and holds on for 60 s: it does not move", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [false] };
        [_u, 12] call (_s get "toLen");
        private _p0 = getPosASL _u;
        [60] call (_s get "waitGame");
        [true, ((getPosASL _u) distance _p0) call (_s get "r3"), _u getVariable ["agh_climbState", ""]]
    }, [_p1, _a], 120] call skd_fnc_on;
    [_r select 0, "==", true, "p1 is on the rope"] call skd_fnc_expect;
    ["holding 60 s", _r] call skd_fnc_evidence;
    [_r select 1, "<=", 0.05, "the climber stays within 0.05 m for 60 s"] call skd_fnc_expect;
    [_r select 2, "==", "HOLDING", "the climber is HOLDING"] call skd_fnc_expect;
}] call skd_fnc_step;

["push off straight", 10, "none", 2.0, 3.5] call _pushStep;
["push off straight, short rope", 3, "none", 1.3, 2.0] call _pushStep;
["push off to the left, round the stack's corner", 10, "left", 0, 0] call _pushStep;
["push off to the right", 10, "right", 0, 0] call _pushStep;

["walking the wall holds the climber 30 degrees off straight below the top; released, they come to rest", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        // 6 m of rope: 30 degrees off is 3 m along the face, inside the 5 m of face to the climber's right.
        [_u, 6] call (_s get "toLen");
        [_u, "right"] call agh_fnc_setSideInput;
        private _state = "";
        private _g = time;
        private _t = diag_tickTime;
        private _slow = -1;
        waitUntil {
            if ((_u getVariable ["agh_climbState", ""]) isEqualTo "MOVING_SIDEWAYS") then { _state = "MOVING_SIDEWAYS" };
            if (vectorMagnitude (agh_climb_hold get "vel") < 0.02 && { time - _g > 1 }) then { if (_slow < 0) then { _slow = time } } else { _slow = -1 };
            (_slow >= 0 && { time - _slow > 1 }) || { time - _g > 25 } || { diag_tickTime - _t > 60 }
        };
        if (_state isEqualTo "") then { _state = _u getVariable ["agh_climbState", ""] };
        private _m = agh_climb_hold;
        private _d = (_m get "hands") vectorDiff (_m get "top");
        private _angle = acos (((vectorNormalized _d) vectorDotProduct [0, 0, -1]) min 1);
        private _speed = vectorMagnitude (_m get "vel");
        [_u, "none"] call agh_fnc_setSideInput;
        _g = time;
        _t = diag_tickTime;
        waitUntil { (agh_climb_hold get "atRest") || { time - _g > 20 } || { diag_tickTime - _t > 60 } };
        [_angle call (_s get "r"), _speed call (_s get "r"), _state, (time - _g) call (_s get "r"), agh_climb_hold get "atRest"]
    }, [_p1], 120] call skd_fnc_on;
    ["walking the wall", _r] call skd_fnc_evidence;
    [_r select 2, "==", "MOVING_SIDEWAYS", "the climb state is MOVING_SIDEWAYS"] call skd_fnc_expect;
    [_r select 0, "~=", [30, 3], "gravity holds the climber 30 degrees off straight below the top"] call skd_fnc_expect;
    [_r select 4, "==", true, "released, the climber comes to rest"] call skd_fnc_expect;
    [_r select 3, "<=", 15, "at rest within 15 s"] call skd_fnc_expect;
}] call skd_fnc_step;

["a push off with slide held pays out rope: the climber comes back onto the face lower down", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _len0 = [_u, 8] call (_s get "toLen");
        [_u] call agh_fnc_pushOff;
        [_u, "slide"] call agh_fnc_setClimbInput;
        [1] call (_s get "waitGame");
        [_u, "none"] call agh_fnc_setClimbInput;
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { !(agh_climb_hold get "pushing") || { time - _g > 10 } || { diag_tickTime - _t > 30 } };
        [_len0 call (_s get "r"), (agh_climb_hold get "len") call (_s get "r"), agh_climb_hold get "pushing"]
    }, [_p1], 120] call skd_fnc_on;
    ["push off with slide", _r] call skd_fnc_evidence;
    [(_r select 1) - (_r select 0), "~=", [agh_speedSlide, 0.5], "a second of slide paid out the slide speed's rope"] call skd_fnc_expect;
    [_r select 2, "==", false, "the climber is back on the face"] call skd_fnc_expect;
}] call skd_fnc_step;

["one frame of 0.5 s mid-swing moves the climber no further than 0.05 s of swing", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, 10] call (_s get "toLen");
        [_u] call agh_fnc_pushOff;
        [0.6] call (_s get "waitGame");
        bk_long = [agh_climb_hold get "hands", vectorMagnitude (agh_climb_hold get "vel"), -1, -1];
        bk_longEh = addMissionEventHandler ["EachFrame", {
            if ((bk_long select 2) < 0) exitWith {
                bk_long set [2, 0];
                bk_long set [0, agh_climb_hold get "hands"];
                bk_long set [1, vectorMagnitude (agh_climb_hold get "vel")];
                private _t = diag_tickTime;
                for "_i" from 1 to 1e9 do { if (diag_tickTime - _t >= 0.5) exitWith {} };
            };
            bk_long set [3, (agh_climb_hold get "hands") distance (bk_long select 0)];
            bk_long set [2, diag_deltaTime];
            removeMissionEventHandler ["EachFrame", _thisEventHandler];
        }];
        private _t = diag_tickTime;
        waitUntil { (bk_long select 3) >= 0 || { diag_tickTime - _t > 10 } };
        [6] call (_s get "waitGame");
        [(bk_long select 1) call (_s get "r"), (bk_long select 2) call (_s get "r"), (bk_long select 3) call (_s get "r3")]
    }, [_p1], 120] call skd_fnc_on;
    ["the long frame: speed before, frame time, distance moved", _r] call skd_fnc_evidence;
    [_r select 1, ">=", 0.45, "the frame lasted about 0.5 s"] call skd_fnc_expect;
    [_r select 2, "<=", (_r select 0) * 0.05 + 0.03, "the frame moved the climber no further than 0.05 s of swing"] call skd_fnc_expect;
}] call skd_fnc_step;

["the same push off at 20 and at 60 frames a second, stepped on a copy of the hold", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, 10] call (_s get "toLen");
        private _push = (agh_climb_hold get "out") vectorMultiply 3;
        private _a20 = [agh_climb_hold, 1 / 20, 10, _push] call (_s get "simulate");
        private _a60 = [agh_climb_hold, 1 / 60, 10, _push] call (_s get "simulate");
        [_a20 apply { _x call (_s get "r") }, _a60 apply { _x call (_s get "r") }]
    }, [_p1], 120] call skd_fnc_on;
    ["20 fps, 60 fps: [out, back]", _r] call skd_fnc_evidence;
    _r params ["_a20", "_a60"];
    [abs ((_a20 select 0) - (_a60 select 0)), "<", 0.1, "20 and 60 frames a second differ by under 0.1 m out"] call skd_fnc_expect;
    [abs ((_a20 select 1) - (_a60 select 1)), "<", 0.2, "20 and 60 frames a second differ by under 0.2 s back"] call skd_fnc_expect;
}] call skd_fnc_step;

["the cost: the swing with its keep-out against the face, the wall reach and the look for a top", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        [_u, 10] call (_s get "toLen");
        bk_costHold = +agh_climb_hold;
        bk_costHold set ["vel", (bk_costHold get "out") vectorMultiply -2];
        private _copy = (diag_codePerformance [{ private _c = +bk_costHold }, 0, 2000]) select 0;
        private _step = (diag_codePerformance [{ private _c = +bk_costHold; [_c, 1 / 60] call agh_fnc_swingStep }, 0, 2000]) select 0;
        private _free = +bk_costHold;
        _free set ["vel", (bk_costHold get "out") vectorMultiply 2];
        bk_costFree = _free;
        private _stepFree = (diag_codePerformance [{ private _c = +bk_costFree; [_c, 1 / 60] call agh_fnc_swingStep }, 0, 2000]) select 0;
        private _wall = (diag_codePerformance [{ [bk_costHold] call agh_fnc_wallDist }, 0, 2000]) select 0;
        private _look = (diag_codePerformance [{ [player] call agh_fnc_findStepTop }, 0, 300]) select 0;
        [_copy, _step - _copy, _stepFree - _copy, _wall, _look] apply { _x call (_s get "r3") }
    }, [_p1], 120] call skd_fnc_on;
    ["ms: copy, step toward the face, step away from it, wall reach, look for a top", _r] call skd_fnc_evidence;
    _r params ["", "_step", "", "_wall", "_look"];
    [_step + _wall, "<", 0.3, "the swing with its keep-out and the wall reach costs under 0.3 ms a frame"] call skd_fnc_expect;
    [_look, "<", 5, "the look for a top costs under 5 ms"] call skd_fnc_expect;
}] call skd_fnc_step;

["a let go mid-swing carries the swing's velocity into the fall", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _lib = call skd_lib_backend_rope;
        [_u, 11] call (_s get "toLen");
        [_u] call (_lib get "keepAlive");
        [_u] call agh_fnc_pushOff;
        [0.5] call (_s get "waitGame");
        bk_lg = [agh_climb_hold get "vel", [], time, 0];
        [_u] call agh_fnc_letGo;
        bk_lgEh = addMissionEventHandler ["EachFrame", {
            bk_lg set [1, velocity (player)];
            bk_lg set [3, time - (bk_lg select 2)];
            removeMissionEventHandler ["EachFrame", _thisEventHandler];
        }];
        private _t = diag_tickTime;
        waitUntil { (bk_lg select 1) isNotEqualTo [] || { diag_tickTime - _t > 5 } };
        _t = diag_tickTime;
        waitUntil { [_u] call (_lib get "landed") || { diag_tickTime - _t > 15 } };
        [_u] call (_lib get "stopKeepAlive");
        [_u] call (_lib get "heal");
        // The swing carried on to the frame after: gravity goes on pulling for the game time between.
        private _swing = (bk_lg select 0) vectorAdd [0, 0, -9.81 * (bk_lg select 3)];
        [(bk_lg select 0) apply { _x call (_s get "r") }, (bk_lg select 1) apply { _x call (_s get "r") }, (_swing distance (bk_lg select 1)) call (_s get "r"), (bk_lg select 3) call (_s get "r3")]
    }, [_p1], 120] call skd_fnc_on;
    ["the swing's velocity, the unit's velocity the frame after, their difference from the swing carried on under gravity, the seconds between", _r] call skd_fnc_evidence;
    [_r select 2, "<=", 0.5, "in the frame after the let go the unit moves within 0.5 m/s of the swing"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
