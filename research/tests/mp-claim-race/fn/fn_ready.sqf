// Runs on the server: a client has rope1 and is ready for the rounds.
params ["_clientOwner"];
AGHT_ready pushBackUnique _clientOwner;
diag_log format ["AGHT_RACE READY clientOwner=%1 sender=%2", _clientOwner, remoteExecutedOwner];
