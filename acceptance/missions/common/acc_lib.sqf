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
