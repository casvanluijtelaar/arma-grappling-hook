// Run by research/tests/run-test.ps1: starts throw_probe.sqf, then throws three test hooks and one HandGrenade
// the vanilla way with forceWeaponFire, and ends the run. ACE's and AGT's own throw keys are in-game checks:
// with -Manual, manual.sqf starts the probe and leaves the throwing to the player.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") exitWith { [] execVM "manual.sqf"; };
    player allowDamage false;
    player setDir 0;
    private _h = [] execVM "throw_probe.sqf";
    waitUntil { scriptDone _h };
    sleep 2;
    for "_i" from 1 to 3 do {
        player forceWeaponFire ["AGHT_muzzle_hook_grenadeSim", "AGHT_muzzle_hook_grenadeSim"];
        ["DRIVE_THREW", ["AGHT_muzzle_hook_grenadeSim", _i, "hooksLeft", {_x == "AGHT_mag_hook_grenadeSim"} count magazines player]] call AGHT_throw_log;
        sleep 6;
    };
    player forceWeaponFire ["HandGrenadeMuzzle", "HandGrenadeMuzzle"];
    ["DRIVE_THREW", ["HandGrenadeMuzzle", 1, "grenadesLeft", {_x == "HandGrenade"} count magazines player]] call AGHT_throw_log;
    sleep 8;
    ["DRIVE_DONE", getLoadedModsInfo apply { _x select 1 }] call AGHT_throw_log;
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
