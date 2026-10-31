// Runs on the remaining client after the other one left; the server logs owners (owner works only there).
private _things = missionNamespace getVariable ["AGHT_clientThings", []];
{
    diag_log format ["AGHT_DC report %1 null=%2 local=%3", _x, isNull _x, local _x];
} forEach _things;
[_things] remoteExecCall ["AGHT_fnc_serverOwners", 2];
hint format ["Things: %1", _things apply { isNull _x }];
