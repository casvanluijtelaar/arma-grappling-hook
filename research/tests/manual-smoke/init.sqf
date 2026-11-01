// Run by research/tests/run-test.ps1 -Manual: shows text, plays a sound on request and logs what the person
// at the screen reports, so a manual run shows whether this machine renders and plays the game.
// Unattended, it logs the same start line and ends the run.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    diag_log format ["AGHT_MSMOKE start version=%1", productVersion];
    if !((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith {
        [true] call compile preprocessFileLineNumbers "aght_done.sqf";
    };
    call compile preprocessFileLineNumbers "aght_manual.sqf";
    ["Play a sound", { playSound "Alarm"; }] call AGHT_fnc_manualAction;
    ["I can see the game and use it", { hint "Logged: seen."; }] call AGHT_fnc_manualAction;
    ["I can hear the sound", { hint "Logged: heard."; }] call AGHT_fnc_manualAction;
    while { true } do {
        hintSilent format ["AGHT manual smoke\n\nmission time %1 s\n\nScroll the mouse wheel for the actions.\nEsc opens the pause menu with the debug console.", round time];
        sleep 1;
    };
};
