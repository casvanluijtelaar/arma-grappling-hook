// @check PLC-01 A hook placed at a lip finds its edge on each kind of target to the bar of ROPE-03, and none where there is none
// @tags backend backend-m01 backend-rope PLC-01 ROPE-03 PERF-06 PERF-08 US-027
// @setups sp-cba dedicated-hc-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PLC-01, ROPE-03 and PERF-06 (docs/placed-rope.md), SPK-03's run made a test for the placements
// (docs/milestones/m01.md, "SPK-03"). The ROPE-03 targets stand in a row on VR, set straight with their
// simulation off. An oracle finds each object's lips
// by brute force, independently of the finder: level rays every 0.05 m up three columns of each of its four
// sides; a lip is where a face that faces out ends upward, with a level top 0.08 m and 0.2 m behind it, or a
// level top within 1.2 m behind it that the surface rounds over from (ROPE-03 part 1), and no top within 1.5 m
// below it down the face, the ground or a surface the column meets coming out flatter than the top normal
// over the top depth, or a level surface a ray down 0.3 m out meets (part 2). Placements 0.6 m in from each lip,
// facing out and 40 degrees either way, must find a lip within 1.6 m of it, and on the vehicles, the slope's
// grid and open ground none. The bar is ROPE-03's, per kind of target: at least 85%
// of its placements decided right, and no placement where none must be found. The rock cliff is held to the bar at its
// real lips: a corner, a level top at the lip itself and nothing within 1.5 m below the lip 0.3 m out; the placements at
// its rough lips are counted apart as "rock cliff, rough lip" and not held to it (ROPE-03;
// plan/deferred/06-rough-rounded-rocks.md). The mean cost of a placement must be under 5 ms (PERF-06), and the same scan in
// the parts the player's machine runs, one a frame (agh_fnc_placeLook), must answer the same (PERF-08). The landings are
// SPK-07-ropes's. The evidence holds each kind's rates, and each object's counts and wrong decisions.

private _hit = {
    params ["_a", "_b"];
    private _ix = lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) then { [] } else { _ix select 0 }
};
private _rv = { _this apply { round (_x * 100) / 100 } };

// [class or model, ROPE-03 target, kind]: "catch" expects a lip at each of the oracle's; "slope" and "host" expect none on
// top.
private _targets = [
    ["Land_i_Shop_01_V1_F", "flat roof", "catch"],
    ["Land_Cargo_HQ_V1_F", "flat roof", "catch"],
    ["Land_i_House_Big_02_V1_F", "balcony, window sill", "catch"],
    ["Land_i_House_Big_01_V1_F", "balcony, window sill", "catch"],
    ["Land_i_Stone_HouseBig_V1_F", "window sill", "catch"],
    ["Land_CncWall4_F", "wall top", "catch"],
    ["Land_Mil_WallBig_4m_F", "wall top", "catch"],
    ["Land_Cargo20_military_green_F", "container", "catch"],
    ["Land_Cargo40_military_green_F", "container", "catch"],
    ["Land_Cargo_Patrol_V1_F", "tower platform", "catch"],
    ["Land_Cargo_Tower_V1_F", "tower platform", "catch"],
    ["Land_StoneSharp_small", "rock cliff", "catch"],
    ["Land_StoneSharp_wall", "rock cliff", "catch"],
    ["Land_BluntRock_spike", "rock cliff", "catch"],
    ["Land_BluntRock_wallH", "rock cliff", "catch"],
    ["Land_SharpRock_monolith", "rock cliff", "catch"],
    ["Land_SharpRock_spike", "rock cliff", "catch"],
    ["Land_VR_Slope_01_F", "slope", "slope"],
    ["B_MRAP_01_F", "vehicle", "host"],
    ["B_Truck_01_transport_F", "vehicle", "host"]
];

private _objs = [];
private _rowY = 2600;
["the targets stand in a row on VR, straight, with their simulation off", {
    private _px = 1500;
    {
        _x params ["_cls", "_target", "_kind"];
        private _o = [_cls, [_px, _rowY + 200, getTerrainHeightASL [_px, _rowY + 200]], 0] call skd_fnc_create;
        (boundingBoxReal _o) params ["_mn", "_mx"];
        private _w = ((_mx select 0) - (_mn select 0)) max ((_mx select 1) - (_mn select 1));
        _px = _px + _w / 2 + 12;
        _o enableSimulationGlobal false;
        _o setDir 0;
        _o setPosATL [_px, _rowY, 0];
        _px = _px + _w / 2 + 12;
        _objs pushBack [_o, _cls, _target, _kind];
    } forEach _targets;
    ["server", { ((_this select 0) findIf { ((getPosATL _x) select 1) < 2599 || { ((getPosATL _x) select 1) > 2601 } }) == -1 }, "every target stands in the row", 10, [_objs apply { _x select 0 }]] call skd_fnc_waitUntil;
    [count _objs, "==", count _targets, "every target is made"] call skd_fnc_expect;
}] call skd_fnc_step;

// The oracle (SPK-03): lips by brute force with level rays.
private _sides = [[0, -1, 0], [1, 0, 0], [0, 1, 0], [-1, 0, 0]];
private _oracle = {
    params ["_o"];
    (boundingBoxReal _o) params ["_mn", "_mx"];
    private _c = _o modelToWorldWorld [((_mn select 0) + (_mx select 0)) / 2, ((_mn select 1) + (_mx select 1)) / 2, 0];
    private _zb = getTerrainHeightASL _c;
    private _zt = ((_o modelToWorldWorld [0, 0, _mx select 2]) select 2) + 0.2;
    private _lips = [];
    {
        private _u = _x;
        private _v = [_u select 1, -(_u select 0), 0];
        private _eu = abs (((_mx vectorDiff _mn) vectorDotProduct _u) / 2);
        private _ev = abs (((_mx vectorDiff _mn) vectorDotProduct _v) / 2);
        {
            private _base = _c vectorAdd (_v vectorMultiply (_x * _ev));
            private _a = _base vectorAdd (_u vectorMultiply (_eu + 1.5));
            private _b = _base vectorAdd (_u vectorMultiply -(_eu + 0.5));
            private _prof = [];
            for "_z" from (_zb + 0.1) to _zt step 0.05 do {
                private _h = [[_a select 0, _a select 1, _z], [_b select 0, _b select 1, _z]] call _hit;
                if (_h isEqualTo []) then { _prof pushBack [_z, -1, []] } else {
                    _prof pushBack [_z, ([_a select 0, _a select 1, _z]) distance2D (_h select 0), _h];
                };
            };
            for "_i" from 0 to ((count _prof) - 2) do {
                (_prof select _i) params ["_z", "_d", "_h"];
                (_prof select (_i + 1)) params ["", "_dn", "_hn"];
                // A face that faces out ends upward where the ray above goes over it, meets the surface 0.15 m or
                // more further back, or meets a surface that faces up and is no face: the top rounds over there.
                if (_d >= 0 && { ((_h select 1) vectorDotProduct _u) > 0.5 } && { _dn < 0 || { _dn - _d >= 0.15 } || { ((_hn select 1) vectorDotProduct _u) <= 0.5 && { ((_hn select 1) select 2) > 0.5 } } }) then {
                    private _fp = _h select 0;
                    // Part 1: a level top the top depth deep at the face's end, or within 1.2 m behind it where the top
                    // rounds over: going back from the face's end the surface rises to it with no gap and no step
                    // steeper than the walk's fall of 0.3 m in 0.1 m (about 70 degrees), no higher than the catch height
                    // above it.
                    private _l = [];
                    // A real lip is a corner: the ray just above goes over the top or meets it 0.15 m or more back. Where
                    // the face turns up into the top through a curve, or the top lies back from it, the lip is rounded.
                    private _rnd = !(_dn < 0 || { _dn - _d >= 0.15 });
                    private _q = _fp vectorAdd (_u vectorMultiply -0.08);
                    private _t = [_q vectorAdd [0, 0, 0.3], _q vectorAdd [0, 0, -0.3]] call _hit;
                    private _q2 = _fp vectorAdd (_u vectorMultiply -0.2);
                    private _t2 = [_q2 vectorAdd [0, 0, 0.3], _q2 vectorAdd [0, 0, -0.3]] call _hit;
                    if (_t isNotEqualTo [] && { ((_t select 1) select 2) >= 0.8 } && { _t2 isNotEqualTo [] } && { ((_t2 select 1) select 2) >= 0.8 } && { abs (((_t2 select 0) select 2) - ((_t select 0) select 2)) <= 0.15 }) then {
                        _l = [_fp select 0, _fp select 1, (_t select 0) select 2];
                    } else {
                        private _zr = _fp select 2;
                        for "_b" from 0.04 to 1.205 step 0.04 do {
                            if (_l isNotEqualTo []) exitWith {};
                            private _qb = _fp vectorAdd (_u vectorMultiply -_b);
                            private _tb = [[_qb select 0, _qb select 1, (_fp select 2) + agh_edgeCatchHeight], [_qb select 0, _qb select 1, _zr - 0.05]] call _hit;
                            if (_tb isEqualTo [] || { ((_tb select 1) select 2) <= 0 } || { (((_tb select 0) select 2) - _zr) > 0.12 }) exitWith {};
                            if (((_tb select 1) select 2) >= 0.8) then {
                                private _qc = _fp vectorAdd (_u vectorMultiply -(_b + 0.12));
                                private _tc = [_qc vectorAdd [0, 0, ((_tb select 0) select 2) - (_qc select 2) + 0.15], _qc vectorAdd [0, 0, ((_tb select 0) select 2) - (_qc select 2) - 0.15]] call _hit;
                                if (_tc isNotEqualTo [] && { ((_tc select 1) select 2) >= 0.8 }) then { _l = +_fp; _rnd = true };
                            };
                            _zr = (_tb select 0) select 2;
                        };
                    };
                    // Part 2: no top within the drop below the lip, down the face: the ground, or, going down the
                    // column, the surface coming out flatter than the top normal over the top depth.
                    // A level ray misses a thin floor between two rays, so a ray down from 0.3 m out must meet
                    // nothing level within 1.5 m below the lip either: a face it meets is the face leaning out.
                    private _dropOk = _l isNotEqualTo [] && { (_l select 2) - 1.5 > _zb } && {
                        private _od = _l vectorAdd (_u vectorMultiply 0.3);
                        private _dh = [_od vectorAdd [0, 0, -0.05], _od vectorAdd [0, 0, -1.5]] call _hit;
                        if (_dh isNotEqualTo []) then { _rnd = true };
                        _dh isEqualTo [] || { ((_dh select 1) select 2) < 0.8 }
                    };
                    if (_dropOk) then {
                        private _dl = _d;
                        private _run = 0;
                        for "_k" from (_i - 1) to 0 step -1 do {
                            (_prof select _k) params ["_zk", "_dk"];
                            if (!_dropOk || { _zk < (_l select 2) - 1.5 }) exitWith {};
                            if (_dk >= 0) then {
                                if (_dl - _dk >= 0.066) then { _run = _run + (_dl - _dk) } else { _run = 0 };
                                if (_run >= agh_edgeTopDepth) then { _dropOk = false };
                                _dl = _dk;
                            };
                        };
                    };
                    if (_dropOk && { (_lips findIf { ((_x select 0) distance _l) < 0.3 }) == -1 }) then {
                        _lips pushBack [_l, _u, _rnd];
                    };
                };
            };
        } forEach [-0.35, 0, 0.35];
    } forEach _sides;
    _lips
};

private _place = []; // [objIndex, feet, facing, expectFound, lip]
["the oracle finds the lips and the placements are made", {
    {
        _x params ["_o", "_cls", "_target", "_kind"];
        private _oi = _forEachIndex;
        if (_kind in ["catch", "slope"]) then {
            private _lips = [];
            isNil { _lips = [_o] call _oracle };
            private _step = 1 max (ceil ((count _lips) / 24));
            {
                if (_forEachIndex mod _step == 0) then {
                    _x params ["_l", "_u", "_rnd"];
                    {
                        private _back = _x;
                        private _p = _l vectorAdd (_u vectorMultiply -_back);
                        private _t = [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -0.3]] call _hit;
                        // The aim lies on the lip's own top: no pit between them that a hook falls into.
                        private _pit = false;
                        if (_t isNotEqualTo []) then {
                            private _zlo = (((_t select 0) select 2) min (_l select 2)) - 0.3;
                            for "_k" from 0.1 to (_back - 0.05) step 0.1 do {
                                private _qk = _l vectorAdd (_u vectorMultiply -_k);
                                private _hk = [[_qk select 0, _qk select 1, (_l select 2) + 1.0], [_qk select 0, _qk select 1, _zlo]] call _hit;
                                if (_hk isEqualTo []) exitWith { _pit = true };
                            };
                        };
                        if (_t isNotEqualTo [] && { !_pit } && { abs (((_t select 0) select 2) - (_l select 2)) < 0.2 }) then {
                            private _aim = _t select 0;
                            { _place pushBack [_oi, _aim, ((_u select 0) atan2 (_u select 1)) + _x, true, _l, _rnd] } forEach [0, -40, 40];
                        };
                    } forEach [0.6];
                };
            } forEach _lips;
        };
        if (_kind in ["slope", "host"]) then {
            (boundingBoxReal _o) params ["_mn", "_mx"];
            for "_gx" from -0.4 to 0.41 step 0.2 do {
                for "_gy" from -0.4 to 0.41 step 0.2 do {
                    private _p = _o modelToWorldWorld [(_mx select 0) * _gx * 2, (_mx select 1) * _gy * 2, (_mx select 2) + 1];
                    private _t = [_p, _p vectorAdd [0, 0, -((_mx select 2) - (_mn select 2)) - 2]] call _hit;
                    if (_t isNotEqualTo []) then {
                        private _nz = (_t select 1) select 2;
                        if (_kind == "host" || { _nz < 0.8 && { _nz > 0.2 } }) then {
                            { _place pushBack [_oi, _t select 0, _x, false, []] } forEach [0, 90, 180, 270];
                        };
                    };
                };
            };
        };
    } forEach _objs;
    for "_gx" from 1500 to 1600 step 20 do {
        private _g = [_gx, _rowY - 100, getTerrainHeightASL [_gx, _rowY - 100]];
        { _place pushBack [-1, _g, _x, false, []] } forEach [0, 180];
    };
    ["placements", count _place] call skd_fnc_evidence;
    [count _place, ">", 300, "the oracle makes more than 300 placements"] call skd_fnc_expect;
}] call skd_fnc_step;

["each kind of target meets the bar of ROPE-03, the placements within a mean of 5 ms", {
    // A unit with its simulation off stands where each placement is made; agh_fnc_findEdgeTop reads its feet
    // and facing.
    private _pu = ["B_Soldier_F", [3000, 3000, getTerrainHeightASL [3000, 3000]], 0] call skd_fnc_create;
    _pu enableSimulationGlobal false;
    private _res = createHashMap;   // object -> [placements right, placements, wrong]
    private _kinds = createHashMap; // kind of target -> [placements right, placements]
    private _false = [];            // the object of each where none must be found and one was
    private _key = { params ["_oi"]; if (_oi < 0) then { "open ground" } else { (_objs select _oi) select 1 } };
    // A rock lip whose top rounds over is counted apart, and not held to the bar (ROPE-03).
    private _kindOf = {
        params ["_oi", ["_rnd", false]];
        if (_oi < 0) exitWith { "open ground" };
        private _k = (_objs select _oi) select 2;
        if (_rnd && { _k == "rock cliff" }) then { "rock cliff, rough lip" } else { _k }
    };
    private _keyR = {
        params ["_oi", "_rnd"];
        private _c = [_oi] call _key;
        if (([_oi, _rnd] call _kindOf) == "rock cliff, rough lip") then { _c + ", rough lip" } else { _c }
    };
    private _tally = {
        params ["_oi", "_good", "_exp", ["_rnd", false]];
        private _k = _kinds getOrDefault [[_oi, _rnd] call _kindOf, [0, 0], true];
        _k set [1, (_k select 1) + 1];
        if (_good) then { _k set [0, (_k select 0) + 1] } else { if (!_exp) then { _false pushBack ([_oi] call _key) } };
    };
    private _msP = 0;
    private _parts = [];
    private _apart = [];
    {
        _x params ["_oi", "_f", "_facing", "_exp", "_l", ["_rnd", false]];
        private _r = [];
        isNil {
            _pu setPosASL _f;
            _pu setDir _facing;
            private _t = diag_tickTime;
            _r = [_pu] call agh_fnc_findEdgeTop;
            _msP = _msP + (diag_tickTime - _t) * 1000;
            private _args = [_pu, [], 5];
            bk_part = [];
            while { bk_part isEqualTo [] } do { _parts pushBack ((diag_codePerformance [{ bk_part = _this call agh_fnc_findEdgeTop }, _args, 1]) select 0) };
            if (bk_part isNotEqualTo _r) then { _apart pushBack [[_oi] call _key, _r, bk_part] };
        };
        private _good = (_r select 0) isEqualTo _exp && { !_exp || { ((_r select 1) distance2D _l) < 1.6 } };
        private _e = _res getOrDefault [[_oi, _rnd] call _keyR, [0, 0, []], true];
        [_oi, _good, _exp, _rnd] call _tally;
        _e set [1, (_e select 1) + 1];
        if (_good) then { _e set [0, (_e select 0) + 1] } else {
            (_e select 2) pushBack [["none", "found"] select (_r select 0), _r select 1, _f call _rv, round _facing];
        };
    } forEach _place;
    {
        _y params ["_okP", "_nP", "_bad"];
        [_x, [_okP, _nP]] call skd_fnc_evidence;
        if (_bad isNotEqualTo []) then { [_x + " wrong", _bad select [0, 40]] call skd_fnc_evidence };
    } forEach _res;
    private _short = [];
    private _rates = [];
    {
        _y params ["_okP", "_nP"];
        _rates pushBack [_x, _okP, _nP, round (1000 * _okP / _nP) / 10];
        if (_x != "rock cliff, rough lip" && { _okP / _nP < 0.85 }) then { _short pushBack (_rates select -1) };
    } forEach _kinds;
    ["per kind: placements right, placements, %", _rates] call skd_fnc_evidence;
    ["where none must be found and one was", _false select [0, 40]] call skd_fnc_evidence;
    private _meanP = _msP / (1 max count _place);
    ["mean ms of a placement", _meanP] call skd_fnc_evidence;
    [_short, "==", [], "every kind of target decides at least 85% of placements right (ROPE-03), [kind, placements right, placements, %]"] call skd_fnc_expect;
    [count _false, "==", 0, "no placement where none must be found finds a lip (ROPE-03)"] call skd_fnc_expect;
    [_meanP, "<", 5, "a placement costs a mean under 5 ms (PERF-06)"] call skd_fnc_expect;
    _parts sort false;
    ["the scan in parts: parts, the longest, ms, over 1 ms", [count _parts, _parts select [0, 5], { _x > 1 } count _parts]] call skd_fnc_evidence;
    [_apart, "==", [], "the scan in parts answers as the whole does"] call skd_fnc_expect;
    [({ _x > 1 } count _parts) / count _parts, "<", 0.01, "fewer than one part in a hundred takes over 1 ms (PERF-08)"] call skd_fnc_expect;
}] call skd_fnc_step;
