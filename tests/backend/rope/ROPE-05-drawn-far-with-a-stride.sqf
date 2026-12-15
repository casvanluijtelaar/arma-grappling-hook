// @check ROPE-05 Far from the camera the rope is drawn with fewer, larger segments that span its points, and near it as it is
// @tags backend backend-m00 backend-rope ROPE-05 PERF-01
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-05 and C4 (docs/placed-rope.md, "How the rope is drawn"). The long rope hangs down the stack's south
// face. p1 stands 5 m, 40 m and 150 m south of the rope's foot and then 5 m again, its camera with it: the rope
// is drawn with a stride of 1, 4 and 16 points to an object, each object a feature of the rope model on the
// point it starts on and, far off, scaled to the stride, and with a stride of 1 again near it.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _below = _scene get "belowA";

// [distance, stride] at which p1 stands and the stride it waits for, ceiling 5 s.
private _at = {
    params ["_d", "_want"];
    private _p = _below vectorAdd [0, -_d, 0];
    _p set [2, getTerrainHeightASL _p];
    ["p1", _p, 0] call skd_fnc_place;
    ["p1", { ((_this select 0) getVariable ["agh_ropeStride", 1]) isEqualTo (_this select 1) }, format ["the rope is drawn with a stride of %1", _want], 5, [_a, _want]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_a", "_want"];
        private _pts = _a getVariable ["agh_ropeDrawn", []];
        (agh_rope_drawn getOrDefault [netId _a, [objNull, [], []]]) params ["", "_hang"];
        private _full = _hang select [0, (count _hang - 1) max 0];
        private _scales = _full apply { getObjectScale _x };
        [
            [_a, _pts, false] call (call skd_lib_backend_rope get "drawnProblems"),
            count _pts,
            count _hang,
            [selectMin _scales, 0] select (_scales isEqualTo []),
            [selectMax _scales, 0] select (_scales isEqualTo []),
            (call (call skd_lib_backend_rope get "drawnFar")) select [1, 2]
        ]
    }, [_a, _want]] call skd_fnc_on
};

{
    _x params ["_d", "_want"];
    [format ["p1 %1 m from the rope's foot: drawn with a stride of %2", _d, _want], {
        private _r = [_d, _want] call _at;
        ["[problems, points, hanging objects, smallest and largest scale of a full one, [refused, not the rope model]]", _r] call skd_fnc_evidence;
        _r params ["_problems", "_n", "_hang", "_smin", "_smax", "_far"];
        [_problems, "==", "", "each object on a drawn point, as many as the stride needs"] call skd_fnc_expect;
        [_far, "==", [0, 0], "every object a feature of the rope model"] call skd_fnc_expect;
        [_hang, "<=", ceil ((_n - 1) / _want) + 1, "the hanging part has an object for each stride of points"] call skd_fnc_expect;
        [_smin, "~=", [[1, _want] select (_want > 1), 0.05 * _want], "the smallest full object is scaled to the stride"] call skd_fnc_expect;
        [_smax, "~=", [[1, _want] select (_want > 1), 0.05 * _want], "the largest full object is scaled to the stride"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [[5, 1], [40, 4], [150, 16], [5, 1]];
