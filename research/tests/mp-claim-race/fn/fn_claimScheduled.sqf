// Runs on the server, scheduled (sent with remoteExec). The uiSleep between the
// check and the write lets the scheduler run the other client's request in between.
// This is the pattern the mod must NOT use; the test measures how often it fails.
params ["_rope", "_unit"];
if (!isServer) exitWith {};

AGHT_frames pushBack diag_frameNo;

private _holder = _rope getVariable ["AGHT_holder", objNull];
uiSleep 0;
if (isNull _holder) then {
    _rope setVariable ["AGHT_holder", _unit, true];
    AGHT_granted pushBack _unit;
    [true] remoteExecCall ["AGHT_fnc_reply", remoteExecutedOwner];
} else {
    [false] remoteExecCall ["AGHT_fnc_reply", remoteExecutedOwner];
};
