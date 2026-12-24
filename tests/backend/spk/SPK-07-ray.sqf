// @check SPK-07 What a ray costs the server: in the open, in a town and beside a large rock, 1 m and 30 m long, one by one and by the many-lines syntax
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10 PERF-06
// @setups sp-cba dedicated-hc-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-07 step 2 (plan/implementation-plan.md, section 4). VR has no town, so 12 houses of the ROPE-03 kinds stand
// 15 m apart round the point the rays start from. Each reading is the mean of 200 runs of 100 rays in one frame,
// half of them level, all round, and half down onto the ground, as the trace casts them.

call skd_lib_backend_lay;
private _places = [["in the open", [600, 600]], ["in a town", [900, 600]], ["beside a large rock", [1200, 600]]];
["a town of 12 houses, and a large rock", {
    private _houses = ["Land_i_Shop_01_V1_F", "Land_i_House_Big_02_V1_F", "Land_i_Stone_HouseBig_V1_F", "Land_i_House_Small_01_V1_F"];
    for "_i" from 0 to 11 do {
        private _p = [900 + 22 * sin (_i * 30) * (1 + (_i mod 2)), 600 + 22 * cos (_i * 30) * (1 + (_i mod 2)), 0];
        private _o = [_houses select (_i mod 4), [_p select 0, _p select 1, getTerrainHeightASL _p], _i * 30] call skd_fnc_create;
        _o enableSimulationGlobal false;
    };
    private _r = ["Land_SharpRock_monolith", [1200, 600, getTerrainHeightASL [1200, 600]], 0] call skd_fnc_create;
    _r enableSimulationGlobal false;
}] call skd_fnc_step;
["what a ray costs", {
    private _rows = [];
    {
        _x params ["_name", "_xy"];
        {
            private _long = _x;
            private _from = if (_name == "beside a large rock") then { [(_xy select 0) - 8, _xy select 1] } else { _xy };
            private _z = getTerrainHeightASL _from;
            private _lines = [];
            for "_i" from 0 to 49 do {
                private _a = [(_from select 0) + 0.1 * (_i mod 10), (_from select 1) + 0.1 * floor (_i / 10), _z + 2];
                _lines pushBack [_a, _a vectorAdd [_long * sin (_i * 7.2), _long * cos (_i * 7.2), 0], objNull, objNull, true, 1, "GEOM", "VIEW"];
                private _b = _a vectorAdd [15 * sin (_i * 7.2), 15 * cos (_i * 7.2), _long - 2.5];
                _lines pushBack [_b, _b vectorAdd [0, 0, -_long], objNull, objNull, true, 1, "GEOM", "VIEW"];
            };
            private _one = 0;
            private _many = 0;
            private _empty = 0;
            private _met = 0;
            isNil {
                private _t = diag_tickTime;
                for "_k" from 1 to 200 do { { private _h = lineIntersectsSurfaces _x } forEach _lines };
                _one = diag_tickTime - _t;
                _t = diag_tickTime;
                for "_k" from 1 to 200 do { private _h = lineIntersectsSurfaces [_lines] };
                _many = diag_tickTime - _t;
                _t = diag_tickTime;
                for "_k" from 1 to 200 do { { private _h = _x } forEach _lines };
                _empty = diag_tickTime - _t;
                _met = { (lineIntersectsSurfaces _x) isNotEqualTo [] } count _lines;
            };
            _rows pushBack [_name, _long, _one * 1e6 / 20000, _many * 1e6 / 20000, _empty * 1e6 / 20000, _met];
        } forEach [1, 30];
    } forEach _places;
    ["where, ray m, microseconds a ray one by one, by many lines, the loop alone, rays of 100 that met something", _rows] call skd_fnc_evidence;
    ["the server: frames a second", diag_fps] call skd_fnc_evidence;
    [_rows findIf { (_x select 2) <= 0 || { (_x select 3) <= 0 } }, "==", -1, "every reading was taken"] call skd_fnc_expect;
}] call skd_fnc_step;
