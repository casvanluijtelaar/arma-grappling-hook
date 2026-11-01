// AGHT engine test: rope-mp-sync, the scroll actions of a manual run (run-test.ps1 -Manual).
// The rope hangs from a quad bike 12 m up, 10 m ahead of p1; red arrows mark its ends where the server has
// them. Each client looks whether it draws the rope from the quad bike down to the lower arrow.
call compile preprocessFileLineNumbers "aght_manual.sqf";

["Start the late client p2", {
    [{ diag_log "AGHT_TEST|START|p2"; }] call AGHT_fnc_onServer;
    hint "p2 starts in its own window; it joins in progress.";
}] call AGHT_fnc_manualAction;

["Server: move the anchor 3 m sideways, then mark the ends again", {
    [{
        AGHT_syncAnchor setPosASL ((getPosASL AGHT_syncAnchor) vectorAdd [3, 0, 0]);
        diag_log format ["AGHT_SYNC server moved anchor to %1", getPosASL AGHT_syncAnchor];
        [] spawn { sleep 5; call AGHT_fnc_syncMarkEnds; };
    }] call AGHT_fnc_onServer;
}] call AGHT_fnc_manualAction;

["Server: mark the rope's ends again", { [{ call AGHT_fnc_syncMarkEnds; }] call AGHT_fnc_onServer; }] call AGHT_fnc_manualAction;

["Log the rope as this machine sees it", {
    private _r = missionNamespace getVariable ["AGHT_syncRope", objNull];
    diag_log format ["AGHT_SYNC %1 manual look ropeNull=%2 ends=%3 segs=%4", name player, isNull _r,
        if (isNull _r) then { [] } else { ropeEndPosition _r }, if (isNull _r) then { -1 } else { count ropeSegments _r }];
}] call AGHT_fnc_manualAction;

[] spawn {
    waitUntil { !isNull player };
    private _anchor = missionNamespace getVariable ["AGHT_syncAnchor", objNull];
    if (!isNull _anchor) then { player setDir (player getDir _anchor); };
    hint "Manual run: look at the quad bike in the air ahead. Does a rope hang from it to the lower red arrow?";
};
