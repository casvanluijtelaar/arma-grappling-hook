// Engine test hook-ground-item. See ../README.md. Runs on every machine.
// Needs the aght_t08 addon from ../../hook-projectile/addons.
AGHT_tag = format ["AGHT_DROP owner=%1 server=%2", clientOwner, isServer];
diag_log format ["%1 START version=%2", AGHT_tag, productVersion];

// Server only: put one hook magazine on the ground in a holder of the given class.
AGHT_fnc_drop = {
    params ["_holderClass", "_magClass", "_posATL"];
    if (!isServer) exitWith {};
    private _holder = createVehicle [_holderClass, _posATL, [], 0, "CAN_COLLIDE"];
    _holder addMagazineCargoGlobal [_magClass, 1];
    _holder addEventHandler ["Deleted", {
        params ["_h"];
        diag_log format ["%1 HOLDER DELETED %2", AGHT_tag, typeOf _h];
    }];
    _holder addEventHandler ["ContainerClosed", {
        params ["_container", "_unit"];
        diag_log format ["%1 HOLDER CLOSED by=%2 left=%3", AGHT_tag, name _unit, magazineCargo _container];
    }];
    diag_log format ["%1 DROPPED holder=%2 class=%3 isClass=%4 pos=%5 cargo=%6",
        AGHT_tag, _holder, _holderClass, isClass (configFile >> "CfgVehicles" >> _holderClass), getPosATL _holder, magazineCargo _holder];
    _holder
};

// Any machine: what holders and contents does this machine see near a position.
AGHT_fnc_look = {
    params ["_posATL"];
    private _found = nearestObjects [_posATL, ["WeaponHolder", "WeaponHolderSimulated"], 5];
    diag_log format ["%1 LOOK %2", AGHT_tag, _found apply { [typeOf _x, getPosATL _x, magazineCargo _x, local _x] }];
};

if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        player addEventHandler ["Take", {
            params ["_unit", "_container", "_item"];
            diag_log format ["%1 TAKE item=%2 from=%3 class=%4", AGHT_tag, _item, _container, typeOf _container];
        }];
        hint "AGHT hook-ground-item ready";
    };
};

// Run by research/tests/run-test.ps1: drive the steps without a person, or with -Manual leave them to one.
if (fileExists "aght_run.sqf") then {
    if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") then { [] execVM "manual.sqf"; }
    else { [] execVM "drive.sqf"; };
};
