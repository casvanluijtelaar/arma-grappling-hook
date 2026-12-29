// @check ROPE-05 The engine takes every object of 20 long ropes as a feature
// @tags backend backend-m00 backend-rope ROPE-05 PERF-01
// @setups sp-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-05 and C4 (docs/placed-rope.md, "How the rope is drawn"). As many rope objects as 20 long ropes drawn in the
// shortest pieces alone would take, 2,000 at the default length, more than any 20 ropes have, made with agh_fnc_ropeObject:
// the engine takes every one as a feature (setFeatureType 1 answers true), so none counts in agh_rope_nearOnly.

["2,000 rope objects are all taken as features", {
    private _r = ["p1", {
        params ["_n"];
        private _before = agh_rope_nearOnly;
        private _objs = [];
        for "_i" from 1 to _n do { _objs pushBack ([_i mod count agh_rope_pieces] call agh_fnc_ropeObject) };
        private _refused = agh_rope_nearOnly - _before;
        private _model = { !(((getModelInfo _x) select 0) in agh_rope_models) } count _objs;
        { deleteVehicle _x } forEach _objs;
        agh_rope_nearOnly = _before;
        [count _objs, _refused, _model]
    }, [20 * ceil (agh_ropeLengthLong / 0.3)], 30] call skd_fnc_on;
    [_r, "==", [20 * ceil (agh_ropeLengthLong / 0.3), 0, 0], "every object made, none refused as a feature, all of them pieces of a rope"] call skd_fnc_expect;
}] call skd_fnc_step;
