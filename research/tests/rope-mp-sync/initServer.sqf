// Once p1 is in, the server makes the rope and starts the logger everywhere; 60 s later p2 joins in
// progress and runs the logger itself (initPlayerLocal.sqf). The run ends when p2's logger is done.
[] spawn {
    waitUntil { sleep 0.5; count (allPlayers select { name _x == "p1" }) > 0 };
    sleep 5;
    [] execVM "rope-sync-server.sqf";
    sleep 60;
    diag_log "AGHT_TEST|START|p2";
    private _t = diag_tickTime;
    waitUntil { sleep 1; (missionNamespace getVariable ["AGHT_syncDone", ""]) == "p2" || { diag_tickTime - _t > 300 } };
    [(missionNamespace getVariable ["AGHT_syncDone", ""]) == "p2"] call compile preprocessFileLineNumbers "aght_done.sqf";
};
