// Run by research/tests/run-test.ps1: runs hold.sqf with each method in turn on the first player's machine,
// then ends the run. How each method looks and feels is the user's in-game check: with -Manual, manual.sqf
// gives every player scroll actions for it instead.
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil { time > 1 && { !isNull player } };
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith {
        if (!isMultiplayer || { name player == "p1" }) then { player setDir 0; };
        [] execVM "manual.sqf";
    };
    if (isMultiplayer && { name player != "p1" }) exitWith {};
    player setDir 0;
    {
        private _h = [_x] execVM "hold.sqf";
        waitUntil { scriptDone _h };
        sleep 3;
    } forEach ["attach", "svt", "setpos"];
    if (isMultiplayer) then { AGHT_holdDone = true; publicVariableServer "AGHT_holdDone"; }
    else { [true] call compile preprocessFileLineNumbers "aght_done.sqf"; };
};
