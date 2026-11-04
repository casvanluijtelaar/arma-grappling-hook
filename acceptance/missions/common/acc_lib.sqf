// Shared helpers of the acceptance suite. Written from the contract (spec/07-tech-stack.md, section 6; docs/).
acc_only = [];
if (fileExists "acc_checks.sqf") then { call compile preprocessFileLineNumbers "acc_checks.sqf" };
acc_machine = if (!isMultiplayer) then { "sp" } else { if (isServer) then { "server" } else { profileName } };
acc_ace = isClass (configFile >> "CfgPatches" >> "ace_medical");

// [ids] call acc_fnc_want: true when the filter is empty or names one of the ids, alone or with a case ("<id>#<case>").
acc_fnc_want = { (acc_only isEqualTo []) || { (_this findIf { private _id = _x; (acc_only findIf { _x == _id || { (_x find (_id + "#")) == 0 } }) >= 0 }) >= 0 } };

// [id, ok, detail] call acc_fnc_log
acc_fnc_log = {
    params ["_id", "_ok", "_detail"];
    if !([_id] call acc_fnc_want) exitWith {};
    diag_log text format ["AGH_CHECK|%1|%2|%3 machine=%4 ace=%5", _id, ["FAIL", "PASS"] select _ok, _detail, acc_machine, acc_ace];
    // The harness can end a client before its last log lines are written out, so a client also sends each line to the server.
    if (isMultiplayer && { !isServer }) then {
        acc_report = [_id, _ok, _detail, acc_machine];
        publicVariableServer "acc_report";
    };
};

// [{condition}, ceilingSeconds] call acc_fnc_poll: polls each frame until the condition holds or the ceiling passes; returns the condition.
acc_fnc_poll = {
    params ["_cond", "_ceil"];
    private _end = diag_tickTime + _ceil;
    waitUntil { (call _cond) || { diag_tickTime > _end } };
    call _cond
};

// unit call acc_fnc_hAbove: height of the unit's feet above the first surface below it.
acc_fnc_hAbove = {
    private _p = getPosASL _this;
    private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.05], _p vectorAdd [0, 0, -60], _this, objNull, true, 1, "GEOM", "NONE"];
    if (_hit isEqualTo []) then { (getPosATL _this) select 2 } else { (_p select 2) - (((_hit select 0) select 0) select 2) }
};

// unit call acc_fnc_heal
acc_fnc_heal = {
    private _v = _this;
    if (acc_ace) then { [_v] call ace_medical_treatment_fnc_fullHealLocal };
    _v setDamage 0;
    if (alive _v && { canSuspend }) then { [{ lifeState _v in ["HEALTHY", "INJURED"] }, 5] call acc_fnc_poll };
};

// unit call acc_fnc_settle: polls until the unit has come to rest on a surface (or is dead and still) for 15 frames, ceiling 12 s.
acc_fnc_settle = {
    private _u = _this;
    private _n = 0;
    private _end = diag_tickTime + 12;
    private _f = diag_frameNo;
    waitUntil {
        if (diag_frameNo != _f) then {
            _f = diag_frameNo;
            if (((_u call acc_fnc_hAbove) < 0.15 || { isTouchingGround _u }) && { vectorMagnitude velocity _u < 0.2 }) then { _n = _n + 1 } else { _n = 0 };
        };
        _n >= 15 || { diag_tickTime > _end }
    };
    _n >= 15
};

// unit call acc_fnc_damage: [damage, legs, all hit points]
acc_fnc_damage = {
    [damage _this, _this getHitPointDamage "HitLegs", (getAllHitPointsDamage _this) param [2, []]]
};

// What the server has of a unit's position and direction, asked with public variables (the mod's remote-execution whitelist is not ours to use).
if (isServer) then {
    "acc_q" addPublicVariableEventHandler {
        (_this select 1) params ["_unit", "_id", "_client"];
        acc_a = [_id, getPosASL _unit, getDir _unit];
        if (isMultiplayer) then { _client publicVariableClient "acc_a" };
    };
};
// unit call acc_fnc_serverHasMe: on a dedicated server, polls until the server has the unit within 0.1 m and 3 degrees of where it is here; ceiling 5 s.
acc_fnc_serverHasMe = {
    private _u = _this;
    if (!isMultiplayer) exitWith { true };
    private _ok = false;
    private _end = diag_tickTime + 5;
    while { !_ok && { diag_tickTime < _end } } do {
        private _id = diag_tickTime;
        acc_a = nil;
        acc_q = [_u, _id, clientOwner];
        publicVariableServer "acc_q";
        [{ !isNil "acc_a" && { (acc_a select 0) == _id } }, 2] call acc_fnc_poll;
        if (!isNil "acc_a" && { (acc_a select 0) == _id }) then {
            private _dd = abs ((((acc_a select 2) - getDir _u) + 540) mod 360 - 180);
            _ok = ((acc_a select 1) distance (getPosASL _u)) < 0.1 && { _dd < 3 };
        };
    };
    _ok
};

// A watcher's check line, logged again by the server with the watcher's name.
if (isServer) then {
    "acc_report" addPublicVariableEventHandler {
        (_this select 1) params ["_id", "_ok", "_detail", "_who"];
        if !([_id] call acc_fnc_want) exitWith {};
        diag_log text format ["AGH_CHECK|%1|%2|%3 machine=%4 reportedTo=server ace=%5", _id, ["FAIL", "PASS"] select _ok, _detail, _who, acc_ace];
    };
};

// [ids, case] call acc_fnc_wantCase: true when the filter is empty, names one of the ids with no case, or names
// "<id>#<case>" for one of them. A case is one height or one way of letting go, so one case can be run again alone.
acc_fnc_wantCase = {
    params ["_ids", "_case"];
    (acc_only isEqualTo []) || { (_ids findIf { (_x in acc_only) || { (_x + "#" + _case) in acc_only } }) >= 0 }
};

// ---------------------------------------------------------------- MP-01: the drawn rope against the server's rope
// [p, a, b] call acc_fnc_segDist: the distance from p to the segment from a to b.
acc_fnc_segDist = {
    params ["_p", "_a", "_b"];
    private _ab = _b vectorDiff _a;
    private _l2 = _ab vectorDotProduct _ab;
    if (_l2 < 1e-9) exitWith { _p distance _a };
    private _t = (((_p vectorDiff _a) vectorDotProduct _ab) / _l2) max 0 min 1;
    _p distance (_a vectorAdd (_ab vectorMultiply _t))
};
// [points, line] call acc_fnc_ropeOff: how far the furthest of the points lies from the polyline through line.
acc_fnc_ropeOff = {
    params ["_pts", "_line"];
    private _worst = 0;
    {
        private _p = _x;
        private _d = 1e9;
        if (count _line == 1) then { _d = _p distance (_line select 0) } else {
            for "_i" from 0 to (count _line - 2) do { _d = _d min ([_p, _line select _i, _line select (_i + 1)] call acc_fnc_segDist) };
        };
        _worst = _worst max _d;
    } forEach _pts;
    _worst
};
// [label, kind, anchor, server's points] call acc_fnc_drawCompare, scheduled, on a machine with a player: MP-01's bar for
// this machine's drawn rope (agh_ropeDrawn, spec/07-tech-stack.md, section 6.4) against the server's rope (section 6.5):
// every drawn point within 1 m of the server's rope and every point of the server's rope within 1 m of the drawn one;
// it hangs the same way: its top within 1 m of the anchor, every point more than 0.5 m above the ground within 1 m
// across of the line straight down from its top, and its lowest point on the ground (the long rope is longer than the
// drop); and no point within 100 m of the map origin. A still rope ("still") may take up to 3 s to agree; a moving one
// ("moving") is compared once, as the server's rope arrives. Then it says it is done (acc_drawAck_<machine>).
acc_fnc_drawCompare = {
    params ["_label", "_kind", "_anchor", "_srv"];
    private _end = diag_tickTime + ([0, 3] select (_kind == "still"));
    private _t0 = diag_tickTime;
    private _ok = false;
    private _detail = "";
    while { true } do {
        private _pts = _anchor getVariable ["agh_ropeDrawn", []];
        private _n = count _pts;
        private _atOrigin = { ((_x select 0) ^ 2 + (_x select 1) ^ 2) < 10000 } count (_pts + _srv);
        private _offA = if (_n > 0 && { count _srv > 0 }) then { [_pts, _srv] call acc_fnc_ropeOff } else { 1e9 };
        private _offB = if (_n > 1 && { count _srv > 0 }) then { [_srv, _pts] call acc_fnc_ropeOff } else { 1e9 };
        private _top = _pts param [0, [0, 0, 0]];
        private _topOff = _top distance (getPosASL _anchor);
        private _across = 0;
        private _low = 1e9;
        {
            private _gz = getTerrainHeightASL _x;
            if ((_x select 2) > _gz + 0.5) then { _across = _across max (_x distance2D _top) };
            _low = _low min ((_x select 2) - _gz);
        } forEach _pts;
        _ok = _n > 1 && { _atOrigin == 0 } && { _offA <= 1 } && { _offB <= 1 } && { _topOff <= 1 } && { _across <= 1 } && { abs _low <= 0.3 };
        _detail = format ["%1 kind=%2 points=%3 serverPoints=%4 worstOffServer=%5 worstServerOff=%6 topToAnchor=%7 worstAcross=%8 lowestAboveGround=%9 atOrigin=%10 seconds=%11",
            _label, _kind, _n, count _srv, _offA toFixed 3, _offB toFixed 3, _topOff toFixed 2, _across toFixed 2, _low toFixed 2, _atOrigin, (diag_tickTime - _t0) toFixed 2];
        if (_ok || { diag_tickTime > _end }) exitWith {};
        uiSleep 0.05;
    };
    ["MP-01-drawn", _ok, _detail] call acc_fnc_log;
    missionNamespace setVariable ["acc_drawAck_" + acc_machine, _label];
    if (isMultiplayer) then { publicVariable ("acc_drawAck_" + acc_machine) };
};
if (isServer) then {
    // The server's rope: what the rope's state poses through the hands the server sees (spec/07-tech-stack.md, section 6.5).
    "acc_drawQ" addPublicVariableEventHandler {
        (_this select 1) params ["_label", "_kind", "_anchor"];
        acc_drawA = [_label, _kind, _anchor, [_anchor, [_anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose];
        publicVariable "acc_drawA";
    };
};
if (hasInterface && { isMultiplayer }) then {
    "acc_drawA" addPublicVariableEventHandler { (_this select 1) spawn acc_fnc_drawCompare };
};
// [label, kind, anchor, machines] call acc_fnc_drawSample, on the climber's machine: has every machine with a player
// compare its drawn rope with the server's now, and polls until each has (ceiling 6 s).
acc_fnc_drawSample = {
    params ["_label", "_kind", "_anchor", "_machines"];
    if (isMultiplayer) then {
        acc_drawQ = [_label, _kind, _anchor];
        publicVariableServer "acc_drawQ";
    } else {
        [_label, _kind, _anchor, [_anchor, [_anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose] spawn acc_fnc_drawCompare;
    };
    private _all = [{ (_machines findIf { (missionNamespace getVariable ["acc_drawAck_" + _x, ""]) != _label }) < 0 }, 6] call acc_fnc_poll;
    if (!_all) then { ["MP-01-drawn", false, format ["%1 not compared on %2", _label, _machines select { (missionNamespace getVariable ["acc_drawAck_" + _x, ""]) != _label }]] call acc_fnc_log };
    _all
};
