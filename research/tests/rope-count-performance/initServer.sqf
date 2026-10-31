// Runs rope-count.sqf with 10, 25, 50 and 100 ropes once a player is in, then ends the run (run-test.ps1).
[] spawn {
    waitUntil { sleep 0.5; count (allPlayers select { alive _x && { !(_x isKindOf "HeadlessClient_F") } }) > 0 };
    sleep 5;
    {
        private _h = [_x] execVM "rope-count.sqf";
        waitUntil { sleep 1; scriptDone _h };
    } forEach [10, 25, 50, 100];
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
