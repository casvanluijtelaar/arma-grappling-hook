// Drives the grapple-gun-no-ammo steps without a person (research/tests/run-test.ps1); init.sqf starts it when
// the runner's aght_run.sqf is in the mission. In place of the player: forceWeaponFire pulls the trigger,
// reload presses reload, and gun B's fire is AGHT_fnc_fireB called directly (the function the defaultAction
// handler calls). Dragging the magazine in the inventory, the fire key itself, and a second client watching
// are in-game checks.
waitUntil { !isNull player && { time > 1 } && { handgunWeapon player == "AGHT_gun_A" } };
player setDir 0;
private _wall = createVehicle ["Land_Mil_WallBig_4m_F", player getRelPos [10, 0], [], 0, "CAN_COLLIDE"];
_wall setDir 0;
private _fire = {
    params ["_label"];
    private _before = player ammo "AGHT_gun_A";
    player forceWeaponFire ["AGHT_gun_A", "Single"];
    sleep 0.5;
    diag_log format ["%1 DRIVE %2 ammoBefore=%3 ammoAfter=%4 mag=%5", AGHT_tag, _label, _before, player ammo "AGHT_gun_A", handgunMagazine player];
};

// Step 1: fire, then twice more and reload while the hook is out.
["step1 fire"] call _fire;
sleep 1;
["step1 trigger while out 1"] call _fire;
["step1 trigger while out 2"] call _fire;
reload player;
sleep 1;
["step1 after reload while out"] call AGHT_fnc_state;
// Step 2: after the refill.
waitUntil { sleep 0.25; !AGHT_hookOutA };
sleep 1;
["step2 fire after refill"] call _fire;
// Step 3: fire, then the magazine state with the hook out (the empty magazine in the gun or not).
waitUntil { sleep 0.25; !AGHT_hookOutA };
sleep 1;
["step3 fire"] call _fire;
["step3 hook out"] call AGHT_fnc_state;
waitUntil { sleep 0.25; !AGHT_hookOutA };
sleep 1;
// Step 4: a spare magazine; fire, then reload while the hook is out.
player addMagazine "AGHT_mag_gunhook";
["step4 spare added"] call AGHT_fnc_state;
["step4 fire"] call _fire;
reload player;
sleep 3;
["step4 after reload while out"] call AGHT_fnc_state;
waitUntil { sleep 0.25; !AGHT_hookOutA };
sleep 1;
["step4 after refill"] call AGHT_fnc_state;

// Step 5: gun B.
[] call AGHT_fnc_equipB;
sleep 1;
[] call AGHT_fnc_fireB;
sleep 1;
[] call AGHT_fnc_fireB;
waitUntil { sleep 0.25; !AGHT_hookOutB };
sleep 1;
[] call AGHT_fnc_fireB;
sleep 6;
diag_log format ["%1 DRIVE done", AGHT_tag];
[true] call compile preprocessFileLineNumbers "aght_done.sqf";
