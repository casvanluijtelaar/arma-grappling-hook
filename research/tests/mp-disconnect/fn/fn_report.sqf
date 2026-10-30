// Runs on the remaining client after the other one left.
private _things = missionNamespace getVariable ["AGHT_clientThings", []];
{
    diag_log format ["AGHT_DC report %1 null=%2 local=%3", _x, isNull _x, local _x];
} forEach _things;
// owner works only on the server; ask it.
[[_things], {
    params ["_t"];
    { diag_log format ["AGHT_DC server owner %1 = %2", _x, owner _x]; } forEach _t;
}] remoteExec ["call", 2];
hint format ["Things: %1", _things apply { isNull _x }];
