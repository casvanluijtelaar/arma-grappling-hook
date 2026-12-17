// @check ROPE-05 The rope is drawn with the game's rope segment model at its own size, however far the camera is
// @tags backend backend-m00 backend-rope ROPE-05 PERF-01
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-05 and C4 (docs/placed-rope.md, "How the rope is drawn"). The long rope hangs down the stack's south
// face. p1 stands 5 m, 40 m and 150 m south of the rope's foot and then 5 m again, its camera with it, and
// draws the rope afresh there: each time one object from each point to the next, as many as near the rope,
// each a feature of the rope model at scale 1.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _below = _scene get "belowA";

{
    private _d = _x;
    [format ["p1 %1 m from the rope's foot: every object of the rope at the model's own size", _d], {
        private _p = _below vectorAdd [0, -_d, 0];
        _p set [2, getTerrainHeightASL _p];
        ["p1", _p, 0] call skd_fnc_place;
        ["p1", { ((AGLToASL (positionCameraToWorld [0, 0, 0])) distance (_this select 0)) < 5 }, "p1's camera is with it", 5, [_p]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            params ["_a"];
            [_a] call agh_fnc_ropeUndraw;
            [_a] call agh_fnc_ropeDraw;
            private _pts = _a getVariable ["agh_ropeDrawn", []];
            [
                [_a, _pts, false] call (call skd_lib_backend_rope get "drawnProblems"),
                count _pts - 1,
                (call (call skd_lib_backend_rope get "drawnAs")) select [1, 3]
            ]
        }, [_a]] call skd_fnc_on;
        ["[problems, pieces of rope, [refused, not the rope model, not at its own size]]", _r] call skd_fnc_evidence;
        _r params ["_problems", "_pieces", "_as"];
        [_problems, "==", "", "one object on each drawn point"] call skd_fnc_expect;
        [_pieces * 0.3, "~=", [agh_ropeLengthLong, 0.6], "the pieces of 0.3 m make up the rope's length"] call skd_fnc_expect;
        [_as, "==", [0, 0, 0], "every object a feature of the rope model at its own size"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [5, 40, 150, 5];
