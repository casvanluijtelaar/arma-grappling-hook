// Runs rope-hang.sqf at mission start and ends the run when it is done (run-test.ps1).
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    private _h = [] execVM "rope-hang.sqf";
    waitUntil { scriptDone _h };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
