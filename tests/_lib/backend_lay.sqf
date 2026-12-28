// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the laid rope of SPK-07 (docs/milestones/m14.md, "SPK-07"). Compiled on every machine as
// skd_lib_backend_lay; `call skd_lib_backend_lay` defines bk_lay on the machine that calls it and returns it, a
// HashMap of code. The helpers marked "body" call skd_fnc_* functions and run only in a check's body; every other
// helper runs on any machine, inside code sent there.

bk_lay = createHashMapFromArray [
    // Every target ROPE-03 names, and those SPK-07 step 4 adds: [class, target].
    ["targets", [
        ["Land_i_Shop_01_V1_F", "flat roof"],
        ["Land_i_House_Big_02_V1_F", "balcony"],
        ["Land_Cargo_HQ_V1_F", "roof with a parapet"],
        ["Land_i_Stone_HouseBig_V1_F", "pitched roof"],
        ["Land_i_House_Small_01_V1_F", "pitched roof"],
        ["Land_i_House_Big_01_V1_F", "sill"],
        ["Land_Mil_WallBig_4m_F", "compound wall"],
        ["Land_CncWall4_F", "compound wall"],
        ["Land_Wall_Tin_4", "wall under 0.2 m"],
        ["Land_Cargo_Tower_V1_F", "railing"],
        ["Land_New_WiredFence_5m_F", "wire fence"],
        ["Land_Cargo20_military_green_F", "container"],
        ["Land_Cargo_Patrol_V1_F", "tower on legs"],
        ["Land_BluntRock_wallH", "rock cliff"],
        ["Land_SharpRock_monolith", "rock cliff"],
        ["Land_StoneSharp_wall", "rock cliff"],
        ["Land_BluntRock_spike", "rock cliff"],
        ["Land_VR_Slope_01_F", "slope"]
    ]],

    // --- on any machine -----------------------------------------------------------------------------

    // [from, to] call ray: the first surface as the mod's own rays meet it, or []: [pos, normal, object, parent, ...]. A
    // rope or a hook this machine draws meets a ray too, and is no surface: it is looked past.
    ["ray", {
        params ["_a", "_b", ["_lod", "GEOM"]];
        private _hit = (lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, _lod, "VIEW"]) param [0, []];
        private _drawn = { !isNull (_this select 2) && { ((getModelInfo (_this select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"] } };
        if (_hit isNotEqualTo [] && { _hit call _drawn }) then {
            private _all = lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 32, _lod, "VIEW"];
            _hit = _all param [_all findIf { !(_x call _drawn) }, []];
        };
        _hit
    }],

    // [cases, options] call port: the cases of SPK-07-port through the mod's functions. Returns [[worst gap of the
    // simplified, taut and laid corners as lines, both ways, and of the length left over, m], [[case, what is wrong]],
    // [mean ms of simplify, lip, taut, length, climbs, mean corners]].
    ["port", {
        params ["_cases", "_o"];
        private _gap = {
            params ["_p", "_q"];
            private _worst = 0;
            {
                _x params ["_a", "_b"];
                {
                    _x params ["_s", "_h"];
                    private _near = 1e9;
                    for "_i" from 0 to ((count _b - 2) max 0) do {
                        (_b select _i) params ["_as", "_ah"];
                        (_b select ((_i + 1) min (count _b - 1))) params ["_bs", "_bh"];
                        private _ds = _bs - _as;
                        private _dh = _bh - _ah;
                        private _l = _ds * _ds + _dh * _dh;
                        private _u = if (_l < 1e-12) then { 0 } else { 0 max ((((_s - _as) * _ds + (_h - _ah) * _dh) / _l) min 1) };
                        _near = _near min sqrt ((_s - _as - _ds * _u) ^ 2 + (_h - _ah - _dh * _u) ^ 2);
                    };
                    _worst = _worst max _near;
                } forEach _a;
            } forEach [[_p, _q], [_q, _p]];
            _worst
        };
        private _worst = [0, 0, 0, 0];
        private _wrong = [];
        private _ms = [0, 0, 0, 0, 0, 0];
        {
            private _n = _forEachIndex;
            _x params ["_in", "_length", "_corners", "_lip", "_taut", "_laid", "_spare", "_climbs"];
            isNil {
                private _keep = _in apply { false };
                _keep set [0, true];
                _keep set [count _in - 1, true];
                private _t = diag_tickTime;
                private _st = [_in, _keep, [[0, count _in - 1]], [], _o get "tolerance"];
                while { (_st select 2) isNotEqualTo [] || { (_st select 3) isNotEqualTo [] } } do { [_st, 30] call agh_fnc_laySimplify };
                private _c = [];
                { if (_x) then { _c pushBack (_in select _forEachIndex) } } forEach _keep;
                private _t1 = diag_tickTime;
                private _myLip = [_c, _o] call agh_fnc_layLip;
                private _t2 = diag_tickTime;
                private _pull = [+_c, _o get "standDepth", _o get "bridge"];
                while { (_pull param [3, 0]) < 3 } do { [_pull, 12] call agh_fnc_layTaut };
                private _myTaut = _pull select 0;
                private _t3 = diag_tickTime;
                private _back = +_myTaut;
                reverse _back;
                ([_back, _length] call agh_fnc_layLength) params ["_myLaid", "_mySpare"];
                private _t4 = diag_tickTime;
                private _myClimbs = [_myLaid] call agh_fnc_layClimbs;
                private _t5 = diag_tickTime;
                { _ms set [_forEachIndex, (_ms select _forEachIndex) + _x * 1000 / count _cases] } forEach [_t1 - _t, _t2 - _t1, _t3 - _t2, _t4 - _t3, _t5 - _t4, (count _c) / 1000];
                private _gaps = [[_c, _corners] call _gap, [_myTaut, _taut] call _gap, [_myLaid, _laid] call _gap, abs (_mySpare - _spare)];
                { _worst set [_forEachIndex, (_worst select _forEachIndex) max _x] } forEach _gaps;
                if (_myLip != _lip) then { _wrong pushBack [_n, "lip", _myLip, _lip] };
                if (_myClimbs isNotEqualTo _climbs) then { _wrong pushBack [_n, "climbs", _myClimbs, _climbs] };
                if ([count _c, count _myTaut, count _myLaid] isNotEqualTo [count _corners, count _taut, count _laid]) then {
                    _wrong pushBack [_n, "corners", [count _c, count _myTaut, count _myLaid], [count _corners, count _taut, count _laid]];
                };
            };
        } forEach _cases;
        [_worst, _wrong, _ms]
    }],

    // [object] call lips: the object's lips by brute force, independently of the trace, as [lip ASL, outward direction]:
    // level rays every 0.05 m up three columns of each of its four sides; a lip is where the face a ray meets ends or
    // steps back 0.1 m or more with a level surface 0.03 m behind it, and nothing within the drop of ROPE-03 under a
    // point 0.1 m out. Of each side, up to two, of different heights, the highest and the lowest.
    ["lips", {
        params ["_o"];
        private _ray = bk_lay get "ray";
        (boundingBoxReal _o) params ["_mn", "_mx"];
        private _c = _o modelToWorldWorld (((_mn vectorAdd _mx) vectorMultiply 0.5));
        private _ground = getTerrainHeightASL _c;
        private _top = ((_o modelToWorldWorld [0, 0, _mx select 2]) select 2) + 0.3;
        private _out = [];
        {
            private _u = _x;
            private _v = [_u select 1, -(_u select 0), 0];
            private _eu = abs (((_mx vectorDiff _mn) vectorDotProduct _u) / 2);
            private _ev = abs (((_mx vectorDiff _mn) vectorDotProduct _v) / 2);
            private _found = [];
            {
                private _base = (_c vectorAdd (_v vectorMultiply (_x * _ev))) vectorAdd (_u vectorMultiply (_eu + 1));
                private _was = -1;
                private _z = _ground + 0.5;
                while { _z < _top } do {
                    private _from = [_base select 0, _base select 1, _z];
                    private _hit = [_from, _from vectorAdd (_u vectorMultiply (-(_eu + 1)))] call _ray;
                    private _d = if (_hit isEqualTo []) then { 1e3 } else { _from distance (_hit select 0) };
                    if (_was >= 0 && { _was < 1e3 } && { _d > _was + 0.1 }) then {
                        private _in = _from vectorAdd (_u vectorMultiply (-(_was + 0.03)));
                        private _level = [_in vectorAdd [0, 0, 0.02], _in vectorAdd [0, 0, -0.25]] call _ray;
                        if (_level isNotEqualTo [] && { ((_level select 1) select 2) >= 0.7 }) then {
                            private _off = _from vectorAdd (_u vectorMultiply (-(_was - 0.1)));
                            private _h = (_level select 0) select 2;
                            private _under = [_off, _off vectorAdd [0, 0, -1.5]] call _ray;
                            if (_h - _ground > 1.5 && { _under isEqualTo [] || { _h - ((_under select 0) select 2) >= 1.5 } }) then {
                                _found pushBack [_h, (_from vectorAdd (_u vectorMultiply (-_was))) select [0, 2], _u];
                            };
                        };
                    };
                    _was = _d;
                    _z = _z + 0.05;
                };
            } forEach [0, -0.55, 0.45];
            _found sort false;
            if (_found isNotEqualTo []) then {
                private _use = [_found select 0];
                private _low = _found select -1;
                if ((_found select 0 select 0) - (_low select 0) > 0.5) then { _use pushBack _low };
                { _x params ["_h", "_xy", "_u"]; _out pushBack [_xy + [_h], _u] } forEach _use;
            };
        } forEach [[0, -1, 0], [1, 0, 0], [0, 1, 0], [-1, 0, 0]];
        _out
    }],

    // [object] call throws: the throws at it (SPK-07 step 4), the same every time: at each lip, head on and at 30 and 60
    // degrees to both sides, from 10 m back at eye height, at the face 0.3 m under the lip, onto the top 0.4 m and
    // 1.5 m in, and over the object to the ground 3 m past it. An object with no lip, a fence or a rough rock, is thrown
    // at from its four sides half way up and near its top instead. Each is [origin, aim, high arc, what, lip index, yaw].
    ["throws", {
        params ["_o"];
        private _lips = [_o] call (bk_lay get "lips");
        (boundingBoxReal _o) params ["_mn", "_mx"];
        private _c = _o modelToWorldWorld ((_mn vectorAdd _mx) vectorMultiply 0.5);
        private _ground = getTerrainHeightASL _c;
        private _high = (_o modelToWorldWorld [0, 0, _mx select 2]) select 2;
        private _deep = vectorMagnitude [(_mx select 0) - (_mn select 0), (_mx select 1) - (_mn select 1), 0];
        private _bare = _lips isEqualTo [];
        if (_bare) then {
            {
                private _e = abs (((_mx vectorDiff _mn) vectorDotProduct _x) / 2);
                _lips pushBack [((_c vectorAdd (_x vectorMultiply _e)) select [0, 2]) + [_high], _x];
            } forEach [[0, -1, 0], [1, 0, 0], [0, 1, 0], [-1, 0, 0]];
        };
        private _out = [];
        {
            _x params ["_lip", "_u"];
            private _n = _forEachIndex;
            {
                private _yaw = _x;
                private _w = [(_u select 0) * cos _yaw - (_u select 1) * sin _yaw, (_u select 0) * sin _yaw + (_u select 1) * cos _yaw, 0];
                private _from = _lip vectorAdd (_w vectorMultiply 10);
                _from set [2, _ground + 1.6];
                private _in = { _lip vectorAdd (_w vectorMultiply -_this) };
                private _past = _lip vectorAdd (_w vectorMultiply -(_deep + 3));
                _past set [2, _ground];
                private _half = +_lip;
                _half set [2, (_ground + _high) / 2];
                {
                    _x params ["_what", "_aim", "_up"];
                    _out pushBack [_from, _aim, _up, _what, _n, _yaw];
                } forEach ([[
                    ["face", _lip vectorAdd [0, 0, -0.3], false],
                    ["top 0.4", 0.4 call _in, true],
                    ["top 1.5", 1.5 call _in, true],
                    ["over", _past, true]
                ], [
                    ["half way up", _half, false],
                    ["near the top", _lip vectorAdd [0, 0, -0.15], false],
                    ["over", _past, true]
                ]] select _bare);
            } forEach [0, 30, -30, 60, -60];
        } forEach _lips;
        _out
    }],

    // [origin, flight] call runsOn: whether something higher than the catch height stands between the touch of a flight
    // (fly) and the lip, so that ROPE-03 sees no edge there: a level ray 1.06 m above the touch, for a face from 0.5 m
    // out to 0.1 m behind it, as a face that runs on does; for a top from the touch 3 m back toward the thrower, the
    // catch depth, as a hook is dragged over nothing higher.
    ["runsOn", {
        params ["_from", "_f"];
        _f params ["_at", "_n"];
        private _p = _at vectorAdd [0, 0, 1.06];
        private _ends = if (abs (_n select 2) > 0.7) then {
            private _w = _from vectorDiff _at;
            _w set [2, 0];
            [_p, _p vectorAdd ((vectorNormalized _w) vectorMultiply 3)]
        } else {
            private _flat = vectorNormalized [_n select 0, _n select 1, 0];
            [_p vectorAdd (_flat vectorMultiply 0.5), _p vectorAdd (_flat vectorMultiply -0.1)]
        };
        (_ends call (bk_lay get "ray")) isNotEqualTo []
    }],

    // [origin, aim, lip] call realLip: whether a rock's lip (lips) is a real one, which ROPE-03 holds the rock cliff to:
    // where the flight crosses it a top, level by the top-normal setting, reaches the top-depth setting back at the
    // lip's height, and nothing lies within the drop setting below it 0.3 m out.
    ["realLip", {
        params ["_from", "_aim", "_l"];
        _l params ["_lip", "_u"];
        private _down = { params ["_d"]; private _p = _lip vectorAdd (_u vectorMultiply _d); [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -agh_edgeDrop]] call (bk_lay get "ray") };
        private _back = [[-0.03] call _down, [-agh_edgeTopDepth] call _down];
        private _level = _back findIf { _x isEqualTo [] || { ((_x select 1) select 2) < agh_edgeTopNormal } || { abs (((_x select 0) select 2) - (_lip select 2)) > 0.1 } };
        _level < 0 && { ([0.3] call _down) isEqualTo [] }
    }],

    // [origin, aim, high] call fly: the flight of a hook thrown at 14 m/s, or fired at 31.3 m/s where a throw does not
    // reach, onto the aim, on its low or its high arc, cast by rays of 1/60 s on the geometry a projectile meets.
    // Returns [touchedASL, normal, arrival, object, speed], or [] for a flight that meets nothing.
    ["fly", {
        params ["_o", "_aim", "_up"];
        private _g = 9.8066;
        private _d = _o distance2D _aim;
        private _h = (_aim select 2) - (_o select 2);
        private _v = 14;
        private _disc = _v ^ 4 - _g * (_g * _d * _d + 2 * _h * _v * _v);
        if (_disc < 0) then { _v = 31.3; _disc = _v ^ 4 - _g * (_g * _d * _d + 2 * _h * _v * _v) };
        if (_disc < 0) exitWith { [] };
        private _a = atan ((_v * _v + ([-1, 1] select _up) * sqrt _disc) / (_g * _d));
        private _dir = _aim vectorDiff _o;
        _dir set [2, 0];
        _dir = vectorNormalized _dir;
        private _vel = (_dir vectorMultiply (_v * cos _a)) vectorAdd [0, 0, _v * sin _a];
        private _at = { (_o vectorAdd (_vel vectorMultiply _this)) vectorAdd [0, 0, -_g / 2 * _this * _this] };
        private _p = _o;
        private _out = [];
        for "_i" from 1 to 900 do {
            private _t = _i / 60;
            private _q = _t call _at;
            private _hit = [_p, _q, "FIRE"] call (bk_lay get "ray");
            if (_hit isNotEqualTo []) exitWith {
                private _tt = _t - 1 / 60 + (_p distance (_hit select 0)) / (_p distance _q) / 60;
                _out = [_hit select 0, _hit select 1, _vel vectorAdd [0, 0, -_g * _tt], _hit select 2, _v];
            };
            _p = _q;
        };
        _out
    }],

    // [touchedASL, normal] call restAt: where a missed hook comes to rest, computed: it falls straight from 0.15 m out,
    // and goes on down a surface steeper than 45 degrees.
    ["restAt", {
        params ["_at", "_n"];
        private _ray = bk_lay get "ray";
        private _p = _at vectorAdd (_n vectorMultiply 0.15);
        for "_i" from 1 to 60 do {
            private _hit = [_p, _p vectorAdd [0, 0, -100]] call _ray;
            if (_hit isEqualTo []) exitWith {};
            _p = (_hit select 0) vectorAdd [0, 0, 0.02];
            private _m = _hit select 1;
            if ((_m select 2) > 0.7) exitWith {};
            private _flat = vectorNormalized [_m select 0, _m select 1, 0];
            private _q = _p vectorAdd (_flat vectorMultiply 0.3);
            if (([_p vectorAdd [0, 0, 0.1], _q vectorAdd [0, 0, 0.1]] call _ray) isNotEqualTo []) exitWith {};
            _p = _q vectorAdd [0, 0, 0.1];
        };
        _p
    }],

    // [origin, flight, spacing, budget] call lay: the rope of a computed flight (fly) through the mod's own
    // agh_fnc_layAdvance, budget units at a time, all at once. Returns [landing, ms, each turn as [what it began on, units, ms]].
    ["lay", {
        params ["_o", "_f", "_spacing", ["_budget", 4]];
        _f params ["_at", "_n", "_v", "_obj"];
        private _l = [_o, _at, _n, _v, _obj, [_spacing, 30] call agh_fnc_layOptions] call agh_fnc_layLanding;
        private _ms = 0;
        private _turns = [];
        while { (_l get "stage") isNotEqualTo "done" && { count _turns < 2000 } } do {
            if ((_l get "stage") isEqualTo "fall") then {
                _l set ["rest", [_at, _n] call (bk_lay get "restAt")];
                _l set ["stage", "trace"];
            };
            private _on = (_l get "trace") getOrDefault ["phase", _l get "stage"];
            private _t = (diag_codePerformance [{ bk_layTook = _this call agh_fnc_layAdvance }, [_l, _budget], 1]) select 0;
            _ms = _ms + _t;
            _turns pushBack [_on, bk_layTook, _t];
        };
        [_l, _ms, _turns]
    }],

    // [corners ASL, past] call through: where a laid rope passes through something, by rays both ways apart from the
    // trace. Each straight of the rope is looked at in pieces of at most 0.5 m, 0.12 m short of its ends: raised 0.07 m
    // and 0.15 m, where both are to be clear, or, for one steeper than 45 degrees, moved 0.1 m to
    // each side along and across the throw, where one side clear is enough, as the others can lie in what it hangs on. Each piece that is not clear is [where, object, model, thickness between
    // the two rays' surfaces or -1, looked past by the trace as nothing that holds a rope].
    ["through", {
        params ["_c", "_past", ["_lod", "GEOM"]];
        private _ray = bk_lay get "ray";
        private _out = [];
        for "_i" from 1 to (count _c - 1) do {
            private _a = _c select (_i - 1);
            private _b = _c select _i;
            private _len = _a distance _b;
            if (_len < 0.3) then { continue };
            private _u = vectorNormalized (_b vectorDiff _a);
            private _s = _a vectorAdd (_u vectorMultiply 0.12);
            _len = _len - 0.24;
            private _off = [[0, 0, 0.07], [0, 0, 0.15]];
            private _either = abs (_u select 2) > 0.7071;
            if (abs (_u select 2) > 0.7071) then {
                private _w = (_c select 0) vectorDiff (_c select -1);
                _w set [2, 0];
                _w = (if (vectorMagnitude _w < 0.01) then { [0, 1, 0] } else { vectorNormalized _w }) vectorMultiply 0.1;
                _off = [_w, _w vectorMultiply -1, [_w select 1, -(_w select 0), 0], [-(_w select 1), _w select 0, 0]];
            };
            private _n = ceil (_len / 0.5);
            for "_k" from 0 to (_n - 1) do {
                private _p = _s vectorAdd (_u vectorMultiply (_len * _k / _n));
                private _q = _s vectorAdd (_u vectorMultiply (_len * (_k + 1) / _n));
                private _hits = [];
                {
                    private _f = [_p vectorAdd _x, _q vectorAdd _x, _lod] call _ray;
                    private _g = [_q vectorAdd _x, _p vectorAdd _x, _lod] call _ray;
                    if (_f isEqualTo [] && { _g isEqualTo [] }) then { if (_either) then { _hits = []; break } else { continue } };
                    private _h = [_f, _g] select (_f isEqualTo []);
                    private _thick = if (_f isEqualTo [] || { _g isEqualTo [] }) then { -1 } else { (_f select 0) distance (_g select 0) };
                    _hits = [_h select 0, _h select 2, if (isNull (_h select 2)) then { "terrain" } else { (getModelInfo (_h select 2)) select 0 }, _thick, (_h select 2) in _past];
                } forEach _off;
                if (_hits isNotEqualTo []) then { _out pushBack _hits };
            };
        };
        _out
    }],

    // [corners ASL, part] call facingOff: how far, in degrees, the facing the mod gave an upright part lies from the
    // normal of the wall it hangs on, found apart from the trace: at four heights 24 level rays through the rope from
    // 0.35 m out on every side, as the rope itself can lie a few millimetres inside an edge, and of those that begin in
    // the open the upright surface nearest the rope. Returns [the middle one of the four, the least one to any surface
    // within 0.1 m of the rope, as at a building's corner two faces are the wall it hangs on], or -1 where none meets a
    // wall.
    ["facingOff", {
        params ["_c", "_part"];
        _part params ["_i", "_j", "_facing"];
        private _ray = bk_lay get "ray";
        private _dirs = [];
        private _least = 180;
        {
            private _z = (((_c select _i) select 2) min ((_c select _j) select 2)) + _x * abs (((_c select _i) select 2) - ((_c select _j) select 2));
            private _p = [];
            for "_q" from (_i + 1) to _j do {
                private _a = _c select (_q - 1);
                private _b = _c select _q;
                if ((_z - (_a select 2)) * (_z - (_b select 2)) <= 0 && { abs ((_b select 2) - (_a select 2)) > 0.001 }) exitWith {
                    _p = _a vectorAdd ((_b vectorDiff _a) vectorMultiply ((_z - (_a select 2)) / ((_b select 2) - (_a select 2))));
                };
            };
            if (_p isEqualTo []) then { continue };
            private _best = [];
            private _near = 1;
            for "_k" from 0 to 23 do {
                private _w = [0.35 * sin (_k * 15), 0.35 * cos (_k * 15), 0];
                private _hit = [_p vectorAdd _w, _p vectorDiff _w] call _ray;
                if (_hit isNotEqualTo [] && { (_hit select 0) distance (_p vectorAdd _w) > 0.01 } && { abs ((_hit select 1) select 2) < 0.7 } && { (_hit select 0) distance _p < _near }) then {
                    _near = (_hit select 0) distance _p;
                    _best = _hit select 1;
                };
                if (_hit isNotEqualTo [] && { abs ((_hit select 1) select 2) < 0.7 } && { (_hit select 0) distance (_p vectorAdd _w) > 0.01 } && { (_hit select 0) distance _p < 0.1 }) then {
                    private _off = abs ((((_hit select 1) select 0) atan2 ((_hit select 1) select 1)) - _facing) % 360;
                    _least = _least min _off min (360 - _off);
                };
            };
            if (_best isNotEqualTo []) then {
                private _off = abs (((_best select 0) atan2 (_best select 1)) - _facing) % 360;
                _dirs pushBack (_off min (360 - _off));
            };
        } forEach [0.3, 0.5, 0.7, 0.95];
        if (_dirs isEqualTo []) exitWith { [-1, -1] };
        _dirs sort true;
        private _off = _dirs select floor ((count _dirs - 1) / 2);
        [_off, _least min _off]
    }],

    // [corners ASL] call bends: the angle the rope turns by at each corner, in degrees.
    ["bends", {
        params ["_c"];
        private _out = [];
        for "_i" from 1 to (count _c - 2) do {
            private _a = vectorNormalized ((_c select _i) vectorDiff (_c select (_i - 1)));
            private _b = vectorNormalized ((_c select (_i + 1)) vectorDiff (_c select _i));
            _out pushBack acos (-1 max ((_a vectorDotProduct _b) min 1));
        };
        _out
    }],

    // [unit, targetASL] call record, where the unit is local: keeps the path of the next hook that leaves the unit, a
    // throw's or the gun's, a point a frame from the third frame on, with the first surface it meets, in bk_flight:
    // [points ASL, origin, touched, normal, velocity]. The origin is the mod's own; with a target, for the gun, the
    // hook is turned a frame after it left, where it is, onto the low arc to it at agh_gunSpeed, and the origin is
    // that place, where its free flight begins.
    ["record", {
        params ["_u", ["_target", []]];
        bk_flight = [[], [], [], [], []];
        bk_flightAim = _target;
        _u addEventHandler ["FiredMan", {
            params ["_u", "", "", "", "", "", "_p"];
            _u removeEventHandler ["FiredMan", _thisEventHandler];
            _p addEventHandler ["HitPart", {
                params ["_p", "", "", "_pos", "_velocity", "_normal"];
                if ((bk_flight select 2) isEqualTo []) then {
                    bk_flight set [2, _pos];
                    bk_flight set [3, _normal];
                    bk_flight set [4, _velocity];
                };
            }];
            bk_flightFrame = diag_frameNo;
            [{
                params ["_p", "_h"];
                if (isNull _p || { (bk_flight select 2) isNotEqualTo [] }) exitWith { [_h] call CBA_fnc_removePerFrameHandler };
                if (diag_frameNo > bk_flightFrame && { bk_flightAim isNotEqualTo [] }) then {
                    private _o = getPosASL _p;
                    private _d = bk_flightAim vectorDiff _o;
                    private _y = _d select 2;
                    _d set [2, 0];
                    private _dx = vectorMagnitude _d;
                    private _v2 = agh_gunSpeed ^ 2;
                    private _a = atan ((_v2 - sqrt (_v2 ^ 2 - 9.81 * (9.81 * _dx * _dx + 2 * _y * _v2))) / (9.81 * _dx));
                    _p setVelocity (((vectorNormalized _d) vectorMultiply (agh_gunSpeed * cos _a)) vectorAdd [0, 0, agh_gunSpeed * sin _a]);
                    bk_flight set [1, _o];
                    bk_flightAim = [];
                };
                if (diag_frameNo < bk_flightFrame + 3) exitWith {};
                if ((bk_flight select 1) isEqualTo []) then { bk_flight set [1, (_p getVariable ["agh_throw", [0, 0, []]]) param [2, []]] };
                (bk_flight select 0) pushBack getPosASL _p;
            }, 0, _p] call CBA_fnc_addPerFrameHandler;
        }];
    }],

    // [flight] call arcOff: a recorded flight (record) against the arc the mod rebuilds from its two ends: [worst
    // distance, m, where along the throw, points, length of the throw, the arc].
    ["arcOff", {
        params ["_f"];
        _f params ["_pts", "_o", "_at", "", "_v"];
        private _arc = [_o, _at, _v] call agh_fnc_layArc;
        _arc params ["_span", "_h", "_m", "_k"];
        private _u = _at vectorDiff _o;
        _u set [2, 0];
        _u = vectorNormalized _u;
        private _worst = [0, 0];
        {
            private _r = _x vectorDiff _o;
            private _s = _r vectorDotProduct _u;
            private _side = abs ((_r select 0) * (_u select 1) - (_r select 1) * (_u select 0));
            private _d = _span - _s;
            private _slope = _m + 2 * _k * _d;
            private _up = ((_x select 2) - (_h - _d * (_m + _k * _d))) / sqrt (1 + _slope * _slope);
            private _off = sqrt (_side * _side + _up * _up);
            if (_off > (_worst select 0)) then { _worst = [_off, _s] };
        } forEach _pts;
        _worst + [count _pts, _span, _arc]
    }],

    // call clear, on the server: every laid rope and every landing in the queue goes, with the hooks still falling, and the
    // count is what is left.
    ["clear", {
        {
            private _h = _x getOrDefault ["holder", objNull];
            if (!isNull _h) then { deleteVehicle _h };
            agh_ropeCount = agh_ropeCount - 1;
        } forEach agh_lay_queue;
        agh_lay_queue = [];
        { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach ((allMissionObjects "agh_anchor") select { !isNil { _x getVariable "agh_corners" } });
        agh_ropeCount = agh_ropeCount max 0;
        publicVariable "agh_ropeCount";
    }],

    // [] call seenStart, on a machine with a player: until [] call seenStop, keeps for every frame what this machine shows of
    // the hooks thrown from now on (ROPE-11): [loose ropes, laid ropes, hooks], a hook being one drawn in flight, a falling
    // one or the one of a laid rope. seenStop returns each different reading in turn as [reading, frames], from the first
    // frame with a loose rope on.
    ["seenStart", {
        bk_seen = [];
        bk_seenOld = +agh_rope_list;
        bk_seenEh = addMissionEventHandler ["EachFrame", {
            private _new = agh_rope_list - bk_seenOld - [objNull];
            private _loose = values agh_loose;
            private _shows = { !isNull _x && { !isObjectHidden _x } };
            private _now = [
                { !isNull (_x get "rope") } count _loose,
                { !isNil { _x getVariable "agh_ropeDrawn" } } count _new,
                ({ (_x get "hook") call { !isNull _this && { !isObjectHidden _this } } } count _loose)
                    + (_shows count (nearestObjects [player, ["agh_hook_falling"], 200]))
                    + ({ private _h = (agh_rope_drawn getOrDefault [netId _x, [0, 0, 0, 0, 0, 0, objNull]]) select 6; !isNull _h && { !isObjectHidden _h } } count _new)
            ];
            if (bk_seen isEqualTo [] && { (_now select 0) == 0 }) exitWith {};
            if (bk_seen isNotEqualTo [] && { ((bk_seen select -1) select 0) isEqualTo _now }) then { private _e = bk_seen select -1; _e set [1, (_e select 1) + 1] } else { bk_seen pushBack [_now, 1] };
        }];
    }],
    ["seenStop", {
        removeMissionEventHandler ["EachFrame", bk_seenEh];
        +bk_seen
    }],

    // --- in the body ---------------------------------------------------------------------------------

    // [targets, y] call row (body): the targets in a row on VR, straight, with their simulation off, 30 m of open ground
    // between them. Returns them as [object, class, target]. The game's ambient animals are off until the check ends: a map
    // such as Altis has them, and after a minute or two of them the engine takes over 14 s to delete a building, longer
    // than the reset before the next check waits.
    ["row", {
        params ["_targets", ["_y", 2600], ["_x0", 1200], ["_gap", 30]];
        ["p1", { bk_layLife = environmentEnabled; enableEnvironment [false, bk_layLife select 1] }] call skd_fnc_on;
        [{ enableEnvironment bk_layLife }, [], "p1"] call skd_fnc_cleanup;
        private _px = _x0;
        private _objs = _targets apply {
            _x params ["_cls", "_target"];
            private _o = [_cls, [_px, _y + 100, getTerrainHeightASL [_px, _y + 100]], 0] call skd_fnc_create;
            (boundingBoxReal _o) params ["_mn", "_mx"];
            private _w = ((_mx select 0) - (_mn select 0)) max ((_mx select 1) - (_mn select 1));
            _px = _px + _w / 2 + _gap / 2;
            _o enableSimulationGlobal false;
            _o setDir 0;
            _o setPosATL [_px, _y, 0];
            _px = _px + _w / 2 + _gap / 2;
            [_o, _cls, _target]
        };
        ["server", { ((_this select 0) findIf { abs (((getPosATL _x) select 1) - (_this select 1)) > 1 }) == -1 }, "every target stands in the row", 10, [_objs apply { _x select 0 }, _y]] call skd_fnc_waitUntil;
        [{ ["server", { agh_lay_live = false; call (call skd_lib_backend_lay get "clear") }] call skd_fnc_on }, [], "server"] call skd_fnc_cleanup;
        _objs
    }],

    // [landings, seconds between them] call land: hands computed flights, [origin, flight], to the server's own decision
    // (agh_fnc_landingDecide) with the laid rope on, as reports of p1's throws, and waits until each has its rope.
    // Returns the landings.
    ["land", {
        params ["_flights", "_every", "_u"];
        private _was = agh_lay_live;
        agh_lay_live = true;
        bk_layLast = [];
        private _all = [];
        {
            _x params ["_o", "_f"];
            _f params ["_at", "_n", "_v", "_obj", "_speed"];
            private _next = time + _every;
            isNil { _all pushBack ([_u, "agh_hook_long", _o, _at, _n, _v, _o, _obj, "local", ["thrown", "gun"] select (_speed > agh_throwSpeed)] call agh_fnc_landingDecide) };
            if (_every > 0) then { waitUntil { time >= _next } };
        } forEach _flights;
        private _end = time + 25;
        waitUntil { agh_lay_queue isEqualTo [] || { time > _end } };
        agh_lay_live = _was;
        _all
    }],

    // call look (body): the scene of SPK-07's G7: nine targets in a row, each with ropes the server laid for computed
    // throws at it, drawn on p1; the laid rope stays on, so p1's own throws leave one too. On Altis, sp-altis-cba, the row
    // stands by the airfield of Molos. Returns [targets, landings].
    ["look", {
        private _use = ["Land_i_Shop_01_V1_F", "Land_i_House_Big_02_V1_F", "Land_Cargo_HQ_V1_F", "Land_i_Stone_HouseBig_V1_F", "Land_Mil_WallBig_4m_F", "Land_Cargo20_military_green_F", "Land_Cargo_Patrol_V1_F", "Land_Cargo_Tower_V1_F", "Land_BluntRock_wallH"];
        private _far = worldName == "Altis";
        private _objs = [(bk_lay get "targets") select { (_x select 0) in _use }, [2600, 24600] select _far, [1200, 26800] select _far, 22] call (bk_lay get "row");
        private _flights = [];
        {
            private _all = [_x select 0] call (bk_lay get "throws");
            // One hook just under a lip from the side p1 stands on, one on the top, and one thrown over, at a slant.
            {
                _x params ["_what", "_yaw"];
                private _i = _all findIf { (_x select 3) == _what && { (_x select 5) == _yaw } };
                if (_i >= 0) then {
                    (_all select _i) params ["_o", "_aim", "_up"];
                    private _f = [_o, _aim, _up] call (bk_lay get "fly");
                    if (_f isNotEqualTo []) then { _flights pushBack [_o, _f] };
                };
            } forEach [["face", 0], ["top 1.5", 30], ["over", -30], ["half way up", 0]];
        } forEach _objs;
        private _u = ["p1"] call skd_fnc_player;
        private _landings = [_flights, 0.15, _u] call (bk_lay get "land");
        agh_lay_live = true;
        [_objs, _landings]
    }]
];
bk_lay
