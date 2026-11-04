// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-03, run by the server. See README.md.
call compile preprocessFileLineNumbers "spk_fn.sqf";
private _log = { diag_log text ("AGH_SPK03|" + ((_this apply { [str _x, _x] select (_x isEqualType "") }) joinString "|")) };
private _t0 = diag_tickTime;
private _hit = {
    // A landing's touched point: the first surface on the line in the GEOM LOD, as a hook's collision.
    params ["_a", "_b"];
    private _ix = lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) then { [] } else { _ix select 0 }
};
// A checksum of the decisions, so the singleplayer and dedicated runs can be compared.
private _hash = { private _s = 0; { _s = (_s * 31 + _x + 1) mod 100003 } forEach _this; _s };

// ---- Targets ---------------------------------------------------------------------------------------
// [class, ROPE-03 target, kind]: kind "catch" expects its lips to catch and its faces far below a lip to
// miss; "host" (vehicle, person, tree, bush, fence) expects every landing to miss; "slope" expects every
// landing on its slope to miss and any lip it has to catch.
private _targets = [
    ["Land_i_Shop_01_V1_F", "flat roof", "catch"],
    ["Land_Cargo_HQ_V1_F", "flat roof", "catch"],
    ["Land_i_House_Big_02_V1_F", "balcony, window sill", "catch"],
    ["Land_i_House_Big_01_V1_F", "balcony, window sill", "catch"],
    ["Land_i_Stone_HouseBig_V1_F", "window sill", "catch"],
    ["Land_CncWall4_F", "wall top", "catch"],
    ["Land_Mil_WallBig_4m_F", "wall top, flat wall face", "catch"],
    ["Land_Cargo20_military_green_F", "container", "catch"],
    ["Land_Cargo40_military_green_F", "container", "catch"],
    ["Land_Cargo_Patrol_V1_F", "tower platform", "catch"],
    ["Land_Cargo_Tower_V1_F", "tower platform", "catch"],
    ["Land_i_House_Small_01_V1_F", "slope (pitched roof)", "slope"],
    ["Land_VR_Slope_01_F", "slope", "slope"],
    ["B_MRAP_01_F", "vehicle", "host"],
    ["B_Truck_01_transport_F", "vehicle", "host"],
    ["B_Soldier_F", "person", "host"],
    ["Land_New_WiredFence_5m_F", "wire fence", "host"],
    ["Land_Wired_Fence_4m_F", "wire fence", "host"]
];
// Trees, bushes and rocks are found in the config by model path; the rocks that have a lip are the cliffs.
private _byModel = {
    params ["_needle", "_max"];
    private _out = [];
    {
        if ((count _out) >= _max) exitWith {};
        if ((getNumber (_x >> "scope")) >= 1 && { (toLowerANSI getText (_x >> "model")) find _needle > -1 }) then { _out pushBack configName _x };
    } forEach ("true" configClasses (configFile >> "CfgVehicles"));
    _out
};
private _rocks = ["rocks_f", 24] call _byModel;
{ _targets pushBack [_x, "rock cliff", "rock"] } forEach _rocks;
_targets = _targets select { isClass (configFile >> "CfgVehicles" >> (_x select 0)) };
// Vanilla has no tree or bush class to place (the config holds none): they are map objects, so the spike places
// their models as simple objects, as a script places a tree.
{ _targets pushBack _x } forEach [["a3\plants_f\tree\t_ficusb1s_f.p3d", "tree", "host"], ["a3\plants_f\tree\t_pinuss2s_f.p3d", "tree", "host"],
    ["a3\plants_f\bush\b_ficusc1s_f.p3d", "bush", "host"], ["a3\plants_f\bush\b_neriumo2s_f.p3d", "bush", "host"]];
["targets", count _targets, str (_targets apply { _x select 0 })] call _log;

// ---- Place them in a row on VR, each set straight (dir 0), simulation off --------------------------

private _objs = [];
{
    _x params ["_cls", "_target", "_kind"];
    private _o = objNull;
    if (".p3d" in _cls) then {
        _o = createSimpleObject [_cls, [0, 0, 0]];
    } else { if (_cls isKindOf "CAManBase") then {
        _o = createAgent [_cls, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    } else {
        _o = createVehicle [_cls, [0, 0, 0], [], 0, "CAN_COLLIDE"];
    };
    };
    if (isNull _o) then { ["missing", _cls] call _log } else { _objs pushBack [_o, _cls, _target, _kind] };
} forEach _targets;
sleep 1;
private _px = 1500;
{
    _x params ["_o"];
    (boundingBoxReal _o) params ["_mn", "_mx"];
    private _w = ((_mx select 0) - (_mn select 0)) max ((_mx select 1) - (_mn select 1));
    _px = _px + _w / 2 + 12;
    _o setDir 0;
    _o setPosATL [_px, 2000, 0];
    _o enableSimulationGlobal false;
    _px = _px + _w / 2 + 12;
} forEach _objs;
sleep 2;

// ---- The oracle: lips found by brute force with horizontal rays, independent of the finder --------
// For each side (outward u) and three columns across it, horizontal rays every 0.05 m up the object; a
// lip is where a face that faces out ends upward (the next ray goes 0.15 m deeper or misses), with a level top
// 0.08 m and 0.2 m behind it and nothing within 1.5 m below it outside. Faces are kept by column.
private _sides = [[0, -1, 0], [1, 0, 0], [0, 1, 0], [-1, 0, 0]];
private _oracle = {
    params ["_o"];
    (boundingBoxReal _o) params ["_mn", "_mx"];
    private _c = _o modelToWorldWorld [((_mn select 0) + (_mx select 0)) / 2, ((_mn select 1) + (_mx select 1)) / 2, 0];
    private _zb = getTerrainHeightASL _c;
    private _zt = ((_o modelToWorldWorld [0, 0, _mx select 2]) select 2) + 0.2;
    private _lips = [];
    private _cols = [];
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
            private _col = [_u, _prof, []];
            for "_i" from 0 to ((count _prof) - 2) do {
                (_prof select _i) params ["_z", "_d", "_h"];
                private _dn = (_prof select (_i + 1)) select 1;
                if (_d >= 0 && { ((_h select 1) vectorDotProduct _u) > 0.5 } && { _dn < 0 || { _dn - _d >= 0.15 } }) then {
                    private _fp = _h select 0;
                    private _q = _fp vectorAdd (_u vectorMultiply -0.08);
                    private _t = [_q vectorAdd [0, 0, 0.3], _q vectorAdd [0, 0, -0.3]] call _hit;
                    private _q2 = _fp vectorAdd (_u vectorMultiply -0.2);
                    private _t2 = [_q2 vectorAdd [0, 0, 0.3], _q2 vectorAdd [0, 0, -0.3]] call _hit;
                    if (_t isNotEqualTo [] && { ((_t select 1) select 2) >= 0.8 } && { _t2 isNotEqualTo [] } && { ((_t2 select 1) select 2) >= 0.8 } && { abs (((_t2 select 0) select 2) - ((_t select 0) select 2)) <= 0.15 }) then {
                        private _l = [_fp select 0, _fp select 1, (_t select 0) select 2];
                        private _od = _l vectorAdd (_u vectorMultiply 0.3);
                        if (([_od vectorAdd [0, 0, -0.05], _od vectorAdd [0, 0, -1.5]] call _hit) isEqualTo []
                            && { (_lips findIf { ((_x select 0) distance _l) < 0.3 }) == -1 }) then {
                            _lips pushBack [_l, _u];
                            (_col select 2) pushBack (_l select 2);
                        };
                    };
                };
            };
            _cols pushBack _col;
        } forEach [-0.35, 0, 0.35];
    } forEach _sides;
    [_lips, _cols, _zb]
};

// ---- Landings -----------------------------------------------------------------------------------------
// A landing is [touched, arrival, origin, aim kind, expect]: the first GEOM surface on a straight approach
// to an aim point, the way the hook came, and a thrower 10 m back along it.
private _approach = {
    params ["_aim", "_in", "_yaw", "_pitch"];
    // _in: horizontal direction of travel toward the target; _pitch > 0 rises, < 0 descends.
    private _w = [((_in select 0) * cos _yaw) - ((_in select 1) * sin _yaw), ((_in select 0) * sin _yaw) + ((_in select 1) * cos _yaw), 0];
    private _d = (_w vectorMultiply (cos _pitch)) vectorAdd [0, 0, sin _pitch];
    private _h = [_aim vectorAdd (_d vectorMultiply -6), _aim vectorAdd (_d vectorMultiply 1)] call _hit;
    if (_h isEqualTo []) exitWith { [] };
    private _p = _h select 0;
    [_p, _d, _p vectorAdd (_d vectorMultiply -10), (_p distance _aim) < 0.3]
};

private _all = [];   // [objIndex, landing, kind, expectCatch]
private _place = []; // [objIndex, feet, facing, expectFound, lip]
private _room = [0, 0];
{
    _x params ["_o", "_cls", "_target", "_kind"];
    private _oi = _forEachIndex;
    private _r = [];
    if (_kind in ["catch", "slope", "rock"]) then {
        isNil { _r = [_o] call _oracle };
        _r params ["_lips", "_cols", "_zb"];
        if (_kind == "rock" && { _lips isEqualTo [] }) then { _x set [3, "rock without lip"] };
        private _step = 1 max (ceil ((count _lips) / 24));
        ["oracle", _cls, "lips", count _lips, str (_lips apply { (round ((((_x select 0) select 2) - _zb) * 10)) / 10 })] call _log;
        {
            if (_forEachIndex mod _step == 0) then {
                _x params ["_l", "_u"];
                private _in = _u vectorMultiply -1;
                if ([_l, _u] call SPK_fnc_room) then { _room set [0, (_room select 0) + 1] };
                _room set [1, (_room select 1) + 1];
                {
                    _x params ["_back", "_kindA", "_pitches"];
                    private _p = _l vectorAdd (_u vectorMultiply -_back);
                    private _t = [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -0.3]] call _hit;
                    if (_t isNotEqualTo [] && { abs (((_t select 0) select 2) - (_l select 2)) < 0.2 }) then {
                        private _aim = _t select 0;
                        {
                            private _pi = _x;
                            { private _a = [_aim, _in, _x, _pi] call _approach; if (_a isNotEqualTo [] && { _a select 3 }) then { _all pushBack [_oi, _a, _kindA, true] } } forEach [-45, 0, 45];
                        } forEach _pitches;
                        if (_back > 0.5 && { _back < 0.7 }) then {
                            { _place pushBack [_oi, _aim, ((_u select 0) atan2 (_u select 1)) + _x, true, _l] } forEach [0, -40, 40];
                        };
                    };
                } forEach [[0.3, "top near lip", [-15, -45, -80]], [1.5, "top 1.5 m in", [-15, -45, -80]], [0.6, "", []]];
                // The face just below the lip.
                private _fa = _l vectorAdd (_u vectorMultiply 1.0) vectorAdd [0, 0, -0.3];
                private _fh = [_fa, _fa vectorAdd (_u vectorMultiply -2)] call _hit;
                if (_fh isNotEqualTo [] && { ((_fh select 1) vectorDotProduct _u) > 0.5 }) then {
                    { private _pi = _x; { private _a = [_fh select 0, _in, _x, _pi] call _approach; if (_a isNotEqualTo [] && { _a select 3 }) then { _all pushBack [_oi, _a, "face 0.3 m below lip", true] } } forEach [-45, 0, 45] } forEach [15, 0];
                };
            };
        } forEach _lips;
        // Flat wall face: faces whose nearest lip above in the column is more than the catch height plus
        // 0.5 m up, or none; three per column, spread up the face.
        {
            _x params ["_u", "_prof", "_colLips"];
            private _in = _u vectorMultiply -1;
            // A flat face: from the point up to the catch height plus 0.5 m, every ray hits a face that faces
            // out, within 0.15 m of the same depth.
            private _k = ceil (((SPK_cfg get "faceH") + 0.5) / 0.05);
            private _isFace = { params ["_e", "_d0"]; (_e select 1) >= 0 && { abs ((_e select 1) - _d0) < 0.15 } && { (((_e select 2) select 1) vectorDotProduct _u) > 0.7 } };
            private _faces = [];
            for "_i" from 0 to ((count _prof) - 1 - _k) do {
                private _e = _prof select _i;
                if ((_e select 0) > (_zb + 0.4) && { [_e, _e select 1] call _isFace }) then {
                    private _flat = true;
                    for "_j" from 1 to _k do { if !([_prof select (_i + _j), _e select 1] call _isFace) exitWith { _flat = false } };
                    if (_flat) then { _faces pushBack _e };
                };
            };
            private _n = count _faces;
            if (_n > 0) then {
                {
                    private _fp = ((_faces select (floor (_x * (_n - 1)))) select 2) select 0;
                    { private _pi = _x; { private _a = [_fp, _in, _x, _pi] call _approach; if (_a isNotEqualTo [] && { _a select 3 }) then { _all pushBack [_oi, _a, "flat wall face", false] } } forEach [-45, 0, 45] } forEach [15, 0, -30];
                    // Open ground at the foot of the face.
                    private _g = _fp vectorAdd (_u vectorMultiply 0.6);
                    _g set [2, getTerrainHeightASL _g];
                    { private _a = [_g, _in, 0, _x] call _approach; if (_a isNotEqualTo [] && { _a select 3 }) then { _all pushBack [_oi, _a, "open ground at the foot", false] } } forEach [-30, -70];
                } forEach [0.1, 0.5, 0.9];
            };
        } forEach _cols;
    };
    if (_kind in ["slope", "host"]) then {
        // Slopes: a grid from above; host objects: approaches from eight sides at three heights and the top.
        (boundingBoxReal _o) params ["_mn", "_mx"];
        for "_gx" from -0.4 to 0.41 step 0.2 do {
            for "_gy" from -0.4 to 0.41 step 0.2 do {
                private _p = _o modelToWorldWorld [(_mx select 0) * _gx * 2, (_mx select 1) * _gy * 2, (_mx select 2) + 1];
                private _t = [_p, _p vectorAdd [0, 0, -((_mx select 2) - (_mn select 2)) - 2]] call _hit;
                if (_t isNotEqualTo []) then {
                    private _nz = (_t select 1) select 2;
                    if (_kind == "host" || { _nz < 0.8 && { _nz > 0.2 } }) then {
                        { private _a = [_t select 0, [sin _x, cos _x, 0], 0, -50] call _approach; if (_a isNotEqualTo [] && { _a select 3 }) then { _all pushBack [_oi, _a, ["top", "slope"] select (_kind == "slope"), false] } } forEach [0, 90, 180, 270];
                        if (_kind == "slope" || { _o isKindOf "AllVehicles" }) then {
                            { _place pushBack [_oi, _t select 0, _x, false, []] } forEach [0, 90, 180, 270];
                        };
                    };
                };
            };
        };
        if (_kind == "host") then {
            private _c = _o modelToWorldWorld [0, 0, 0];
            private _zb = getTerrainHeightASL _c;
            private _hh = ((_o modelToWorldWorld [0, 0, _mx select 2]) select 2) - _zb;
            {
                private _yaw = _x;
                private _in = [-(sin _yaw), -(cos _yaw), 0];
                {
                    private _aim = [_c select 0, _c select 1, _zb + _hh * _x];
                    { private _a = [_aim, _in, 0, _x] call _approach; if (_a isNotEqualTo []) then { _all pushBack [_oi, _a, "side", false] } } forEach [10, 0, -30];
                } forEach [0.25, 0.5, 0.85];
            } forEach [0, 45, 90, 135, 180, 225, 270, 315];
        };
    };
} forEach _objs;
// Open ground away from every object.
for "_gx" from 1500 to 1600 step 20 do {
    private _g = [_gx, 1900, getTerrainHeightASL [_gx, 1900]];
    { private _pi = _x; { private _a = [_g, [sin _x, cos _x, 0], 0, _pi] call _approach; if (_a isNotEqualTo []) then { _all pushBack [-1, _a, "open ground", false] } } forEach [0, 120, 240] } forEach [-20, -50, -85];
    { _place pushBack [-1, _g, _x, false, []] } forEach [0, 180];
};
["landings", count _all, "placements", count _place, "room clear", _room select 0, "of", _room select 1, "seconds", round (diag_tickTime - _t0)] call _log;

// ---- Trace: with a file spk_debug.sqf in the mission, which returns [[touched, arrival], ...], each nearest
// landing is decided once with every ray it casts logged, and the run ends there.
if (fileExists "spk_debug.sqf") exitWith {
    {
        _x params ["_pt", "_dir"];
        private _best = _all select 0;
        { if ((((_x select 1) select 0) distance _pt) + (((_x select 1) select 1) distance _dir) < ((((_best select 1) select 0) distance _pt) + (((_best select 1) select 1) distance _dir))) then { _best = _x } } forEach _all;
        (_best select 1) params ["_p", "_d", "_origin"];
        SPK_trace = [];
        private _r = [_p, _d, _origin] call SPK_fnc_findEdge;
        ["trace", _best select 2, str (_p apply { round (_x * 100) / 100 }), str (_d apply { round (_x * 100) / 100 }), str (_r select [0, 3])] call _log;
        { ["ray", str _x] call _log } forEach SPK_trace;
        SPK_trace = nil;
    } forEach (call compile preprocessFileLineNumbers "spk_debug.sqf");
    [true] call compile preprocessFileLineNumbers "agh_done.sqf";
};

// ---- Decide ---------------------------------------------------------------------------------------------
// [label, reps] call _decide: every landing and placement with the current SPK_cfg; returns
// [landing ok, landing n, placement ok, placement n, failures by object, max ms landing, max ms placement, decisions].
private _decide = {
    params ["_label", "_reps", ["_detail", false]];
    private _okL = 0; private _okP = 0;
    private _fails = createHashMap;
    private _maxL = 0; private _maxP = 0; private _sumL = 0;
    private _sig = [];
    {
        _x params ["_oi", "_a", "_ak", "_exp"];
        _a params ["_p", "_d", "_origin", "_onAim"];
        private _res = [];
        private _ms = 0;
        isNil {
            private _t = diag_tickTime;
            for "_k" from 1 to _reps do { _res = [_p, _d, _origin] call SPK_fnc_findEdge };
            _ms = (diag_tickTime - _t) * 1000 / _reps;
        };
        _maxL = _maxL max _ms; _sumL = _sumL + _ms;
        _sig pushBack ([0, 1] select (_res select 0));
        if ((_res select 0) isEqualTo _exp) then { _okL = _okL + 1 } else {
            private _key = [str _oi, (_objs select _oi) select 1] select (_oi >= 0);
            private _l = _fails getOrDefault [_key, [], true];
            _l pushBack [_ak, ["miss", "catch"] select (_res select 0), _res select 1, _onAim, (_p apply { round (_x * 100) / 100 }), (_d apply { round (_x * 100) / 100 })];
        };
    } forEach _all;
    {
        _x params ["_oi", "_f", "_facing", "_exp", "_l"];
        private _res = [];
        private _ms = 0;
        isNil {
            private _t = diag_tickTime;
            for "_k" from 1 to _reps do { _res = [_f, _facing] call SPK_fnc_findEdgeTop };
            _ms = (diag_tickTime - _t) * 1000 / _reps;
        };
        _maxP = _maxP max _ms;
        _sig pushBack ([0, 1] select (_res select 0));
        private _good = (_res select 0) isEqualTo _exp && { !_exp || { ((_res select 2) distance2D _l) < 1.6 } };
        if (_good) then { _okP = _okP + 1 } else {
            private _key = "place " + ([str _oi, (_objs select _oi) select 1] select (_oi >= 0));
            (_fails getOrDefault [_key, [], true]) pushBack [["miss", "found"] select (_res select 0), _res select 1, (_f apply { round (_x * 100) / 100 }), round _facing];
        };
    } forEach _place;
    [_label, "landings", _okL, "of", count _all, "placements", _okP, "of", count _place,
        "maxMsLanding", (round (_maxL * 1000)) / 1000, "meanMsLanding", (round (_sumL / (1 max count _all) * 1000)) / 1000,
        "maxMsPlacement", (round (_maxP * 1000)) / 1000, "sig", _sig call _hash] call _log;
    if (_detail) then {
        {
            // Each object's wrong decisions by kind of aim, decision and reason, with two examples of each.
            private _hist = createHashMap;
            { private _k = str (_x select [0, 3]); (_hist getOrDefault [_k, [], true]) pushBack (_x select [3, 3]) } forEach _y;
            private _obj = _x;
            { [_label, "fail", _obj, _x, count _y, str (_y select [0, 2])] call _log } forEach _hist;
        } forEach _fails;
    };
    [_okL == count _all && { _okP == count _place }, _maxL, _maxP]
};

// Per object, with the default values and the GEOM/VIEW pair: the bar.
private _perObject = {
    private _allOk = true;
    {
        _x params ["_o", "_cls", "_target", "_kind"];
        private _oi = _forEachIndex;
        private _ls = _all select { (_x select 0) == _oi };
        private _ps = _place select { (_x select 0) == _oi };
        private _okC = { private _r = [(_x select 1) select 0, (_x select 1) select 1, (_x select 1) select 2] call SPK_fnc_findEdge; (_r select 0) isEqualTo (_x select 3) } count _ls;
        private _okP = { private _r = [_x select 1, _x select 2] call SPK_fnc_findEdgeTop; (_r select 0) isEqualTo (_x select 3) && { !(_x select 3) || { ((_r select 2) distance2D (_x select 4)) < 1.6 } } } count _ps;
        private _ok = _okC == count _ls && { _okP == count _ps };
        if (_kind == "rock without lip") then { ["object", _cls, _target, _kind, "landings", _okC, "of", count _ls] call _log } else {
            _allOk = _allOk && _ok;
            diag_log text format ["AGH_CHECK|spk03-%1|%2|%3 (%4): landings %5 of %6 right, placements %7 of %8 right", _cls, ["FAIL", "PASS"] select _ok, _target, _kind, _okC, count _ls, _okP, count _ps];
        };
    } forEach _objs;
    private _okG = { (_x select 0) == -1 && { private _r = [(_x select 1) select 0, (_x select 1) select 1, (_x select 1) select 2] call SPK_fnc_findEdge; !(_r select 0) } } count _all;
    private _nG = { (_x select 0) == -1 } count _all;
    diag_log text format ["AGH_CHECK|spk03-open-ground|%1|landings %2 of %3 miss", ["FAIL", "PASS"] select (_okG == _nG), _okG, _nG];
    _allOk && { _okG == _nG }
};
private _barOk = false;
isNil { _barOk = call _perObject };
(["GEOM/VIEW default", 20, true] call _decide) params ["_okDefault", "_maxL", "_maxP"];
diag_log text format ["AGH_CHECK|spk03-cost|%1|maxMsLanding=%2 maxMsPlacement=%3 (PERF-06: under 1 and 5)", ["FAIL", "PASS"] select (_maxL < 1 && { _maxP < 5 }), _maxL, _maxP];

// A file spk_quick.sqf in the mission skips them, for trying the finder out.
if (!fileExists "spk_quick.sqf") then {
// Every LOD pair the game offers, and each value's margin, with the GEOM/VIEW pair.
{
    SPK_cfg set ["lod1", _x select 0]; SPK_cfg set ["lod2", _x select 1];
    [format ["LOD %1/%2", _x select 0, _x select 1], 1, false] call _decide;
} forEach [["VIEW", "GEOM"], ["FIRE", "GEOM"], ["PHYSX", "GEOM"], ["ROADWAY", "GEOM"], ["GEOM", "NONE"]];
SPK_cfg set ["lod1", "GEOM"]; SPK_cfg set ["lod2", "VIEW"];
{
    _x params ["_k", "_v"];
    private _was = SPK_cfg get _k;
    SPK_cfg set [_k, _v];
    [format ["%1=%2", _k, _v], 1, false] call _decide;
    SPK_cfg set [_k, _was];
} forEach [["topN", 0.7], ["topN", 0.9], ["depth", 0.05], ["depth", 0.3], ["drop", 1.0], ["drop", 2.5],
    ["faceH", 0.5], ["faceH", 1.5], ["drag", 1.0], ["drag", 5.0]];

};
["verdict", ["FAIL", "PASS"] select (_barOk && _okDefault), "seconds", round (diag_tickTime - _t0)] call _log;
[true] call compile preprocessFileLineNumbers "agh_done.sqf";
