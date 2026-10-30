// Server side of mp-claim-race. The server is the only writer of the rope's holder.
AGHT_results = [];     // per round: [mode, round, grantedCount, [frames]]
AGHT_round = 0;
AGHT_mode = "unscheduled";
AGHT_running = false;

diag_log format ["AGHT_RACE START version=%1 dedicated=%2", productVersion, isDedicated];

[] spawn {
    waitUntil { sleep 1; count (allPlayers - entities "HeadlessClient_F") >= 2 };
    "AGHT ready" remoteExec ["hint", -2];
    sleep 20;
    if (!AGHT_running) then { [] call AGHT_fnc_startRounds; };
};
