// Server side of mp-claim-race. The server is the only writer of the rope's holder.
AGHT_results = [];     // per round: [mode, round, grantedCount, [frames]]
AGHT_round = 0;
AGHT_mode = "unscheduled";
AGHT_running = false;
AGHT_ready = [];       // clientOwner of every client that has rope1 and is ready

// rope1 stands in for a rope.
rope1 = createVehicle ["Land_Can_V3_F", [20, 20, 0], [], 0, "CAN_COLLIDE"];
publicVariable "rope1";

diag_log format ["AGHT_RACE START version=%1 dedicated=%2", productVersion, isDedicated];

// Start the rounds once two clients are ready.
[] spawn {
    waitUntil { sleep 0.5; count AGHT_ready >= 2 };
    "AGHT ready" remoteExec ["hint", -2];
    if (!AGHT_running) then { [] call AGHT_fnc_startRounds; };
};
