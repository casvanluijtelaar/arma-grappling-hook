// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01, the server's part. See README.md.
// Run A (default): ropes held at both ends; compared after they settle, on a late joiner, and for 5 min.
// Run B (-Define SPK01_MOVE): the same ropes drawn through a moving point; compared while it moves.
// Every wait has a ceiling. The verdict is logged as AGHT_SPK|verdict and passed to aght_done.sqf.

private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
private _manual = _run get "manual";
private _move = getMissionConfigValue ["spkMove", 0] == 1;
SPK_markHelpers = getMissionConfigValue ["spkShowHelpers", 0] == 1;
SPK_results = createHashMap;
SPK_fails = [];
SPK_passes = 0;
SPK_worst = 0;

private _waitFor = {
    params ["_cond", "_ceiling"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.5; (call _cond) || { diag_tickTime - _t > _ceiling } };
    call _cond
};

private _names = { (allPlayers select { !(_x isKindOf "HeadlessClient_F") }) apply { name _x } };
// A manual run builds the scene once p1 is in; the person starts the others.
SPK_first = if (_manual) then { ["p1"] } else { ["p1", "p2"] };
if !([{ (SPK_first findIf { !(_x in (call _names)) }) < 0 }, 240] call _waitFor) exitWith {
    diag_log format ["AGHT_SPK|verdict|FAIL|%1 did not join", SPK_first];
    [false] call compile preprocessFileLineNumbers "aght_done.sqf";
};
sleep 3;

[_move] call compile preprocessFileLineNumbers "spk_scene.sqf";

// The server's snapshot: [[name, rope, segs], ...].
SPK_fnc_snap = { SPK_ropes apply { [_x # 0, _x # 1, [_x # 1] call SPK_fnc_segs] } };

// [label, expected names, wait, record] call SPK_fnc_check: sends the server's snapshot, waits for every
// expected client to report, logs and judges. Returns true when every report is within the bar.
SPK_fnc_check = {
    params ["_label", "_expect", ["_wait", 8], ["_record", true]];
    private _snap = call SPK_fnc_snap;
    private _srvOrigin = 0;
    { _srvOrigin = _srvOrigin + ([_x # 2] call SPK_fnc_atOrigin) } forEach _snap;
    if ((_label select [0, 3]) == "raw") then {
        { diag_log format ["AGHT_SPK|raw|server|%1|%2|%3", _label, _x # 0, _x # 2] } forEach _snap;
    };
    [_label, _snap] remoteExec ["SPK_fnc_compare", 0];
    private _t = diag_tickTime;
    waitUntil { sleep 0.2; private _got = SPK_results getOrDefault [_label, createHashMap]; (_expect findIf { !(_x in _got) }) < 0 || { diag_tickTime - _t > _wait } };
    private _got = SPK_results getOrDefault [_label, createHashMap];
    private _bad = [];
    if (_srvOrigin > 0) then { _bad pushBack format ["server has %1 segments at the origin", _srvOrigin] };
    {
        private _who = _x;
        if !(_who in _got) then { _bad pushBack format ["%1 did not report", _who] } else {
            {
                _x params ["_name", "_null", "_n", "_nSrv", "_max", "_at", "_gN", "_gNSrv", "_gDev", "_org"];
                if (_null) then { _bad pushBack format ["%1 %2 has no rope", _who, _name] };
                if (_n != _nSrv) then { _bad pushBack format ["%1 %2 has %3 segments, the server %4", _who, _name, _n, _nSrv] };
                if (_max > 0.5) then { _bad pushBack format ["%1 %2 segment %3 is %4 m off", _who, _name, _at, _max] };
                if (_gDev > 0.5) then { _bad pushBack format ["%1 %2 spare length is %3 m off", _who, _name, _gDev] };
                if ((_gN == 0) != (_gNSrv == 0)) then { _bad pushBack format ["%1 %2 has %3 segments on the ground, the server %4", _who, _name, _gN, _gNSrv] };
                if (_org > 0) then { _bad pushBack format ["%1 %2 has %3 segments at the origin", _who, _name, _org] };
                if (_record && { _max > SPK_worst }) then { SPK_worst = _max };
            } forEach (_got get _who);
        };
    } forEach _expect;
    diag_log format ["AGHT_SPK|check|%1|%2|%3", _label, ["pass", "fail"] select (_bad isNotEqualTo []), _bad];
    if (_record) then { if (_bad isEqualTo []) then { SPK_passes = SPK_passes + 1 } else { SPK_fails pushBack [_label, _bad] } };
    _bad isEqualTo []
};

// Polls checks until one passes, up to a ceiling. Returns the seconds it took, or -1.
private _untilPass = {
    params ["_prefix", "_expect", "_ceiling", ["_every", 3]];
    private _t = diag_tickTime; private _k = 0; private _ok = false;
    while { !_ok && { diag_tickTime - _t < _ceiling } } do {
        _k = _k + 1;
        _ok = [format ["%1-%2", _prefix, _k], _expect, 8, false] call SPK_fnc_check;
        if (!_ok) then { sleep _every };
    };
    private _secs = if (_ok) then { round (diag_tickTime - _t) } else { -1 };
    diag_log format ["AGHT_SPK|agree|%1|%2|seconds=%3|tries=%4", _prefix, _expect, _secs, _k];
    if (!_ok) then { SPK_fails pushBack [_prefix, "never agreed"] } else { SPK_passes = SPK_passes + 1 };
    _secs
};

// The server's ropes settle: no segment moves 2 cm in 2 s, up to 90 s.
private _settle = {
    private _t = diag_tickTime; private _prev = call SPK_fnc_snap; private _moved = 1e9;
    while { _moved > 0.02 && { diag_tickTime - _t < 90 } } do {
        sleep 2;
        private _now = call SPK_fnc_snap;
        _moved = 0;
        { private _a = _x # 2; private _b = (_prev # _forEachIndex) # 2;
          { _moved = _moved max (_x distance (_b # _forEachIndex)) } forEach _a } forEach _now;
        _prev = _now;
    };
    diag_log format ["AGHT_SPK|settled|server|seconds=%1|lastMove=%2", round (diag_tickTime - _t), _moved];
};

// Run B: moves every drawn point down to 1.5 m above the ground and back, at 0.5 m/s, until stopped,
// lengthening the top rope and shortening the bottom one so the two add up to the rope's length.
SPK_moving = false;
SPK_fnc_mover = {
    SPK_moving = true;
    private _dz = 0; private _dir = -1; private _step = 0.05;
    while { SPK_moving } do {
        {
            _x params ["_name", "_b", "_hands", "_off0", "_lip", "_rTop", "_rBot", "_length", "_g"];
            private _low = (_lip # 2) - 2 - (_g + 1.5);
            private _z = (_dz max (-_low)) min 0;
            _hands attachTo [_b, _off0 vectorAdd [0, 0, _z]];
            private _top = _lip distance (_hands modelToWorldWorld [0, 0, 0]);
            ropeUnwind [_rTop, 5, _top, false];
            ropeUnwind [_rBot, 5, _length - _top, false];
        } forEach SPK_movers;
        _dz = _dz + _dir * _step;
        if (_dz < -8) then { _dir = 1 };
        if (_dz > 0) then { _dz = 0; _dir = -1 };
        sleep 0.1;
    };
};

// SPK01_REATTACH: attaches every attached helper again where it is, once the ropes settle and whenever a
// player joins, to see whether that brings a client's rope to where the server has it.
private _reattach = getMissionConfigValue ["spkReattach", 0] == 1;
SPK_fnc_reattach = { { _x params ["_o", "_p"]; _o attachTo [_p] } forEach SPK_attached; diag_log format ["AGHT_SPK|reattached|%1", count SPK_attached] };

call _settle;
if (_reattach) then {
    call SPK_fnc_reattach;
    addMissionEventHandler ["PlayerConnected", { [] spawn { sleep 20; call SPK_fnc_reattach } }];
    sleep 5;
};

if (_manual) exitWith {
    diag_log "AGHT_SPK|manual|the scene is up";
    if (_move) then { [] spawn SPK_fnc_mover };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};

private _pp = ["p1", "p2"];
private _all = ["p1", "p2", "p3"];

if (!_move) then {
    ["settled", _pp, 90] call _untilPass;
    ["raw-settled", _pp] call SPK_fnc_check;
    diag_log "AGHT_TEST|START|p3";
    if ([{ "p3" in (call _names) }, 180] call _waitFor) then {
        ["late", ["p3"], 150] call _untilPass;
        ["raw-late", _all] call SPK_fnc_check;
    } else { SPK_fails pushBack ["late", "p3 did not join"] };
    for "_i" from 1 to (getMissionConfigValue ["spkHolds", 10]) do {
        sleep 30;
        [format ["hold-%1s", _i * 30], _all] call SPK_fnc_check;
    };
    ["raw-hold", _all] call SPK_fnc_check;
} else {
    ["settled", _pp, 90] call _untilPass;
    ["raw-settled", _pp] call SPK_fnc_check;
    [] spawn SPK_fnc_mover;
    sleep 2;
    for "_i" from 1 to 30 do { [format ["move-%1", _i], _pp, 4] call SPK_fnc_check; sleep 2 };
    ["raw-moving", _pp] call SPK_fnc_check;
    diag_log "AGHT_TEST|START|p3";
    if ([{ "p3" in (call _names) }, 180] call _waitFor) then {
        ["late-moving", ["p3"], 150, 2] call _untilPass;
        for "_i" from 1 to 30 do { [format ["move-all-%1", _i], _all, 4] call SPK_fnc_check; sleep 2 };
    } else { SPK_fails pushBack ["late", "p3 did not join"] };
    SPK_moving = false;
    sleep 1;
    call _settle;
    ["stopped", _all, 60] call _untilPass;
    ["raw-stopped", _all] call SPK_fnc_check;
};

private _ok = SPK_fails isEqualTo [];
diag_log format ["AGHT_SPK|verdict|%1|run=%2|passes=%3|fails=%4|worstDev=%5", ["FAIL", "PASS"] select _ok, ["A", "B"] select _move, SPK_passes, count SPK_fails, SPK_worst];
{ diag_log format ["AGHT_SPK|failed|%1|%2", _x # 0, _x # 1] } forEach SPK_fails;
[_ok] call compile preprocessFileLineNumbers "aght_done.sqf";
