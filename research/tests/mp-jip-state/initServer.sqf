// Server side of mp-jip-state.
AGHT_ropes = [];
for "_i" from 1 to 3 do {
    private _r = createVehicle ["Land_Can_V3_F", [10 * _i, 10, 0], [], 0, "CAN_COLLIDE"];
    _r setVariable ["AGHT_id", _i, true];
    _r setVariable ["AGHT_length", 15, true];
    _r setVariable ["AGHT_holder", objNull, true];
    AGHT_ropes pushBack _r;
    // One JIP statement per rope, tied to the rope object.
    [_r] remoteExecCall ["AGHT_fnc_ropeAdded", -2, _r];
};
(AGHT_ropes select 1) setVariable ["AGHT_holder", missionNamespace getVariable ["p1", objNull], true];
"3 ropes created" remoteExec ["hint", -2];

addMissionEventHandler ["PlayerConnected", {
    params ["_id", "_uid", "_name", "_jip", "_owner"];
    diag_log format ["AGHT_JIP server PlayerConnected owner=%1 jip=%2 time=%3", _owner, _jip, time];
    if (_jip) then {
        private _snapshot = AGHT_ropes select { !isNull _x } apply {
            [_x, _x getVariable "AGHT_length", _x getVariable "AGHT_holder"]
        };
        [_snapshot] remoteExecCall ["AGHT_fnc_connectPush", _owner];
    };
}];

// The sequence: once p1 is in, mutate the ropes, then have p2 join in progress and wait for its report.
AGHT_jipDone = [];
[] spawn {
    private _t = diag_tickTime;
    waitUntil { sleep 0.25; count (allPlayers select { name _x == "p1" }) > 0 || { diag_tickTime - _t > 120 } };
    [] call AGHT_fnc_mutate;
    diag_log "AGHT_TEST|START|p2";
    _t = diag_tickTime;
    waitUntil { sleep 0.25; "p2" in AGHT_jipDone || { diag_tickTime - _t > 180 } };
    ["p2" in AGHT_jipDone] call compile preprocessFileLineNumbers "aght_done.sqf";
};
