// Engine test grapple-gun-no-ammo. See ../README.md. Needs the aght_t08 addon from ../../hook-projectile/addons.
AGHT_tag = format ["AGHT_GUN owner=%1 server=%2", clientOwner, isServer];
AGHT_hookOutA = false;
AGHT_hookOutB = false;
AGHT_hookOutSeconds = 5; // stands in for the time a hook is out on its line

AGHT_fnc_state = {
    params ["_label"];
    diag_log format ["%1 STATE %2 weaponState=%3 handgunMags=%4 ammoA=%5 allMags=%6",
        AGHT_tag, _label, weaponState player, handgunMagazine player, player ammo "AGHT_gun_A",
        magazinesAmmoFull player select { (_x select 0) select [0, 5] == "AGHT_" }];
};

AGHT_fnc_equipA = {
    player removeWeapon handgunWeapon player;
    player addMagazine "AGHT_mag_gunhook";
    player addWeapon "AGHT_gun_A";
    player selectWeapon "AGHT_gun_A";
    AGHT_hookOutA = false;
    ["equipA"] call AGHT_fnc_state;
};

AGHT_fnc_equipB = {
    player removeWeapon handgunWeapon player;
    player addWeapon "AGHT_gun_B";
    player selectWeapon "AGHT_gun_B";
    AGHT_hookOutB = false;
    ["equipB"] call AGHT_fnc_state;
};

// Approach A: the engine fires the one round; script refills it when the hook is back.
AGHT_fnc_onFiredA = {
    params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile"];
    if (_weapon != "AGHT_gun_A") exitWith {};
    AGHT_hookOutA = true;
    ["firedA"] call AGHT_fnc_state;
    [] spawn {
        private _until = diag_tickTime + AGHT_hookOutSeconds;
        waitUntil { diag_tickTime >= _until };
        player setAmmo ["AGHT_gun_A", 1];
        AGHT_hookOutA = false;
        ["refilledA"] call AGHT_fnc_state;
    };
};

// Approach B: no magazine; the fire key is caught and a projectile is created by script.
AGHT_fnc_fireB = {
    if (currentWeapon player != "AGHT_gun_B") exitWith {};
    if (AGHT_hookOutB) exitWith { diag_log format ["%1 B refused: hook out", AGHT_tag]; };
    AGHT_hookOutB = true;
    private _dir = player weaponDirection "AGHT_gun_B";
    private _pos = (eyePos player) vectorAdd (_dir vectorMultiply 1);
    private _shot = createVehicle ["AGHT_ammo_gunhook", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
    _shot setPosASL _pos;
    _shot setVectorDirAndUp [_dir, [0, 0, 1]];
    _shot setVelocity (_dir vectorMultiply 80);
    diag_log format ["%1 B created shot=%2 type=%3 local=%4 parents=%5 info=%6",
        AGHT_tag, _shot, typeOf _shot, local _shot, getShotParents _shot, getShotInfo _shot];
    _shot addEventHandler ["HitPart", {
        params ["_p", "_hitEntity", "_owner", "_pos", "_vel", "_normal", "_components", "_radius", "_surface"];
        diag_log format ["%1 B HITPART entity=%2 pos=%3 normal=%4 surface=%5", AGHT_tag, typeOf _hitEntity, _pos, _normal, _surface];
    }];
    _shot addEventHandler ["Deleted", { diag_log format ["%1 B DELETED", AGHT_tag]; }];
    [] spawn {
        private _until = diag_tickTime + AGHT_hookOutSeconds;
        waitUntil { diag_tickTime >= _until };
        AGHT_hookOutB = false;
        diag_log format ["%1 B hook back", AGHT_tag];
    };
};

if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        player addEventHandler ["FiredMan", { _this call AGHT_fnc_onFiredA }];
        player addEventHandler ["Reloaded", {
            diag_log format ["%1 RELOADED %2", AGHT_tag, _this];
        }];
        player addEventHandler ["Put", { diag_log format ["%1 PUT %2", AGHT_tag, _this]; }];
        player addEventHandler ["Take", { diag_log format ["%1 TAKE %2", AGHT_tag, _this]; }];
        // The fire input, caught whatever weapon is in hand.
        AGHT_uaeh = addUserActionEventHandler ["defaultAction", "Activate", {
            diag_log format ["%1 defaultAction weapon=%2 ammo=%3", AGHT_tag, currentWeapon player, player ammo currentWeapon player];
            [] call AGHT_fnc_fireB;
        }];
        diag_log format ["%1 START version=%2 uaeh=%3", AGHT_tag, productVersion, AGHT_uaeh];
        [] call AGHT_fnc_equipA;
        hint "AGHT grapple-gun-no-ammo ready";
    };
};

// Run by research/tests/run-test.ps1: drive the steps without a person, or with -Manual leave them to one.
if (hasInterface && { fileExists "aght_run.sqf" }) then {
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") then { [] execVM "manual.sqf"; }
    else { [] execVM "drive.sqf"; };
};
