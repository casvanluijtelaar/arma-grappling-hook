// Client side of mp-claim-race: tells the server it is ready once rope1 has arrived; the server
// then drives rounds through AGHT_fnc_goRound.
params ["_player", "_didJIP"];
diag_log format ["AGHT_RACE CLIENT clientOwner=%1 player=%2", clientOwner, _player];
[] spawn {
    waitUntil { !isNil "rope1" && { !isNull player } };
    [clientOwner] remoteExecCall ["AGHT_fnc_ready", 2];
};
