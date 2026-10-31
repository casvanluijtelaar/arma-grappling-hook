// Server side of mp-disconnect. The sequence at the end drives the test.
AGHT_dcHandle = 0;
AGHT_dcPlayer = 0;
AGHT_dcUser = 0;
AGHT_dcReports = 0;
AGHT_dcHello = createHashMap; // name -> [clientOwner, unit, time]
rope1 = createVehicle ["Land_Can_V3_F", [20, 20, 0], [], 0, "CAN_COLLIDE"];
rope1 setVariable ["AGHT_holder", objNull, true];
publicVariable "rope1";
createMarker ["respawn_west", getPosATL rope1];

addMissionEventHandler ["HandleDisconnect", {
    params ["_unit", "_id", "_uid", "_name"];
    if ((rope1 getVariable ["AGHT_holder", objNull]) isEqualTo _unit) then {
        rope1 setVariable ["AGHT_holder", objNull, true];
    };
    AGHT_dcHandle = AGHT_dcHandle + 1;
    diag_log format ["AGHT_DC HandleDisconnect unit=%1 uid=%2 time=%3 holderAfter=%4",
        _unit, _uid, diag_tickTime, rope1 getVariable ["AGHT_holder", objNull]];
    false // do not keep the unit as AI
}];

addMissionEventHandler ["PlayerDisconnected", {
    params ["_id", "_uid", "_name", "_jip", "_owner"];
    AGHT_dcPlayer = AGHT_dcPlayer + 1;
    diag_log format ["AGHT_DC PlayerDisconnected owner=%1 uid=%2 time=%3", _owner, _uid, diag_tickTime];
}];

addMissionEventHandler ["OnUserDisconnected", {
    params ["_networkId"];
    AGHT_dcUser = AGHT_dcUser + 1;
    diag_log format ["AGHT_DC OnUserDisconnected networkId=%1 time=%2", _networkId, diag_tickTime];
}];

addMissionEventHandler ["EntityDeleted", {
    params ["_entity"];
    if (typeOf _entity == "Land_Can_V3_F") then {
        diag_log format ["AGHT_DC EntityDeleted %1 time=%2", _entity, diag_tickTime];
    };
}];

// The sequence: p2 holds rope1 and creates local things, then leaves the mission; p1 reports. p2's
// game is restarted and joins again, does the same, then its process is ended as a crash would;
// p1 reports again. Clients are reached by the machine ID they sent in AGHT_fnc_hello.
AGHT_dc_until = {
    params ["_cond", "_ceiling", "_what"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.25; (call _cond) || { diag_tickTime - _t > _ceiling } };
    private _ok = call _cond;
    diag_log format ["AGHT_DC wait %1 ok=%2 seconds=%3", _what, _ok, diag_tickTime - _t];
    _ok
};
AGHT_dc_owner = { params ["_n"]; (AGHT_dcHello getOrDefault [_n, [-1]]) select 0 };
AGHT_dc_holdAndMake = {
    private _target = ["p2"] call AGHT_dc_owner;
    diag_log format ["AGHT_DC make target=%1", _target];
    rope1 setVariable ["AGHT_holder", objNull, true];
    missionNamespace setVariable ["AGHT_clientThings", [], true];
    [] remoteExecCall ["AGHT_fnc_makeLocalThings", _target];
    [{ !isNull (rope1 getVariable ["AGHT_holder", objNull])
        && { count (missionNamespace getVariable ["AGHT_clientThings", []]) == 3 } }, 30, "p2 holds rope1 and made things"] call AGHT_dc_until;
    diag_log format ["AGHT_DC holder=%1 things=%2", rope1 getVariable ["AGHT_holder", objNull], missionNamespace getVariable ["AGHT_clientThings", []]];
};
AGHT_dc_phaseReport = {
    params ["_phase"];
    private _before = AGHT_dcReports;
    diag_log format ["AGHT_DC phase %1 report events handle=%2 player=%3 user=%4", _phase, AGHT_dcHandle, AGHT_dcPlayer, AGHT_dcUser];
    { diag_log format ["AGHT_DC server sees %1 null=%2 owner=%3", _x, isNull _x, if (isNull _x) then { -1 } else { owner _x }]; }
        forEach (missionNamespace getVariable ["AGHT_clientThings", []]);
    [] remoteExecCall ["AGHT_fnc_report", ["p1"] call AGHT_dc_owner];
    [{ AGHT_dcReports > _before }, 30, "p1 report"] call AGHT_dc_until;
};

[] spawn {
    [{ "p1" in AGHT_dcHello && { "p2" in AGHT_dcHello } }, 120, "both players in"] call AGHT_dc_until;

    // 1. p2 leaves the mission (as Abort does).
    [] call AGHT_dc_holdAndMake;
    private _h = AGHT_dcHandle; private _p = AGHT_dcPlayer; private _u = AGHT_dcUser;
    diag_log format ["AGHT_DC phase leave start time=%1", diag_tickTime];
    [] remoteExecCall ["AGHT_fnc_leave", ["p2"] call AGHT_dc_owner];
    [{ AGHT_dcHandle > _h && { AGHT_dcPlayer > _p } }, 60, "leave: HandleDisconnect and PlayerDisconnected"] call AGHT_dc_until;
    [{ AGHT_dcUser > _u }, 20, "leave: OnUserDisconnected"] call AGHT_dc_until;
    ["leave"] call AGHT_dc_phaseReport;

    // 2. p2's game is restarted and joins again, then its process is ended.
    private _old = ["p2"] call AGHT_dc_owner;
    diag_log "AGHT_TEST|START|p2";
    [{ !((["p2"] call AGHT_dc_owner) in [-1, _old]) }, 180, "p2 back with a new machine ID"] call AGHT_dc_until;
    [] call AGHT_dc_holdAndMake;
    _h = AGHT_dcHandle; _p = AGHT_dcPlayer; _u = AGHT_dcUser;
    diag_log format ["AGHT_DC phase crash start time=%1", diag_tickTime];
    diag_log "AGHT_TEST|KILL|p2";
    [{ AGHT_dcHandle > _h && { AGHT_dcPlayer > _p } && { AGHT_dcUser > _u } }, 300, "crash: all three events"] call AGHT_dc_until;
    ["crash"] call AGHT_dc_phaseReport;

    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
