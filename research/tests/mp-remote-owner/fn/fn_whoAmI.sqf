// Runs on the server. _sender is the caller's own unit as the caller passed it;
// _claimed is the unit the caller asks to act for (a forged request names another).
params ["_sender", "_claimed"];
diag_log format [
    "AGHT_OWNER version=%1 isMultiplayer=%2 isDedicated=%3 hasInterface=%4 isRemoteExecuted=%5 remoteExecutedOwner=%6 clientOwner(server)=%7 sender=%8 ownerSender=%9 claimed=%10 ownerClaimed=%11 match=%12",
    productVersion, isMultiplayer, isDedicated, hasInterface,
    isRemoteExecuted, remoteExecutedOwner, clientOwner,
    _sender, owner _sender, _claimed, owner _claimed,
    owner _claimed == remoteExecutedOwner
];
// Each distinct sender and claimed pair counts once.
AGHT_owner_seen = missionNamespace getVariable ["AGHT_owner_seen", []];
AGHT_owner_seen pushBackUnique [_sender, _claimed];
