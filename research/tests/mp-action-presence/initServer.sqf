// Variant D: the server installs the action on every client, JIP included.
createMarker ["respawn_west", getPosATL rope1];
remoteExecCall ["AGHT_fnc_installD", -2, true];
// A player-hosted server is not reached by target -2; install locally there.
if (hasInterface) then { [] call AGHT_fnc_installD; };
