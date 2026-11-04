// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The test's functions, on every machine.

T_fnc_r = { round (_this * 100) / 100 };
T_fnc_r3 = { round (_this * 1000) / 1000 };
T_fnc_rv = { _this apply { round (_x * 100) / 100 } };
T_me = { [profileName, "server"] select (isServer && {!hasInterface}) };

// [id, ok, detail] call T_fnc_check, on the server: logs the check's result line.
T_fnc_check = {
    params ["_id", "_ok", "_detail"];
    diag_log text format ["AGH_CHECK|%1|%2|%3", _id, ["FAIL", "PASS"] select _ok, _detail];
    if (!_ok) then { T_allOk = false };
    _ok
};

// [label, args, code] remoteExec ["T_fnc_run", target]: runs the code with the args, scheduled, on the
// target machine and reports its result to the server under the label.
T_fnc_run = {
    _this spawn {
        params ["_label", "_args", "_code"];
        private _res = _args call _code;
        if (isNil "_res") then { _res = "nil" };
        [call T_me, _label, _res] remoteExecCall ["T_fnc_report", 2];
    };
};

// [who, label, data] remoteExecCall ["T_fnc_report", 2]: keeps a report on the server.
T_fnc_report = {
    params ["_who", "_label", "_data"];
    if (!isServer) exitWith {};
    (T_reports getOrDefault [_label, createHashMap, true]) set [_who, _data];
};

// [target, whoList, label, args, code, ceiling] call T_fnc_ask, scheduled on the server: runs the code on the
// target and waits, with the ceiling, for a report from each name in whoList. Returns the hashmap of reports.
T_fnc_ask = {
    params ["_target", "_who", "_label", "_args", "_code", ["_ceiling", 30]];
    T_reports deleteAt _label;
    [_label, _args, _code] remoteExec ["T_fnc_run", _target];
    private _t = diag_tickTime;
    waitUntil {
        uiSleep 0.1;
        private _got = T_reports getOrDefault [_label, createHashMap];
        (_who findIf { !(_x in _got) }) == -1 || { diag_tickTime - _t > _ceiling }
    };
    T_reports getOrDefault [_label, createHashMap]
};

// [unit, posASL, dir] call T_fnc_put, where the unit is local: puts it there and waits up to 5 s for it to
// stand still.
T_fnc_put = {
    params ["_u", "_pos", "_dir"];
    _u setDir _dir;
    _u setPosASL _pos;
    _u setVelocity [0, 0, 0];
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.1; (isTouchingGround _u && { vectorMagnitude velocity _u < 0.1 }) || { diag_tickTime - _t > 5 } };
    (getPosASL _u) call T_fnc_rv
};

// [unit, state, ceiling] call T_fnc_waitState, where the unit is local: waits for the climb state.
T_fnc_waitState = {
    params ["_u", "_state", ["_ceiling", 10]];
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.05; (_u getVariable ["agh_climbState", "OFF"]) isEqualTo _state || { diag_tickTime - _t > _ceiling } };
    (_u getVariable ["agh_climbState", "OFF"]) isEqualTo _state
};

// [unit, ceiling] call T_fnc_waitLanded, where the unit is local: waits until it is on the ground and still.
T_fnc_waitLanded = {
    params ["_u", ["_ceiling", 15]];
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.05; (isTouchingGround _u && { vectorMagnitude velocity _u < 0.2 }) || { !alive _u } || { diag_tickTime - _t > _ceiling } };
    diag_tickTime - _t
};

// [unit, input, metres, ceiling] call T_fnc_climb, where the unit is local: climbs until the height has
// changed by the metres, then holds still.
T_fnc_climb = {
    params ["_u", "_input", "_metres", ["_ceiling", 30]];
    private _z0 = (getPosASL _u) select 2;
    private _t = diag_tickTime;
    [_u, _input] call agh_fnc_setClimbInput;
    waitUntil { abs (((getPosASL _u) select 2) - _z0) >= _metres || { diag_tickTime - _t > _ceiling } };
    [_u, "none"] call agh_fnc_setClimbInput;
};

// [unit, ceiling] call T_fnc_waitStill, where the unit is local: waits until it holds still with velocity 0.
T_fnc_waitStill = {
    params ["_u", ["_ceiling", 5]];
    private _t = diag_tickTime;
    waitUntil { (_u getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" && { vectorMagnitude velocity _u < 0.01 } || { diag_tickTime - _t > _ceiling } };
    vectorMagnitude velocity _u
};

// [unit] call T_fnc_traceStart / T_fnc_traceStop, where the unit is local: records each frame of a fall,
// [game seconds, height above T_ground, vertical velocity, animation, touching ground], and each damage the
// engine deals, [game seconds, selection, damage, hit point], until stopped. T_fnc_traceStop returns the
// summary: leg damage, damage, frames, the fastest fall speed, the height, speed and ground contact in the
// last frame before the first hit, the first hit's game seconds, and the animations in order.
T_fnc_traceStart = {
    params ["_u"];
    T_trace = [];
    T_hits = [];
    T_trace0 = time;
    T_traceU = _u;
    T_traceEh = addMissionEventHandler ["EachFrame", {
        private _u = T_traceU;
        T_trace pushBack [time - T_trace0, ((getPosASL _u) select 2) - T_ground, (velocity _u) select 2, animationState _u, isTouchingGround _u];
    }];
    T_hitsEh = _u addEventHandler ["HandleDamage", {
        params ["_u", "_sel", "_d", "", "", "", "", "_hp"];
        T_hits pushBack [time - T_trace0, _sel, _d, _hp];
        nil
    }];
};
T_fnc_traceStop = {
    params ["_u"];
    removeMissionEventHandler ["EachFrame", T_traceEh];
    _u removeEventHandler ["HandleDamage", T_hitsEh];
    private _t1 = if (T_hits isEqualTo []) then { 1e9 } else { (T_hits select 0) select 0 };
    private _before = T_trace select { (_x select 0) < _t1 };
    private _last = _before param [count _before - 1, [0, 0, 0, "", false]];
    private _anims = [];
    { if ((_anims param [count _anims - 1, ""]) isNotEqualTo (_x select 3)) then { _anims pushBack (_x select 3) } } forEach T_trace;
    private _minVz = 0;
    { _minVz = _minVz min (_x select 2) } forEach T_trace;
    [
        "legs", (_u getHitPointDamage "HitLegs") call T_fnc_r3, "damage", (damage _u) call T_fnc_r3, "frames", count T_trace,
        "minVz", _minVz call T_fnc_r, "beforeHit", [(_last select 1) call T_fnc_r, (_last select 2) call T_fnc_r, _last select 4],
        "firstHit", _t1 call T_fnc_r, "hits", count T_hits, "anims", _anims
    ]
};

// [unit, anchor, ground, onTop, height, speed] call T_fnc_damageCase, scheduled where the unit is local: from
// the top, climbs down to the height at the speed (above 1 m/s the whole way, else fast and the last metre at
// the speed), holds still, heals, lets go and traces the fall; then twice heals it and puts the same unit at
// rest at the point it let go from, facing the same way, and traces the game's own fall.
T_fnc_damageCase = {
    params ["_u", "_a", "_ground", "_onTop", "_height", "_speed", ["_whole", false]];
    T_ground = _ground;
    _onTop params ["_spot", "_spotDir"];
    [_u, _spot, _spotDir] call T_fnc_put;
    [_u, _a] call agh_fnc_getOn;
    if !([_u, "AT_TOP", 10] call T_fnc_waitState) exitWith { ["notOn"] };
    private _set = agh_speedDown;
    if (_whole) then {
        agh_speedDown = _speed;
        [_u, "down", (((getPosASL _u) select 2) - _ground) - _height, 90] call T_fnc_climb;
    } else {
        agh_speedDown = 5;
        [_u, "down", (((getPosASL _u) select 2) - _ground) - _height - 1, 30] call T_fnc_climb;
        agh_speedDown = _speed;
        [_u, "down", 1, 10] call T_fnc_climb;
    };
    private _still = [_u, 5] call T_fnc_waitStill;
    _u setDamage 0;
    private _f = diag_frameNo;
    waitUntil { diag_frameNo > _f + 1 };
    private _p0 = getPosASL _u;
    private _dir = getDir _u;
    private _anim = animationState _u;
    [_u] call T_fnc_traceStart;
    [_u] call agh_fnc_letGo;
    [_u, 15] call T_fnc_waitLanded;
    private _letGo = [_u] call T_fnc_traceStop;
    agh_speedDown = _set;
    private _games = [];
    for "_i" from 1 to 2 do {
        _u setDamage 0;
        _u setDir _dir;
        _u setPosASL _p0;
        _u setVelocity [0, 0, 0];
        [_u] call T_fnc_traceStart;
        [_u, 15] call T_fnc_waitLanded;
        _games pushBack ([_u] call T_fnc_traceStop);
    };
    _u setDamage 0;
    [((_p0 select 2) - _ground) call T_fnc_r, _still call T_fnc_r, _anim, _letGo, _games]
};
