// AGHT engine test: grapple-gun-no-ammo, the scroll actions of a manual run (run-test.ps1 -Manual).
// The player holds gun A (init.sqf equips it) with a wall 10 m ahead. In-game checks: drag gun A's empty
// magazine out in the inventory, drop it, put it in the crate (A5); raise and aim gun B with no magazine
// (B7); pull the trigger on gun B with the fire key (B8: a defaultAction line). On a dedicated server, a
// second client watches gun B's hook fly (B10). The guns' lines show in the RPT as AGHT_GUN.
call compile preprocessFileLineNumbers "aght_manual.sqf";

waitUntil { !isNull player && { time > 1 } && { handgunWeapon player == "AGHT_gun_A" } };
player setDir 0;
// One wall and one crate, made by the singleplayer player or p1.
if (!isMultiplayer || { name player == "p1" }) then {
    private _wall = createVehicle ["Land_Mil_WallBig_4m_F", player getRelPos [10, 0], [], 0, "CAN_COLLIDE"];
    _wall setDir 0;
    private _crate = createVehicle ["Box_NATO_Ammo_F", player getRelPos [2, 90], [], 0, "CAN_COLLIDE"];
    clearMagazineCargoGlobal _crate; clearWeaponCargoGlobal _crate; clearItemCargoGlobal _crate;
};

["Equip gun A (one-round magazine)", { [] call AGHT_fnc_equipA; }] call AGHT_fnc_manualAction;
["Give me a spare gun A magazine", { player addMagazine "AGHT_mag_gunhook"; ["spare added"] call AGHT_fnc_state; }] call AGHT_fnc_manualAction;
["Equip gun B (no magazine)", { [] call AGHT_fnc_equipB; }] call AGHT_fnc_manualAction;
["Log the gun state", { ["manual"] call AGHT_fnc_state; }] call AGHT_fnc_manualAction;
hint "Manual run: gun A is in hand, a wall is 10 m ahead and an empty crate on your right. The gun actions are in the scroll menu.";
