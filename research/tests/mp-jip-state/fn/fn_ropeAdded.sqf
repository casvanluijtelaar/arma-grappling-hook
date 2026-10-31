// Runs on clients, from the JIP queue for a joining client.
params ["_rope"];
diag_log format ["AGHT_JIP client ropeAdded rope=%1 null=%2 jip=%3 vars=%4 time=%5 frame=%6",
    _rope, isNull _rope, isRemoteExecutedJIP,
    [_rope getVariable "AGHT_id", _rope getVariable "AGHT_length", _rope getVariable "AGHT_holder"],
    time, diag_frameNo];
AGHT_jipRopes = (missionNamespace getVariable ["AGHT_jipRopes", 0]) + 1;
