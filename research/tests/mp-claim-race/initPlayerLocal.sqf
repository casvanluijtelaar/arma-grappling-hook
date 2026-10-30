// Client side of mp-claim-race: nothing to do at start; the server drives rounds
// through AGHT_fnc_goRound.
params ["_player", "_didJIP"];
diag_log format ["AGHT_RACE CLIENT clientOwner=%1 player=%2", clientOwner, _player];
