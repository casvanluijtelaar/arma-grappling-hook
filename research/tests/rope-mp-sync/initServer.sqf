// Once p1 is in, the server makes the rope and starts the logger everywhere; 60 s later p2 joins in
// progress and runs the logger itself (initPlayerLocal.sqf). The run ends when p2's logger is done.
// With -Manual the server marks the rope's ends as it sees them, and p2 starts when a player asks.
[] spawn {
    waitUntil { sleep 0.5; count (allPlayers select { name _x == "p1" }) > 0 };
    sleep 5;
    [] execVM "rope-sync-server.sqf";
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith {
        sleep 10;
        call AGHT_fnc_syncMarkEnds;
    };
    sleep 60;
    diag_log "AGHT_TEST|START|p2";
    private _t = diag_tickTime;
    waitUntil { sleep 1; (missionNamespace getVariable ["AGHT_syncDone", ""]) == "p2" || { diag_tickTime - _t > 300 } };
    [(missionNamespace getVariable ["AGHT_syncDone", ""]) == "p2"] call compile preprocessFileLineNumbers "aght_done.sqf";
};

// Manual run: a red arrow at each end of the rope where the server has it, so a client can see whether
// its own rope meets them. Called again after the anchor moves.
AGHT_fnc_syncMarkEnds = {
    { deleteVehicle _x } forEach (missionNamespace getVariable ["AGHT_syncMarks", []]);
    AGHT_syncMarks = (ropeEndPosition AGHT_syncRope) apply {
        private _m = createVehicle ["Sign_Arrow_Large_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _m setPos _x;
        _m
    };
    diag_log format ["AGHT_SYNC server marked ends=%1 anchor=%2", ropeEndPosition AGHT_syncRope, getPosASL AGHT_syncAnchor];
};
