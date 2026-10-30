// Runs on each client. Waits for the agreed server time, then sends the claim in
// that frame. remoteExecCall runs the server function unscheduled; remoteExec runs
// it scheduled.
params ["_go", "_mode"];
if (!hasInterface) exitWith {};

[_go, _mode] spawn {
    params ["_go", "_mode"];
    waitUntil { serverTime >= _go };
    if (_mode == "unscheduled") then {
        [rope1, player] remoteExecCall ["AGHT_fnc_claim", 2];
    } else {
        [rope1, player] remoteExec ["AGHT_fnc_claimScheduled", 2];
    };
};
