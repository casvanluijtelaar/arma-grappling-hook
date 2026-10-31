// Runs on every player and on every headless client. Each sends a request naming its own unit; in multiplayer p1 also
// sends one naming another player's unit (forged).
[] spawn {
    waitUntil { !isNull player && { time > 1 } };
    diag_log format ["AGHT_OWNER_SENT sender=%1 clientOwner=%2 time=%3", player, clientOwner, time];
    [player, player] remoteExecCall ["AGHT_fnc_whoAmI", 2];
    if (isMultiplayer && { vehicleVarName player == "p1" }) then {
        private _others = { allPlayers - [player] - entities "HeadlessClient_F" };
        waitUntil { sleep 0.5; count call _others > 0 };
        [player, (call _others) select 0] remoteExecCall ["AGHT_fnc_whoAmI", 2];
    };
};
