// Runs on the server: a client is in, with its machine ID as it sees it and as the server sees it.
params ["_name", "_clientOwner", "_unit"];
AGHT_dcHello set [_name, [_clientOwner, _unit, diag_tickTime]];
diag_log format ["AGHT_DC hello name=%1 clientOwner=%2 sender=%3 unit=%4 ownerUnit=%5",
    _name, _clientOwner, remoteExecutedOwner, _unit, owner _unit];
