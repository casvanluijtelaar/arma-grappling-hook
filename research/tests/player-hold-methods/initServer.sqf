// Run by research/tests/run-test.ps1 on a dedicated server: ends the run when p1 has run all three methods.
if (!isDedicated) exitWith {};
[] spawn {
    waitUntil { sleep 1; !isNil "AGHT_holdDone" };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
