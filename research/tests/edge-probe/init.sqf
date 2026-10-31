// Runs the edge probe in singleplayer preview. See README.md.
if (!isServer) exitWith {};
[] spawn {
    sleep 1;
    diag_log format ["AGHT_EDGE START version=%1 mods=%2", productVersion,
        (getLoadedModsInfo apply { _x select 1 }) joinString ","];
    private _classes = call compile preprocessFileLineNumbers "classes.sqf";
    [_classes] call AGHT_fnc_runRow;
    hint "AGHT edge probe done, see RPT";
    if (fileExists "aght_run.sqf") then { [true] call compile preprocessFileLineNumbers "aght_done.sqf"; };
};
