// Runs on the server: a client has logged its actions at start and after respawn.
params ["_name"];
AGHT_actDone pushBackUnique _name;
diag_log format ["AGHT_ACT done %1", _name];
