// Run by research/tests/run-test.ps1: runs dump_40mm_wells.sqf at mission start and ends the run.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    diag_log text format ["AGHT_GL_MODS|%1", (getLoadedModsInfo apply { _x select 1 }) joinString ","];
    private _h = [] execVM "dump_40mm_wells.sqf";
    waitUntil { scriptDone _h };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
