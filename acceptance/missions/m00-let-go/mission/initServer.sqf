call compile preprocessFileLineNumbers "acc_lib.sqf";
// The test building: a castle tower, its east lip about 18 m above the ground.
acc_tower = createVehicle ["Land_Castle_01_tower_F", [1300, 500, 0], [], 0, "CAN_COLLIDE"];
acc_tower setDir 0;
acc_tower setPosATL [1300, 500, 0];
publicVariable "acc_tower";
if (!isMultiplayer) exitWith {};
[] spawn {
    // Start the late client once a rope is up.
    private _up = [{ (missionNamespace getVariable ["agh_ropeCount", 0]) > 0 }, 300] call acc_fnc_poll;
    diag_log text "AGH_TEST|START|p3";
    private _all = [{ !isNil "acc_p1done" }, 1500] call acc_fnc_poll;
    private _w = [{ !isNil "acc_watch_p2" && { !isNil "acc_watch_p3" } }, 60] call acc_fnc_poll;
    if !(_up && _all && _w) then {
        diag_log text format ["AGH_CHECK|acc-flow|FAIL|ropeUp=%1 climberDone=%2 watchersDone=%3 machine=server", _up, _all, _w];
    };
    [_up && _all && _w] call compile preprocessFileLineNumbers "agh_done.sqf";
};
