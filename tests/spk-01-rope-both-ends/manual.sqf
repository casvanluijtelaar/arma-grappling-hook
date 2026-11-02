// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01, the scroll actions of a manual run (run-test.ps1 -Manual). See README.md.
// The ropes hang from the two shops 35 m north of where the players start.
call compile preprocessFileLineNumbers "aght_manual.sqf";

["SPK-01: start the late client p3", {
    [[], { diag_log "AGHT_TEST|START|p3" }] call AGHT_fnc_onServer;
}] call AGHT_fnc_manualAction;

// A small sphere at every segment where the server has it, so each player sees whether the rope they
// draw runs through the server's rope. Used again, it marks the server's rope as it is then.
["SPK-01: mark the server's rope", {
    [[], {
        { deleteVehicle _x } forEach (missionNamespace getVariable ["SPK_marks", []]);
        SPK_marks = [];
        {
            { private _m = createVehicle ["Sign_Sphere25cm_F", [0, 0, 0], [], 0, "CAN_COLLIDE"]; _m setPosASL _x; SPK_marks pushBack _m } forEach ([_x # 1] call SPK_fnc_segs);
        } forEach SPK_ropes;
        diag_log format ["AGHT_SPK|manual|marked %1 segments", count SPK_marks];
    }] call AGHT_fnc_onServer;
}] call AGHT_fnc_manualAction;

["SPK-01: remove the marks", {
    [[], { { deleteVehicle _x } forEach (missionNamespace getVariable ["SPK_marks", []]); SPK_marks = [] }] call AGHT_fnc_onServer;
}] call AGHT_fnc_manualAction;

// Compares this player's rope with the server's now; the result shows in chat and in the server's RPT.
["SPK-01: compare my rope with the server's", {
    [[name player], { params ["_who"]; [format ["manual-%1-%2", _who, round time], [_who], 8, false] call SPK_fnc_check }] call AGHT_fnc_onServer;
}] call AGHT_fnc_manualAction;
