// Drives the hook-projectile steps without a person (research/tests/run-test.ps1); init.sqf starts it on
// every machine when the runner's aght_run.sqf is in the mission. On VR instead of Stratis: a flat-roofed
// Land_Cargo_HQ_V1_F is placed 15 m north of p1. A script cannot aim, so the roof-edge throws are left out:
// p1 throws each hook north (at the building), south and east (open ground), and fires the 40mm hook level
// north (into the building) and south (open ground). On a dedicated server p2 stands 20 m, then 150 m, from p1.
private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
private _mp = (_run get "setup") == "dedicated";

// The dedicated server ends the run when p1 reports it is done.
if (isDedicated) exitWith {
    waitUntil { sleep 1; !isNil "AGHT_projDone" };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
if (!hasInterface) exitWith {};
waitUntil { !isNull player && { time > 1 } };

// p2 keeps itself at AGHT_p2Dist metres east of p1.
if (_mp && { name player != "p1" }) exitWith {
    while { true } do {
        waitUntil { sleep 0.5; !isNil "AGHT_p2Dist" && { !isNil "AGHT_p1" } };
        private _want = AGHT_p2Dist;
        player setPosATL ((getPosATL AGHT_p1) vectorAdd [_want, 0, 0]);
        diag_log format ["%1 DRIVE p2 at %2 m from p1", AGHT_tag, round (player distance AGHT_p1)];
        waitUntil { sleep 0.5; AGHT_p2Dist != _want };
    };
};

AGHT_p1 = player;
publicVariable "AGHT_p1";
player setDir 0;
private _house = createVehicle ["Land_Cargo_HQ_V1_F", player getRelPos [15, 0], [], 0, "CAN_COLLIDE"];
_house setDir 0;
diag_log format ["%1 DRIVE building %2 at %3 bbox=%4", AGHT_tag, typeOf _house, getPosATL _house, boundingBoxReal _house];

private _round = {
    params ["_label"];
    {
        _x params ["_muzzle"];
        {
            player setDir _x;
            sleep 1;
            player forceWeaponFire [_muzzle, _muzzle];
            diag_log format ["%1 DRIVE %2 threw %3 dir=%4", AGHT_tag, _label, _muzzle, _x];
            sleep 10;
        } forEach [0, 180, 90];
    } forEach [["AGHT_muzzle_hook_grenadeSim"], ["AGHT_muzzle_hook_shellSim"]];
    {
        player setDir _x;
        player addWeaponItem ["arifle_MX_GL_F", ["AGHT_mag_hook_40mm", 1, "GL_3GL_F"], true];
        player selectWeapon "GL_3GL_F";
        sleep 2;
        player forceWeaponFire ["GL_3GL_F", "Single"];
        diag_log format ["%1 DRIVE %2 fired 40mm dir=%3 loaded=%4", AGHT_tag, _label, _x, "AGHT_mag_hook_40mm" in (primaryWeaponMagazine player)];
        sleep 10;
    } forEach [0, 180];
    player setDir 0;
};

if (_mp) then {
    waitUntil { sleep 0.5; count (allPlayers select { name _x == "p2" }) > 0 };
    AGHT_p2Dist = 20; publicVariable "AGHT_p2Dist";
    sleep 3;
    ["p2 at 20 m"] call _round;
    AGHT_p2Dist = 150; publicVariable "AGHT_p2Dist";
    sleep 3;
    ["p2 at 150 m"] call _round;
    AGHT_projDone = true; publicVariableServer "AGHT_projDone";
} else {
    ["sp"] call _round;
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
diag_log format ["%1 DRIVE done", AGHT_tag];
