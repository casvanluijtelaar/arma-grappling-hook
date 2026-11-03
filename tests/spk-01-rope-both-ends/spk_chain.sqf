// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01 follow-up, the scripted rope: a chain of local simple objects of the engine's own rope segment
// model (\A3\Data_F\proxies\Rope\rope.p3d, 0.3 m long along its model z axis, its origin at one end),
// which every machine poses from the same inputs. Two ways of posing it:
// - "pose": straight from the top to the bottom, through the hands when a marker gives them, its spare
//   length a flat coil on the ground at the bottom. Computed afresh from the inputs, so the same anywhere.
// - "sim": the same pose as the start of a Verlet chain at a fixed 50 Hz step, pinned at the top and at
//   the hands, with a floor at the bottom; it swings as the hands move and sleeps once still.
// See README.md.

SPK_SEG = 0.3;
SPK_MODEL = "\A3\Data_F\proxies\Rope\rope.p3d";

// [polyline, length, step] call SPK_fnc_resample: points every step along the line, up to length.
SPK_fnc_resample = {
    params ["_line", "_len", "_step"];
    private _out = [_line # 0];
    private _want = _step; private _walked = 0;
    for "_i" from 0 to (count _line - 2) do {
        private _a = _line # _i; private _b = _line # (_i + 1);
        private _d = _a distance _b;
        while { _want <= (_walked + _d) min _len && { _d > 0 } } do {
            _out pushBack (_a vectorAdd ((_b vectorDiff _a) vectorMultiply ((_want - _walked) / _d)));
            _want = _want + _step;
        };
        _walked = _walked + _d;
        if (_walked >= _len) exitWith {};
    };
    _out
};

// [top, bottom, length, onGround, out, hands] call SPK_fnc_pose: the rope's points, SPK_SEG apart.
SPK_fnc_pose = {
    params ["_top", "_bot", "_len", "_ground", "_out", ["_hands", []]];
    private _line = [_top];
    if (_hands isNotEqualTo []) then { _line pushBack _hands };
    _line pushBack _bot;
    if (_ground) then {
        // The spare length: a flat spiral on the ground, starting at the bottom and coiling outward.
        private _r0 = 0.25; private _k = 0.045 / 6.2832;
        private _c = _bot vectorAdd (_out vectorMultiply _r0);
        private _a0 = (_out # 0) atan2 (_out # 1) + 180;
        private _phi = 0; private _len2 = 0;
        while { _len2 < _len + 1 } do {
            _phi = _phi + 0.2;
            private _r = _r0 + _k * _phi;
            private _ang = _a0 + _phi * 57.2958;
            private _p = [(_c # 0) + _r * sin _ang, (_c # 1) + _r * cos _ang, (_bot # 2) + 0.02];
            _len2 = _len2 + (_p distance (_line select -1));
            _line pushBack _p;
        };
    };
    [_line, _len, SPK_SEG] call SPK_fnc_resample
};

// [objects, points] call SPK_fnc_render: each object from one point to the next.
SPK_fnc_render = {
    params ["_objs", "_pts"];
    {
        private _a = _pts # _forEachIndex; private _b = _pts # (_forEachIndex + 1);
        private _up = vectorNormalized (_b vectorDiff _a);
        private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_up # 2) > 0.9);
        _x setVectorDirAndUp [vectorNormalized (_up vectorCrossProduct _side), _up];
        _x setPosWorld _a;
    } forEach _objs;
};

// [state] call SPK_fnc_simStep: one 20 ms Verlet step of a chain.
SPK_fnc_simStep = {
    params ["_s"];
    private _cur = _s get "P"; private _old = _s get "Q"; private _pins = _s get "pins"; private _fz = _s get "floorZ";
    private _gdt = [0, 0, -9.81 * 0.0004];
    private _moved = 0;
    {
        private _p = _x; private _v = (_p vectorDiff (_old # _forEachIndex)) vectorMultiply 0.98;
        _old set [_forEachIndex, _p];
        private _n = _p vectorAdd _v vectorAdd _gdt;
        if ((_n # 2) < _fz) then {
            _n set [2, _fz];
            // Ground friction: most of the sideways speed is lost.
            _old set [_forEachIndex, [(_n # 0) - (_v # 0) * 0.2, (_n # 1) - (_v # 1) * 0.2, _fz]];
        };
        _cur set [_forEachIndex, _n];
        _moved = _moved max (vectorMagnitude _v);
    } forEach _cur;
    private _seg = SPK_SEG; private _last = count _cur - 2;
    for "_it" from 1 to 3 do {
        { _x params ["_i", "_pos"]; _cur set [_i, _pos] } forEach _pins;
        for "_i" from 0 to _last do {
            private _a = _cur # _i; private _b = _cur # (_i + 1);
            private _d = _b vectorDiff _a; private _l = vectorMagnitude _d;
            if (_l > 1e-4) then {
                private _c = _d vectorMultiply (0.5 * (_l - _seg) / _l);
                _cur set [_i, _a vectorAdd _c];
                _cur set [_i + 1, _b vectorDiff _c];
            };
        };
    };
    { _x params ["_i", "_pos"]; _cur set [_i, _pos] } forEach _pins;
    _moved
};

// Builds this machine's chain ropes. _defs as SPK_fnc_buildLocal's, kind "pose" or "sim".
SPK_fnc_buildChains = {
    params ["_defs"];
    if (isNil "SPK_local") then { SPK_local = createHashMap };
    SPK_chains = [];
    {
        _x params ["_name", "_kind", "_b", "_lip", "_footPos", "_length", "_nSeg", "_marker", "_unwindFrom"];
        if (_kind in ["pose", "sim"]) then {
            private _out = [0, -1, 0];
            private _bot = [_lip # 0, _lip # 1, _footPos # 2];
            private _hands = if (isNull _marker) then { [] } else { (getPosASLVisual _marker) vectorAdd (_out vectorMultiply 0.3) };
            private _pts = [_lip, _bot, _length, true, _out, _hands] call SPK_fnc_pose;
            private _objs = [];
            for "_i" from 1 to (count _pts - 1) do { _objs pushBack (createSimpleObject [SPK_MODEL, _lip, true]) };
            [_objs, _pts] call SPK_fnc_render;
            private _s = createHashMapFromArray [["kind", _kind], ["objs", _objs], ["P", _pts], ["Q", +_pts], ["top", _lip], ["bot", _bot],
                ["len", _length], ["out", _out], ["marker", _marker], ["floorZ", (_bot # 2) + 0.02], ["pins", [[0, _lip]]], ["acc", 0], ["awake", !isNull _marker]];
            SPK_local set [_name, ["chain", _s]];
            SPK_chains pushBack _s;
        };
    } forEach _defs;
    SPK_cost = createHashMapFromArray [["pose", [0, 0]], ["sim", [0, 0]]];
    if ((SPK_chains findIf { !isNull (_x get "marker") }) >= 0) then {
        addMissionEventHandler ["EachFrame", {
            {
                private _s = _x; private _m = _s get "marker";
                if (!isNull _m) then {
                    private _t0 = diag_tickTime;
                    private _hands = (getPosASLVisual _m) vectorAdd ((_s get "out") vectorMultiply 0.3);
                    if ((_s get "kind") == "pose") then {
                        private _pts = [_s get "top", _s get "bot", _s get "len", true, _s get "out", _hands] call SPK_fnc_pose;
                        _s set ["P", _pts];
                        [_s get "objs", _pts] call SPK_fnc_render;
                    } else {
                        private _k = round (((_s get "top") distance _hands) / SPK_SEG) min (count (_s get "P") - 1);
                        _s set ["pins", [[0, _s get "top"], [_k, _hands]]];
                        private _acc = (_s get "acc") + (diag_deltaTime min 0.1);
                        private _steps = 0;
                        while { _acc >= 0.02 && { _steps < 3 } } do { [_s] call SPK_fnc_simStep; _acc = _acc - 0.02; _steps = _steps + 1 };
                        _s set ["acc", _acc min 0.02];
                        [_s get "objs", _s get "P"] call SPK_fnc_render;
                    };
                    private _c = SPK_cost get (_s get "kind");
                    SPK_cost set [_s get "kind", [(_c # 0) + (diag_tickTime - _t0), (_c # 1) + 1]];
                };
            } forEach SPK_chains;
        }];
    };
    // A sanity check of the drawing: where the first object's model origin is against the first point.
    private _first = SPK_chains param [0, createHashMap];
    if (count _first > 0) then {
        diag_log format ["AGHT_SPK|chaincheck|%1|origin=%2|point=%3|bbr=%4", [name player, "server"] select isServer,
            ((_first get "objs") # 0) modelToWorldWorld [0, 0, 0], (_first get "P") # 0, boundingBoxReal ((_first get "objs") # 0)];
    };
    diag_log format ["AGHT_SPK|builtChains|%1|chains=%2|objects=%3", [name player, "server"] select isServer, count SPK_chains, SPK_chains apply { count (_x get "objs") }];
};
