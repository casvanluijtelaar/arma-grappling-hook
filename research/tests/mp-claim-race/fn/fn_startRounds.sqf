// Runs on the server. 50 rounds per mode; each round frees the rope, then tells
// every client to send its claim at the same server time.
if (!isServer || {AGHT_running}) exitWith {};
AGHT_running = true;

[] spawn {
    {
        AGHT_mode = _x;
        for "_r" from 1 to 50 do {
            AGHT_round = _r;
            rope1 setVariable ["AGHT_holder", objNull, true];
            AGHT_granted = [];
            AGHT_frames = [];
            private _go = serverTime + 2;
            [_go, AGHT_mode] remoteExecCall ["AGHT_fnc_goRound", -2];
            sleep 4;
            AGHT_results pushBack [AGHT_mode, _r, count AGHT_granted, +AGHT_frames];
            diag_log format ["AGHT_RACE ROUND mode=%1 round=%2 granted=%3 frames=%4",
                AGHT_mode, _r, AGHT_granted, AGHT_frames];
        };
        private _rows = AGHT_results select { (_x select 0) == AGHT_mode };
        diag_log format ["AGHT_RACE SUMMARY %1 rounds=%2 granted_both=%3 granted_none=%4 same_frame=%5",
            AGHT_mode,
            count _rows,
            { (_x select 2) > 1 } count _rows,
            { (_x select 2) == 0 } count _rows,
            { private _f = _x select 3; count _f == 2 && { (_f select 0) == (_f select 1) } } count _rows];
    } forEach ["unscheduled", "scheduled"];
    AGHT_running = false;
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
