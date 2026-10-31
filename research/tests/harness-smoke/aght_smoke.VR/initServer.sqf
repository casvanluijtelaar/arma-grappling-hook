diag_log format ["AGHT_SMOKE|server|init|version=%1|cba=%2", productVersion, isClass (configFile >> "CfgPatches" >> "cba_main")];
AGHT_smoke_reports = [];
"AGHT_smoke_report" addPublicVariableEventHandler {
    params ["", "_r"];
    diag_log format ["AGHT_SMOKE|server|report|%1|remoteOwner=%2", _r, remoteExecutedOwner];
};
AGHT_fnc_smokeReport = {
    params ["_r"];
    AGHT_smoke_reports pushBack _r;
    diag_log format ["AGHT_SMOKE|server|report|%1|remoteExecutedOwner=%2", _r, remoteExecutedOwner];
};
[] spawn {
    private _t = diag_tickTime;
    waitUntil { sleep 0.5; (count AGHT_smoke_reports >= 2) || (diag_tickTime - _t > 240) };
    diag_log format ["AGHT_SMOKE|server|players|%1", allPlayers apply { [name _x, typeOf _x, owner _x] }];
    diag_log format ["AGHT_SMOKE|server|DONE|reports=%1", count AGHT_smoke_reports];
    sleep 1;
    private _ok = "aghtsmoke" serverCommand "#shutdown";
    diag_log format ["AGHT_SMOKE|server|shutdown-sent|%1", _ok];
};
