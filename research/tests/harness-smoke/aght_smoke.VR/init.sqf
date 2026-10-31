if (isServer) exitWith {};
[] spawn {
    waitUntil { !isNull player || !hasInterface };
    sleep 2;
    private _r = format ["role=%1|clientOwner=%2|hasInterface=%3|unit=%4", ["hc", "player"] select hasInterface, clientOwner, hasInterface, typeOf player];
    diag_log ("AGHT_SMOKE|client|" + _r);
    [_r] remoteExecCall ["AGHT_fnc_smokeReport", 2];
};
