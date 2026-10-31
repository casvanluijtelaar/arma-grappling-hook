// Runs on a joining client, sent by the server from PlayerConnected.
params ["_snapshot"];
diag_log format ["AGHT_JIP client connectPush snapshot=%1 time=%2 frame=%3", _snapshot, time, diag_frameNo];
AGHT_jipPushed = true;
