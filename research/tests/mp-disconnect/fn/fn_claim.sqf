// Runs on the server (remoteExecCall, unscheduled).
params ["_rope", "_unit"];
if (isMultiplayer && { owner _unit != remoteExecutedOwner }) exitWith {};
if (isNull (_rope getVariable ["AGHT_holder", objNull])) then {
    _rope setVariable ["AGHT_holder", _unit, true];
};
diag_log format ["AGHT_DC claim unit=%1 holder=%2", _unit, _rope getVariable "AGHT_holder"];
