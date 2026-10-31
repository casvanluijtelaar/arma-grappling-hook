// AGHT engine test: weapons-on-rope. See README.md.
// Singleplayer, the player must be a rifleman with a rifle and a pistol (e.g. B_Soldier_F).
// Run from the debug console: [] execVM "weapons.sqf";

private _log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_WPN %1 %2 t=%3", _tag, _data, time];
    diag_log _line;
    systemChat _line;
};
["version", productVersion] call _log;

// Config flags of the candidate states.
private _moves = configFile >> getText (configOf player >> "moves") >> "States";
{
    private _c = _moves >> _x;
    [format ["config %1", _x], [
        "exists", isClass _c,
        "disableWeapons", getNumber (_c >> "disableWeapons"),
        "disableWeaponsLong", getNumber (_c >> "disableWeaponsLong"),
        "showHandGun", getNumber (_c >> "showHandGun"),
        "showWeaponAim", getNumber (_c >> "showWeaponAim"),
        "enableOptics", getNumber (_c >> "enableOptics"),
        "canPullTrigger", getNumber (_c >> "canPullTrigger"),
        "weaponIK", getArray (_c >> "weaponIK"),
        "stamina", getNumber (_c >> "stamina")
    ]] call _log;
} forEach ["LadderCivilStatic", "LadderCivilUpLoop", "LadderCivilDownLoop", "LadderRifleStatic", "LadderRifleUpLoop", "LadderRifleDownLoop", "AmovPercMstpSrasWpstDnon", "AmovPercMstpSnonWnonDnon"];

private _state = { ["state", ["currentWeapon", currentWeapon player, "currentMuzzle", currentMuzzle player, "anim", animationState player, "primary", primaryWeapon player, "handgun", handgunWeapon player]] call _log; };

private _primary = primaryWeapon player;
private _helper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_helper hideObjectGlobal true;
_helper setPosASL ((getPosASL player) vectorAdd [0, 0, 3]);
_helper setDir getDir player;
player attachTo [_helper, [0, 0, 0]];
player setDir 0;
call _state;

hint "Step 1: selectWeapon handgun (rifle should go on the back)";
player selectWeapon handgunWeapon player;
sleep 5; call _state;

hint "Step 2: LadderCivilStatic with the pistol selected";
player switchMove ["LadderCivilStatic"];
sleep 5; call _state;

hint "Step 3: pistol standing state while attached. Try to aim (right mouse) and fire now.";
player switchMove ["AmovPercMstpSrasWpstDnon"];
sleep 5; call _state;
// A scripted shot in place of the player pulling the trigger: ammo before and after.
private _ammo = player ammo handgunWeapon player;
player forceWeaponFire [handgunWeapon player, "Single"];
sleep 1;
["step 3 forceWeaponFire", ["ammoBefore", _ammo, "ammoAfter", player ammo handgunWeapon player]] call _log;
sleep 9; call _state;

hint "Step 4: SwitchWeapon 299 (put every weapon away)";
player action ["SwitchWeapon", player, player, 299];
sleep 5; call _state;

hint "Step 5: detach and select the rifle again";
detach player;
deleteVehicle _helper;
player switchMove [""];
player selectWeapon _primary;
sleep 5; call _state;
hint "done";
["done", ""] call _log;
