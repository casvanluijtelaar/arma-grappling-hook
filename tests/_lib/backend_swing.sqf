// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the climber's swing (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_swing; `call skd_lib_backend_swing` defines bk_swing on the machine that calls it
// and returns it, a HashMap of code. Every helper runs where the climber is local, inside code sent there,
// unless it says "body". They read the hold, agh_climb_hold, which the climber's machine keeps.

bk_swing = createHashMapFromArray [
    // number call r: rounded to the centimetre.
    ["r", { round (_this * 100) / 100 }],
    ["r3", { round (_this * 1000) / 1000 }],

    // [unit, anchor, ceiling] call getOn: gets on from where the unit stands and waits until it is held.
    ["getOn", {
        params ["_u", "_a", ["_ceiling", 10]];
        [_u, _a] call agh_fnc_getOn;
        private _t = diag_tickTime;
        waitUntil { !isNil "agh_climb_hold" && { (_u getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" } || { diag_tickTime - _t > _ceiling } };
        !isNil "agh_climb_hold"
    }],

    // [unit, len, speed] call toLen: climbs up or down at the speed, set for the climb only, until the length
    // of rope above the hip is len, then holds and waits until the climber is at rest. Returns the length.
    ["toLen", {
        params ["_u", "_len", ["_speed", 2]];
        if (isNil "agh_climb_hold") exitWith { -1 };
        private _up = agh_speedUp;
        private _down = agh_speedDown;
        agh_speedUp = _speed;
        agh_speedDown = _speed;
        _len = (_len max ((agh_climb_hold get "lenTop") + 0.001)) min ((agh_climb_hold get "lenMax") - 0.001);
        bk_swingLen = _len;
        private _dirUp = (agh_climb_hold get "len") > _len;
        bk_swingLenEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; bk_swingLenEh = nil };
            private _l = agh_climb_hold get "len";
            private _in = agh_climb_hold get "input";
            if ((_in isEqualTo "up" && { _l <= bk_swingLen }) || { _in isEqualTo "down" && { _l >= bk_swingLen } }) then {
                [agh_climb_hold get "unit", "none"] call agh_fnc_setClimbInput;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                // A handler gone by itself is forgotten, so cleanup removes no other handler given its number again.
                bk_swingLenEh = nil;
            };
        }];
        [_u, ["down", "up"] select _dirUp] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { (agh_climb_hold get "input") isEqualTo "none" } || { diag_tickTime - _t > 60 } };
        agh_speedUp = _up;
        agh_speedDown = _down;
        _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "atRest" } || { diag_tickTime - _t > 20 } };
        if (isNil "agh_climb_hold") exitWith { -1 };
        agh_climb_hold get "len"
    }],

    // [unit] call bodyDist: the nearest surface to the line the climber hangs on, at its feet, seat and head, by rays 1 m long in eight
    // directions across the ground on the geometry LOD, skipping the unit and the drawn rope; 1 with none.
    ["bodyDist", {
        params ["_u"];
        private _feet = getPosASL _u;
        private _best = 1;
        {
            private _p = _feet vectorAdd [0, 0, _x];
            for "_k" from 0 to 7 do {
                private _d = _k * 45;
                {
                    _x params ["_pos", "", "_obj"];
                    if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _best = _best min (_p distance _pos) };
                } forEach (lineIntersectsSurfaces [_p, _p vectorAdd [sin _d, cos _d, 0], _u, objNull, true, 3, "GEOM", "VIEW"]);
            };
        } forEach [0.15, 0.9, 1.6];
        _best
    }],

    // [unit, withBody] call record: from the next frame on, records each frame of the hold in bk_swingLog:
    // [time, frame time, hip, velocity, len, state, hip's distance from the top, out from the start along
    // the anchor's facing, body distance (with withBody, else -1), feet, velocity out along the facing].
    // [] call stop ends it.
    ["record", {
        params ["_u", ["_withBody", false]];
        bk_swingLog = [];
        bk_swingStart = agh_climb_hold get "hang";
        bk_swingBody = _withBody;
        bk_swingRecEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith {};
            private _m = agh_climb_hold;
            private _h = _m get "hang";
            private _u = _m get "unit";
            bk_swingLog pushBack [time, diag_deltaTime, _h, _m get "vel", _m get "len", _m get "state",
                _h distance (_m get "top"), (_h vectorDiff bk_swingStart) vectorDotProduct (_m get "out"),
                [-1, [_u] call (bk_swing get "bodyDist")] select bk_swingBody, getPosASL _u,
                (_m get "vel") vectorDotProduct (_m get "out")];
        }];
        true
    }],
    ["stop", {
        if (!isNil "bk_swingRecEh") then { removeMissionEventHandler ["EachFrame", bk_swingRecEh]; bk_swingRecEh = nil };
        bk_swingLog
    }],

    // [seconds] call waitGame: waits that long in game time, with a ceiling of three times it in real time.
    ["waitGame", {
        params ["_s"];
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { time - _g >= _s || { diag_tickTime - _t > 3 * _s + 5 } };
        true
    }],

    // [log] call pushOut: of a push off's log, [the furthest out from the start, the seconds until the
    // climber is back within 0.1 m of where they started out, the most the hip was further from the top
    // than the length above them, the nearest body distance, the fastest the climber moved out once back].
    ["pushOut", {
        params ["_log"];
        if (_log isEqualTo []) exitWith { [-1, -1, -1, -1, -1] };
        private _t0 = (_log select 0) select 0;
        private _max = 0;
        private _back = -1;
        private _stretch = 0;
        private _body = 1;
        private _away = 0;
        {
            _x params ["_t", "", "", "", "_len", "", "_fromTop", "_outward", "_bd", "", "_vOut"];
            if (_back >= 0) then { _away = _away max _vOut };
            _max = _max max _outward;
            _stretch = _stretch max (_fromTop - _len);
            if (_bd >= 0) then { _body = _body min _bd };
            if (_back < 0 && { _max > 0.5 } && { _outward <= 0.1 }) then { _back = _t - _t0 };
        } forEach _log;
        [_max, _back, _stretch, _body, _away]
    }],

    // [hold, frameTime, seconds, push] call simulate: the swing of a copy of the hold, stepped at a fixed frame
    // time for the seconds after a push off of the velocity push, against the world as it stands; moves
    // nothing. Returns [the furthest out, the seconds until back within 0.1 m of the start].
    ["simulate", {
        params ["_m", "_dt", "_secs", "_push"];
        private _c = +_m;
        _c set ["lenRate", 0];
        _c set ["sideDir", [0, 0, 0]];
        _c set ["vel", _push];
        private _start = _c get "hang";
        private _out = _c get "out";
        private _max = 0;
        private _back = -1;
        for "_i" from 1 to round (_secs / _dt) do {
            [_c, _dt] call agh_fnc_swingStep;
            private _o = ((_c get "hang") vectorDiff _start) vectorDotProduct _out;
            _max = _max max _o;
            if (_back < 0 && { _max > 0.5 } && { _o <= 0.1 }) exitWith { _back = _i * _dt };
        };
        [_max, _back]
    }],

    // [] call cleanup (body): registers on the machines with a player what ends a hold and the recordings.
    ["cleanup", {
        {
            [{
                if (!isNil "bk_swingRecEh") then { removeMissionEventHandler ["EachFrame", bk_swingRecEh]; bk_swingRecEh = nil };
                if (!isNil "bk_swingLenEh") then { removeMissionEventHandler ["EachFrame", bk_swingLenEh]; bk_swingLenEh = nil };
                if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
                player setStamina 60;
                player enableSimulation true;
            }, [], _x] call skd_fnc_cleanup;
        } forEach ((call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" });
    }]
];
bk_swing
