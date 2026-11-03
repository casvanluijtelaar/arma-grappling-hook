// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01 follow-up (-Define SPK01_FOLLOW), the server's part. See README.md.
// Each machine draws its own copy of every rope from the inputs the server gives it, with the join queue
// bringing them to a late joiner. Measured against the user's bar (spec/04-functional-requirements.md,
// MP-01): every point of a client's rope within 1 m of the server's rope, the same hang (spare length on
// the ground or not, its centre within 1 m), still and while the drawn point moves, the late joiner
// included, and no point at the map origin.
// Every wait has a ceiling. The verdict is logged as AGHT_SPK|verdict and passed to aght_done.sqf.

private _waitFor = {
    params ["_cond", "_ceiling"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.5; (call _cond) || { diag_tickTime - _t > _ceiling } };
    call _cond
};
private _names = { (allPlayers select { !(_x isKindOf "HeadlessClient_F") }) apply { name _x } };
if !([{ "p1" in (call _names) && { "p2" in (call _names) } }, 240] call _waitFor) exitWith {
    diag_log "AGHT_SPK|verdict|FAIL|p1 and p2 did not join";
    [false] call compile preprocessFileLineNumbers "aght_done.sqf";
};
sleep 3;

SPK_results = createHashMap;
SPK_fails = [];
SPK_passes = 0;
SPK_worst = 0;
SPK_bar = 1;

// The scene: one shop per rope, 25 m apart, each facing the players; a global marker for each moving rope.
private _defs = [];
SPK_movers = [];
{
    _x params ["_name", "_kind", "_length", ["_nSeg", 0], ["_move", false], ["_unwindFrom", 0]];
    private _x0 = 935 + 25 * _forEachIndex;
    private _b = createVehicle ["Land_i_Shop_02_V1_F", [_x0 + 4, 1040, 0], [], 0, "CAN_COLLIDE"];
    _b setDir 0;
    _b allowDamage false;
    private _g = getTerrainHeightASL [_x0, 1020];
    private _face = (lineIntersectsSurfaces [[_x0, 1020, _g + 3], [_x0, 1045, _g + 3], objNull, objNull, true, 1, "GEOM", "NONE"]) param [0, []];
    if (_face isEqualTo []) then { diag_log format ["AGHT_SPK|error|%1|no face", _name]; continue };
    private _faceY = _face # 0 # 1;
    private _roof = (lineIntersectsSurfaces [[_x0, _faceY + 0.3, _g + 30], [_x0, _faceY + 0.3, _g], objNull, objNull, true, 1, "GEOM", "NONE"]) param [0, []];
    private _lip = [_x0, _faceY - 0.3, (_roof # 0 # 2) + 0.05];
    private _footPos = [_x0, _faceY - 3, _g + 0.05];
    private _marker = objNull;
    if (_move) then {
        _marker = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _marker allowDamage false;
        _marker hideObjectGlobal true;
        private _start = _lip vectorAdd [0, 0, -2];
        _marker setPosASL _start;
        private _off = _b worldToModel (ASLToAGL _start);
        _marker attachTo [_b, _off];
        // attachTo puts the helper's model centre where getPosASL reads; correct the offset once.
        _off = _off vectorAdd (_start vectorDiff (getPosASL _marker));
        _marker attachTo [_b, _off];
        SPK_movers pushBack [_name, _b, _marker, _off, _lip, _g];
    };
    _defs pushBack [_name, _kind, _b, _lip, _footPos, _length, _nSeg, _marker, _unwindFrom];
    diag_log format ["AGHT_SPK|scene|%1|kind=%2|length=%3|nSeg=%4|move=%5|unwindFrom=%6|lip=%7|foot=%8|span=%9",
        _name, _kind, _length, _nSeg, _move, _unwindFrom, _lip, _footPos, _lip distance _footPos];
} forEach (if (getMissionConfigValue ["spkChain", 0] == 1) then { [
    ["P15", "pose", 15], ["P30", "pose", 30], ["PM15", "pose", 15, 0, true], ["PM30", "pose", 30, 0, true],
    ["VM15", "sim", 15, 0, true], ["VM30", "sim", 30, 0, true]
] } else { [
    ["L15", "engine", 15],
    ["L30", "engine", 30],
    ["L30s", "engine", 30, 30],
    ["L30u", "engine", 30, 0, false, 9],
    ["LM15", "engine", 15, 0, true],
    ["LM30", "engine", 30, 0, true]
] });
SPK_names = _defs apply { _x # 0 };
SPK_defs = _defs;
publicVariable "SPK_defs";
diag_log format ["AGHT_SPK|version|%1", productVersion];

SPK_fnc_snapL = { SPK_names apply { [_x, [_x] call SPK_fnc_pointsOf] } };

SPK_fnc_checkL = {
    params ["_label", "_expect", ["_wait", 8], ["_record", true]];
    private _snap = call SPK_fnc_snapL;
    private _srvOrigin = 0;
    { _srvOrigin = _srvOrigin + ([_x # 1] call SPK_fnc_atOrigin) } forEach _snap;
    if ((_label select [0, 3]) == "raw") then {
        { diag_log format ["AGHT_SPK|raw|server|%1|%2|%3", _label, _x # 0, _x # 1] } forEach _snap;
        diag_log format ["AGHT_SPK|ropesSeen|server|%1|%2", _label, count (allMissionObjects "Rope")];
    };
    [_label, _snap] remoteExec ["SPK_fnc_compareLocal", 0];
    private _t = diag_tickTime;
    waitUntil { sleep 0.2; private _got = SPK_results getOrDefault [_label, createHashMap]; (_expect findIf { !(_x in _got) }) < 0 || { diag_tickTime - _t > _wait } };
    private _got = SPK_results getOrDefault [_label, createHashMap];
    private _bad = [];
    if (_srvOrigin > 0) then { _bad pushBack format ["server has %1 points at the origin", _srvOrigin] };
    {
        private _who = _x;
        if !(_who in _got) then { _bad pushBack format ["%1 did not report", _who] } else {
            {
                _x params ["_name", "_null", "_n", "_nSrv", "_max", "_at", "_gN", "_gNSrv", "_gDev", "_org"];
                if (_null) then { _bad pushBack format ["%1 %2 has no rope", _who, _name] };
                if (_max > SPK_bar) then { _bad pushBack format ["%1 %2 is %3 m off", _who, _name, _max] };
                if (_gDev > SPK_bar) then { _bad pushBack format ["%1 %2 spare length is %3 m off", _who, _name, _gDev] };
                if ((_gN == 0) != (_gNSrv == 0)) then { _bad pushBack format ["%1 %2 has %3 points on the ground, the server %4", _who, _name, _gN, _gNSrv] };
                if (_org > 0) then { _bad pushBack format ["%1 %2 has %3 points at the origin", _who, _name, _org] };
                if (_record && { _max > SPK_worst && { _max < 1e8 } }) then { SPK_worst = _max };
            } forEach (_got get _who);
        };
    } forEach _expect;
    diag_log format ["AGHT_SPK|check|%1|%2|%3", _label, ["pass", "fail"] select (_bad isNotEqualTo []), _bad];
    if (_record) then { if (_bad isEqualTo []) then { SPK_passes = SPK_passes + 1 } else { SPK_fails pushBack [_label, _bad] } };
    _bad isEqualTo []
};

private _untilPass = {
    params ["_prefix", "_expect", "_ceiling", ["_every", 3]];
    private _t = diag_tickTime; private _k = 0; private _ok = false;
    while { !_ok && { diag_tickTime - _t < _ceiling } } do {
        _k = _k + 1;
        _ok = [format ["%1-%2", _prefix, _k], _expect, 8, false] call SPK_fnc_checkL;
        if (!_ok) then { sleep _every };
    };
    private _secs = if (_ok) then { round (diag_tickTime - _t) } else { -1 };
    diag_log format ["AGHT_SPK|agree|%1|%2|seconds=%3|tries=%4", _prefix, _expect, _secs, _k];
    if (!_ok) then { SPK_fails pushBack [_prefix, "never agreed"] } else { SPK_passes = SPK_passes + 1 };
    _secs
};

private _settle = {
    private _t = diag_tickTime; private _prev = call SPK_fnc_snapL; private _moved = 1e9;
    while { _moved > 0.02 && { diag_tickTime - _t < 90 } } do {
        sleep 2;
        private _now = call SPK_fnc_snapL;
        _moved = 0;
        { private _a = _x # 1; private _b = (_prev # _forEachIndex) # 1;
          if (count _a == count _b) then { { _moved = _moved max (_x distance (_b # _forEachIndex)) } forEach _a } else { _moved = 1 } } forEach _now;
        _prev = _now;
    };
    diag_log format ["AGHT_SPK|settled|server|seconds=%1|lastMove=%2", round (diag_tickTime - _t), _moved];
};

// The server moves each marker down the face to 1.5 m above the ground and back at 0.5 m/s.
SPK_moving = false;
SPK_fnc_moverL = {
    SPK_moving = true;
    private _dz = 0; private _dir = -1; private _step = 0.05;
    while { SPK_moving } do {
        {
            _x params ["_name", "_b", "_marker", "_off", "_lip", "_g"];
            private _low = (_lip # 2) - 2 - (_g + 1.5);
            _marker attachTo [_b, _off vectorAdd [0, 0, (_dz max (-_low)) min 0]];
        } forEach SPK_movers;
        _dz = _dz + _dir * _step;
        if (_dz < -8) then { _dir = 1 };
        if (_dz > 0) then { _dz = 0; _dir = -1 };
        sleep 0.1;
    };
};

call _settle;
// The probe of the engine's segments: what they are and which way their model points along the rope.
private _segs = if ("L15" in SPK_local) then { ropeSegments ((SPK_local get "L15") # 1 # 0) } else { [] };
{
    private _s = _segs # _x;
    private _n = _segs # ((_x + 1) min (count _segs - 1));
    diag_log format ["AGHT_SPK|segprobe|%1|type=%2|model=%3|bbr=%4|dir=%5|up=%6|toNext=%7|dist=%8",
        _x, typeOf _s, getModelInfo _s, boundingBoxReal _s, vectorDir _s, vectorUp _s, vectorNormalized ((getPosASL _n) vectorDiff (getPosASL _s)), _s distance _n];
} forEach ([[0, 5, 20], []] select (_segs isEqualTo []));
diag_log format ["AGHT_SPK|ropecfg|%1|%2", getText (configFile >> "CfgVehicles" >> "Rope" >> "model"), configProperties [configFile >> "CfgVehicles" >> "Rope", "true", false] apply { configName _x }];

private _pp = ["p1", "p2"];
private _all = ["p1", "p2", "p3"];
["settled", _pp, 90] call _untilPass;
["raw-settled", _pp] call SPK_fnc_checkL;
diag_log "AGHT_TEST|START|p3";
if ([{ "p3" in (call _names) }, 180] call _waitFor) then {
    ["late", ["p3"], 150] call _untilPass;
    ["raw-late", _all] call SPK_fnc_checkL;
} else { SPK_fails pushBack ["late", "p3 did not join"] };
for "_i" from 1 to 4 do { sleep 15; [format ["hold-%1s", _i * 15], _all] call SPK_fnc_checkL };

[] spawn SPK_fnc_moverL;
sleep 2;
for "_i" from 1 to 20 do { [format ["move-%1", _i], _all, 4] call SPK_fnc_checkL; sleep 2 };
["raw-moving", _all] call SPK_fnc_checkL;
// p3 joins again while the point moves.
diag_log "AGHT_TEST|START|p3";
sleep 10;
if ([{ "p3" in (call _names) }, 180] call _waitFor) then {
    ["late-moving", ["p3"], 120, 2] call _untilPass;
    for "_i" from 1 to 10 do { [format ["move-all-%1", _i], _all, 4] call SPK_fnc_checkL; sleep 2 };
} else { SPK_fails pushBack ["late-moving", "p3 did not join"] };
SPK_moving = false;
sleep 1;
call _settle;
["stopped", _all, 60] call _untilPass;
["raw-stopped", _all] call SPK_fnc_checkL;

private _ok = SPK_fails isEqualTo [];
diag_log format ["AGHT_SPK|verdict|%1|run=follow|passes=%2|fails=%3|worstDev=%4", ["FAIL", "PASS"] select _ok, SPK_passes, count SPK_fails, SPK_worst];
{ diag_log format ["AGHT_SPK|failed|%1|%2", _x # 0, _x # 1] } forEach SPK_fails;
[_ok] call compile preprocessFileLineNumbers "aght_done.sqf";
