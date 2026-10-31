// rope1 stands in for a rope; the respawn marker sits on it.
rope1 = createVehicle ["Land_Can_V3_F", [20, 20, 0], [], 0, "CAN_COLLIDE"];
publicVariable "rope1";
createMarker ["respawn_west", getPosATL rope1];

// Variant D: the server installs the action on every client, JIP included.
remoteExecCall ["AGHT_fnc_installD", -2, true];
// A player-hosted server is not reached by target -2; install locally there.
if (hasInterface) then { [] call AGHT_fnc_installD; };

// The sequence: every client from the start reports, then the late clients join in progress and report.
AGHT_actDone = [];
[] spawn {
    private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
    private _first = _run get "clients";
    private _late = _run get "lateClients";
    private _t = diag_tickTime;
    waitUntil { sleep 0.25; count AGHT_actDone >= _first || { diag_tickTime - _t > 120 } };
    for "_n" from (_first + 1) to (_first + _late) do { diag_log format ["AGHT_TEST|START|p%1", _n]; };
    _t = diag_tickTime;
    waitUntil { sleep 0.25; count AGHT_actDone >= _first + _late || { diag_tickTime - _t > 180 } };
    [count AGHT_actDone >= _first + _late] call compile preprocessFileLineNumbers "aght_done.sqf";
};
