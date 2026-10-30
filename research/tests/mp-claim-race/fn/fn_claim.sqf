// Runs on the server, unscheduled (sent with remoteExecCall).
// Check and write happen in one unscheduled block, with nothing between them.
params ["_rope", "_unit"];
if (!isServer) exitWith {};

AGHT_frames pushBack diag_frameNo;

// Identity check: the sender must own the unit it claims for.
if (isMultiplayer && { owner _unit != remoteExecutedOwner }) exitWith {
    diag_log format ["AGHT_RACE SPOOF unit=%1 owner=%2 sender=%3", _unit, owner _unit, remoteExecutedOwner];
};

private _holder = _rope getVariable ["AGHT_holder", objNull];
if (isNull _holder) then {
    _rope setVariable ["AGHT_holder", _unit, true];
    AGHT_granted pushBack _unit;
    [true] remoteExecCall ["AGHT_fnc_reply", remoteExecutedOwner];
} else {
    [false] remoteExecCall ["AGHT_fnc_reply", remoteExecutedOwner];
};
