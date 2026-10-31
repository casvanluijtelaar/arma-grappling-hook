// Runs on the server: a client that joined in progress has logged what it received.
params ["_name"];
diag_log format ["AGHT_JIP server jipDone name=%1 sender=%2", _name, remoteExecutedOwner];
AGHT_jipDone pushBackUnique _name;
