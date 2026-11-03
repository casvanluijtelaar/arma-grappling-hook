// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The test's functions, on every machine.

T_fnc_r = { round (_this * 100) / 100 };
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
    diag_log text format ["AGH_T|report|%1|%2|%3", _label, _who, _data];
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

// [anchor] call T_fnc_snap, on any machine: the rope's state as this machine reads it.
T_fnc_snap = {
    params ["_a"];
    if (isNull _a) exitWith { ["gone"] };
    private _h = _a getVariable ["agh_holder", objNull];
    [
        netId _a, (getPosASL _a) call T_fnc_rv, _a getVariable ["agh_length", -1], (_a getVariable ["agh_bottomASL", [0, 0, 0]]) call T_fnc_rv,
        _a getVariable ["agh_item", ""], _a getVariable ["agh_source", ""], (_a getVariable ["agh_facing", -1]) call T_fnc_r,
        [name _h, ""] select isNull _h, [netId (_h getVariable ["agh_onRope", objNull]), ""] select isNull _h,
        missionNamespace getVariable ["agh_ropeCount", -1]
    ]
};

// [snapA, snapB] call T_fnc_same: two snapshots agree, numbers and positions within 0.05 m.
T_fnc_same = {
    params ["_a", "_b"];
    if (count _a != count _b) exitWith { false };
    private _ok = true;
    {
        private _y = _b select _forEachIndex;
        private _same = switch (true) do {
            case (_x isEqualType 0): { abs (_x - _y) <= 0.05 };
            case (_x isEqualType [] && { count _x == 3 }): { (_x distance _y) <= 0.05 };
            default { _x isEqualTo _y };
        };
        if (!_same) exitWith { _ok = false };
    } forEach _a;
    _ok
};

// [expectedSnap, anchor] call T_fnc_agree, on a machine with a player: waits up to 20 s for this machine to
// read the rope as the server does. Returns [agrees, snap, ropeUp entries for the anchor, listed].
T_fnc_agree = {
    params ["_expected", "_a"];
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.1; [[_a] call T_fnc_snap, _expected] call T_fnc_same || { diag_tickTime - _t > 20 } };
    private _snap = [_a] call T_fnc_snap;
    [[_snap, _expected] call T_fnc_same, _snap, T_ev getOrDefault ["up|" + (_expected select 0), 0], _a in agh_rope_list]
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
// changed by the metres, then holds still. Returns [state seen while moving, seconds, metres moved].
T_fnc_climb = {
    params ["_u", "_input", "_metres", ["_ceiling", 30]];
    private _z0 = (getPosASL _u) select 2;
    private _t = diag_tickTime;
    [_u, _input] call agh_fnc_setClimbInput;
    private _seen = "";
    waitUntil {
        if (_seen isEqualTo "") then {
            private _s = _u getVariable ["agh_climbState", "OFF"];
            if (_s in ["CLIMBING_UP", "CLIMBING_DOWN"]) then { _seen = _s };
        };
        abs (((getPosASL _u) select 2) - _z0) >= _metres || { diag_tickTime - _t > _ceiling }
    };
    private _secs = diag_tickTime - _t;
    [_u, "none"] call agh_fnc_setClimbInput;
    [_seen, _secs call T_fnc_r, (abs (((getPosASL _u) select 2) - _z0)) call T_fnc_r]
};

// [unit] call T_fnc_recordDamage / T_fnc_stopDamage, where the unit is local: keeps the unit from taking
// damage while recording the most damage the engine would have dealt.
T_fnc_recordDamage = {
    params ["_u"];
    T_dmg = 0;
    T_dmgEh = _u addEventHandler ["HandleDamage", { T_dmg = T_dmg max (_this select 2); 0 }];
};
T_fnc_stopDamage = {
    params ["_u"];
    _u removeEventHandler ["HandleDamage", T_dmgEh];
    // ACE medical wounds the unit through its own handlers; heal it and wake it, with a ceiling.
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [_u] call ace_medical_treatment_fnc_fullHealLocal };
    _u setDamage 0;
    _u setUnconscious false;
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.1; lifeState _u in ["HEALTHY", "INJURED"] || { diag_tickTime - _t > 15 } };
    T_dmg call T_fnc_r
};

// call T_fnc_clockInfo, on the player's machine: what the engine says about the game and the player while
// the game's clock is read, for finding M00-002.
T_fnc_clockInfo = {
    private _u = player;
    [
        "paused", isGamePaused, "focused", isGameFocused, "accTime", accTime, "dialog", dialog,
        "pauseMenu", !isNull findDisplay 49, "displays", allDisplays apply { ctrlIDD _x }, "fps", diag_fps call T_fnc_r,
        "simulation", simulationEnabled _u, "touchingGround", isTouchingGround _u, "velocity", (velocity _u) call T_fnc_rv,
        "anim", animationState _u, "posASL", (getPosASL _u) call T_fnc_rv, "climbState", _u getVariable ["agh_climbState", ""],
        "attachedTo", attachedTo _u, "damage", (damage _u) call T_fnc_r, "isDamageAllowed", isDamageAllowed _u,
        "scripts", diag_activeScripts, "cameraOnPlayer", cameraOn isEqualTo _u, "units", count allUnits
    ]
};

// call T_fnc_clockStart, on the player's machine: watches the game's clock, time, against the real one,
// every second of real time, for the whole mission. A second in which the game's clock ran less than a fifth
// of the real one is a stop: it logs AGH_T|clock|stopped when one starts, every 5 s while it lasts, and
// AGH_T|clock|resumed with its length. It logs AGH_T|clock|beat every 10 s, and every key the game's main
// display gets as AGH_T|key, so a key from outside the game shows beside a stop.
T_fnc_clockStart = {
    T_clockStops = 0;
    T_clockLongest = 0;
    T_clock = [time, diag_tickTime, diag_frameNo, false, 0, diag_tickTime, diag_tickTime];
    T_clockEh = addMissionEventHandler ["EachFrame", {
        T_clock params ["_g0", "_r0", "_f0", "_stopped", "_since", "_beat", "_still"];
        private _r = diag_tickTime;
        if (_r - _r0 < 1) exitWith {};
        private _dg = time - _g0;
        private _dr = _r - _r0;
        private _frames = diag_frameNo - _f0;
        private _stop = _dg < 0.2 * _dr;
        if (_stop && { !_stopped }) then {
            _since = _r0;
            _still = _r;
            T_clockStops = T_clockStops + 1;
            diag_log text format ["AGH_T|clock|stopped|game=%1|real=%2|frames=%3|%4", _dg call T_fnc_r, _dr call T_fnc_r, _frames, call T_fnc_clockInfo];
            if (isNil "T_clockProbe") then { T_clockProbe = [] spawn T_fnc_clockProbe };
        };
        if (_stop && { _stopped } && { _r - _still >= 5 }) then {
            _still = _r;
            diag_log text format ["AGH_T|clock|still|for=%1|game=%2|real=%3|frames=%4|%5", (_r - _since) call T_fnc_r, _dg call T_fnc_r, _dr call T_fnc_r, _frames, call T_fnc_clockInfo];
        };
        if (!_stop && { _stopped }) then {
            T_clockLongest = T_clockLongest max (_r0 - _since);
            diag_log text format ["AGH_T|clock|resumed|after=%1|game=%2|real=%3|frames=%4|%5", (_r0 - _since) call T_fnc_r, _dg call T_fnc_r, _dr call T_fnc_r, _frames, call T_fnc_clockInfo];
        };
        if (_r - _beat >= 10) then {
            _beat = _r;
            diag_log text format ["AGH_T|clock|beat|time=%1|real=%2|game=%3|frames=%4|fps=%5|paused=%6|focused=%7", time call T_fnc_r, _r call T_fnc_r, _dg call T_fnc_r, _frames, diag_fps call T_fnc_r, isGamePaused, isGameFocused];
        };
        T_clock = [time, _r, diag_frameNo, _stop, _since, _beat, _still];
    }];
    private _t = diag_tickTime;
    waitUntil { uiSleep 0.1; !isNull findDisplay 46 || { diag_tickTime - _t > 20 } };
    if (!isNull findDisplay 46) then {
        (findDisplay 46) displayAddEventHandler ["KeyDown", {
            diag_log text format ["AGH_T|key|%1|shift=%2|ctrl=%3|alt=%4|time=%5|paused=%6|focused=%7", _this select 1, _this select 2, _this select 3, _this select 4, time call T_fnc_r, isGamePaused, isGameFocused];
            false
        }];
    };
    !isNull findDisplay 46
};

// call T_fnc_clockEnd, on the player's machine: [stops, longest stop in real seconds, still stopped].
T_fnc_clockEnd = {
    removeMissionEventHandler ["EachFrame", T_clockEh];
    [T_clockStops, T_clockLongest call T_fnc_r, T_clock select 3]
};

// [unit, anchor, ground, kind, height, damage] call T_fnc_letGoCase, scheduled where the unit is local: gets
// on, lets go as the kind says, and reads the fall. Kinds: "top" (at AT_TOP), "down" (while CLIMBING_DOWN),
// "up" (while CLIMBING_UP), "hold" (holding still at the height, got on from below, climbed up). Returns
// [state at the let go, height, off the next frame, game and real seconds to 5 cm lower (-1: never),
// landed, clock info after the wait].
T_fnc_letGoCase = {
    params ["_u", "_a", "_ground", "_kind", "_height", "_damage", "_onTop"];
    ([_a] call agh_fnc_ropeLine) params ["_top", "_bottom", "_facing"];
    if (_kind in ["top", "down"]) then {
        [_u, _onTop, _facing] call T_fnc_put;
    } else {
        [_u, [(_bottom select 0) + 0.8 * sin _facing, (_bottom select 1) + 0.8 * cos _facing, _ground + 0.05], _facing + 180] call T_fnc_put;
    };
    _u allowDamage _damage;
    [_u, _a] call agh_fnc_getOn;
    if !([_u, ["HOLDING", "AT_TOP"] select (_kind in ["top", "down"]), 10] call T_fnc_waitState) exitWith {
        ["notOn", _u getVariable ["agh_climbState", ""]]
    };
    private _up = agh_speedUp;
    private _down = agh_speedDown;
    switch (_kind) do {
        case "down": {
            agh_speedDown = 2;
            [_u, "down", 2, 10] call T_fnc_climb;
            [_u, "down"] call agh_fnc_setClimbInput;
            [_u, "CLIMBING_DOWN", 5] call T_fnc_waitState;
            uiSleep 0.3;
        };
        case "up": {
            agh_speedUp = 2;
            [_u, "up"] call agh_fnc_setClimbInput;
            private _t = diag_tickTime;
            waitUntil { (((getPosASL _u) select 2) - _ground) >= 3 || { diag_tickTime - _t > 10 } };
        };
        case "hold": {
            agh_speedUp = 3;
            [_u, "up", (_height - 1) - (((getPosASL _u) select 2) - _ground), 20] call T_fnc_climb;
            agh_speedUp = _up;
            [_u, "up", 1, 10] call T_fnc_climb;
            uiSleep 0.5;
        };
    };
    private _state = _u getVariable ["agh_climbState", ""];
    private _z0 = (getPosASL _u) select 2;
    diag_log text format ["AGH_T|letgo|%1|h=%2|posASL=%3|bottom=%4|clockRunning=%5", _kind, _height, (getPosASL _u) call T_fnc_rv, ((_a getVariable ["agh_bottomASL", [0,0,0]])) call T_fnc_rv, !(T_clock select 3)];
    private _f0 = diag_frameNo;
    private _t0 = diag_tickTime;
    private _g0 = time;
    [_u] call agh_fnc_letGo;
    agh_speedUp = _up;
    agh_speedDown = _down;
    waitUntil { diag_frameNo > _f0 || { diag_tickTime - _t0 > 2 } };
    private _off = (_u getVariable ["agh_climbState", ""]) isEqualTo "OFF";
    waitUntil { (_z0 - ((getPosASL _u) select 2)) >= 0.05 || { time - _g0 > 1 } || { diag_tickTime - _t0 > 5 } };
    private _lowered = (_z0 - ((getPosASL _u) select 2)) >= 0.05;
    private _game = time - _g0;
    private _real = diag_tickTime - _t0;
    private _info = call T_fnc_clockInfo;
    private _landed = [_u, 12] call T_fnc_waitLanded;
    private _landedOk = isTouchingGround _u;
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [_u] call ace_medical_treatment_fnc_fullHealLocal };
    _u setDamage 0;
    _u allowDamage false;
    [_state, (_z0 - _ground) call T_fnc_r, _off, [[-1, _game call T_fnc_r] select _lowered, [-1, _real call T_fnc_r] select _lowered], [_landedOk, _landed call T_fnc_r], _info]
};

// [] spawn T_fnc_clockProbe, on the player's machine, once a stop of the game's clock starts: watches it for
// 15 s, then tries what could start it again, one thing at a time, 10 s each, and logs after each whether the
// clock ran: AGH_T|probe|<step>|clockRan=<bool>|<clock info>. The let gos wait while it runs.
// T_probeTop is where the player is put on the top.
T_fnc_clockProbe = {
    private _ran = {
        private _g = time;
        private _r = diag_tickTime;
        uiSleep _this;
        (time - _g) > 0.2 * (diag_tickTime - _r)
    };
    private _log = { params ["_step", "_ok"]; diag_log text format ["AGH_T|probe|%1|clockRan=%2|%3", _step, _ok, call T_fnc_clockInfo]; _ok };
    private _done = false;
    if (["watched15s", 15 call _ran] call _log) then { _done = true };
    if (!_done) then { player allowDamage (!isDamageAllowed player); if (["damageToggled", 10 call _ran] call _log) then { _done = true } };
    if (!_done) then { player setVelocity [0, 0, 0]; player setPosASL ((getPosASL player) vectorAdd [0, 0, 0.5]); if (["raised0.5m", 10 call _ran] call _log) then { _done = true } };
    if (!_done && { !isNil "T_probeTop" }) then { player setPosASL T_probeTop; if (["putOnTop", 10 call _ran] call _log) then { _done = true } };
    if (!_done) then { setAccTime 1; if (["accTime1", 10 call _ran] call _log) then { _done = true } };
    if (!_done) then { ["gaveUp", 30 call _ran] call _log };
    T_clockProbe = nil;
};
