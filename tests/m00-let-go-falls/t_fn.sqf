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
