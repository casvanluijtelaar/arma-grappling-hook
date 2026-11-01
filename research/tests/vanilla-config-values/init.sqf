// Runs dump.sqf at mission start and ends the run when it is done (run-test.ps1).
// With -Manual (and @aght_t08 loaded) the player gets a scroll action that opens the Virtual Arsenal instead.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith {
        call compile preprocessFileLineNumbers "aght_manual.sqf";
        ["Open the Virtual Arsenal", { ["Open", true] spawn BIS_fnc_arsenal; }] call AGHT_fnc_manualAction;
        hint "Manual run: 'Open the Virtual Arsenal' is in the scroll menu.";
    };
    private _h = [] execVM "dump.sqf";
    waitUntil { scriptDone _h };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
