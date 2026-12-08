// @check ROPE-05 The engine takes every object of 20 long ropes as a feature drawn to the object view distance
// @tags backend backend-m00 backend-rope ROPE-05 PERF-01
// @setups sp-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-05 and C4 (docs/placed-rope.md, "How the rope is drawn"). As many rope objects as 20 long ropes are
// drawn with, 20 times 100 at the default rope limit, made with agh_fnc_ropeObject: the engine takes every
// one as a feature (setFeatureType 1 answers true), so none counts in agh_rope_nearOnly.

["2,000 rope objects are all taken as features", {
    private _r = ["p1", {
        params ["_n"];
        private _before = agh_rope_nearOnly;
        private _objs = [];
        for "_i" from 1 to _n do { _objs pushBack ([[0, 0, 1000]] call agh_fnc_ropeObject) };
        private _refused = agh_rope_nearOnly - _before;
        private _model = { ((toLower ((getModelInfo _x) select 1)) find "rope.p3d") < 0 } count _objs;
        { deleteVehicle _x } forEach _objs;
        agh_rope_nearOnly = _before;
        [count _objs, _refused, _model]
    }, [20 * ceil (agh_ropeLengthLong / 0.3)], 30] call skd_fnc_on;
    [_r, "==", [20 * ceil (agh_ropeLengthLong / 0.3), 0, 0], "every object made, none refused as a feature, all of the rope model"] call skd_fnc_expect;
}] call skd_fnc_step;
