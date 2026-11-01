// Runs rope-hang.sqf at mission start and ends the run when it is done (run-test.ps1).
// With -Manual, manual.sqf runs it and then gives the player scroll actions for the in-game checks.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith { [] execVM "manual.sqf"; };
    private _h = [] execVM "rope-hang.sqf";
    waitUntil { scriptDone _h };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
