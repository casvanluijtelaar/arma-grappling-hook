params ["_player", "_didJIP"];
diag_log format ["AGHT_ACT init player=%1 didJIP=%2", _player, _didJIP];

// A: once on the player, as Advanced Grappling did.
_player addAction ["A: once on player", { hint "A" }];

// B: on the player, re-added on every respawn.
AGHT_fnc_addB = { (_this select 0) addAction ["B: re-added on respawn", { hint "B" }]; };
[_player] call AGHT_fnc_addB;
_player addEventHandler ["Respawn", { params ["_new"]; [_new] call AGHT_fnc_addB; }];

// C: on the rope object, on this machine only (addAction has local effect).
rope1 addAction ["C: on rope", { hint "C" }, nil, 1.5, true, true, "", "_this distance _target < 4"];
