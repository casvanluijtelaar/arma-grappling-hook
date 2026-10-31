// Runs on the server (remoteExecCall, unscheduled). The proposed Zeus gate.
params ["_unit", "_what"];
private _sender = remoteExecutedOwner;
private _ownerOk = !isMultiplayer || { owner _unit == _sender };
private _isZeus = !isNull getAssignedCuratorLogic _unit;
diag_log format ["AGHT_ZEUS request what=%1 unit=%2 sender=%3 ownerUnit=%4 ownerOk=%5 isZeus=%6 accepted=%7",
    _what, _unit, _sender, owner _unit, _ownerOk, _isZeus, _ownerOk && _isZeus];
AGHT_zeusRequests = AGHT_zeusRequests + 1;
