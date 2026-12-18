// @check ITM-04 A grapple gun taken up in place of the loaded one, from a crate or by a script in one go, holds its hook and fires
// @tags acceptance acceptance-m04 ITM-04 US-028 M04-001
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// ITM-04: the gun needs nothing to fire but its own hook; docs/grapple-gun.md, "The gun's state":
// a unit that takes a gun up whose own hook is not out has it LOADED, so a gun from the arsenal, a
// crate or the editor is loaded within half a second, and on LOADED the server puts the hook in the
// gun with one round. Two cases, each staged alike: p1 stands 12 m from the face, carries no gun
// for 2 s, then one, and waits until it is loaded (M04's "loaded"), no hook out. Then it takes
// another, empty gun in place of the loaded one:
// 1. "crate": from a weapon holder beside it with the engine's own take action (TakeWeapon), as a
//    player swaps guns at a crate; the loaded gun goes into the holder.
// 2. "script": removeWeapon and addWeapon of agh_gun in one frame, as a loadout or arsenal script
//    gives a gun.
// Each case records whether within 3 s (six of the server's looks) the gun in hand holds one round,
// and if it does fires it into the open sky (M04's "skyShot"). The last step holds both: each gun
// taken up holds its hook and fires.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
acc_m04_swap = [];

{
    _x params ["_case"];
    [format ["%1: a gun taken up in place of the loaded one", _case], {
        params ["_top", "_fy", "_unit", "_case"];
        private _m4 = call skd_lib_acceptance_m04;
        [_unit, _top, _fy, 12, 0, 180] call (_m4 get "standAt");
        ["p1", { player removeWeapon "agh_gun"; true }] call skd_fnc_on;
        [2] call (_m4 get "pass");
        ["p1", { player addWeapon "agh_gun"; player selectWeapon "agh_gun"; true }] call skd_fnc_on;
        ["p1", _unit] call (_m4 get "loaded");
        private _holder = objNull;
        if (_case isEqualTo "crate") then {
            _holder = ["GroundWeaponHolder", ["p1", { (getPosASL player) vectorAdd [0, 1, 0] }] call skd_fnc_on, 0] call skd_fnc_create;
            ["p1", { (_this select 0) addWeaponCargoGlobal ["agh_gun", 1]; true }, [_holder]] call skd_fnc_on;
            ["p1", { count (weaponCargo (_this select 0)) == 1 }, "the holder offers one empty gun (the check's staging)", 5, [_holder]] call skd_fnc_waitUntil;
            ["p1", { player action ["TakeWeapon", _this select 0, "agh_gun"]; true }, [_holder]] call skd_fnc_on;
            ["p1", { ((weaponsItemsCargo (_this select 0)) apply { _x select 4 }) isEqualTo [["agh_gun_hook", 1]] }, "p1 took the holder's gun and left its loaded one there (the check's staging)", 10, [_holder]] call skd_fnc_waitUntil;
        } else {
            ["p1", { player removeWeapon "agh_gun"; player addWeapon "agh_gun"; player selectWeapon "agh_gun"; true }] call skd_fnc_on;
        };
        private _ok = ["p1", { (handgunWeapon player) isEqualTo "agh_gun" && { (player ammo "agh_gun") == 1 } }, "the gun taken up holds its hook", 3] call skd_fnc_tryWaitUntil;
        private _seen = [
            ["p1", { [handgunWeapon player, player ammo "agh_gun", currentWeapon player, player getVariable ["agh_gunState", ""], magazinesAmmoFull player] }] call skd_fnc_on,
            ["server", { (_this select 0) getVariable ["agh_gunState", ""] }, [_unit]] call skd_fnc_on
        ];
        [format ["%1, 3 s after the gun was taken up: p1 [handgun, rounds, current weapon, gun state p1 reads, magazines]; the server's gun state", _case], _seen] call skd_fnc_evidence;
        private _fired = false;
        if (_ok) then {
            (([_top, _fy] call (_m4 get "skyShot")) select 0) params ["_fire"];
            _fired = (_fire select 3) isEqualTo "agh_gun_hook";
            ["p1", _unit] call (_m4 get "loaded");
        };
        if (!isNull _holder) then { ["p1", { deleteVehicle (_this select 0); true }, [_holder]] call skd_fnc_on };
        acc_m04_swap pushBack [_case, _ok, _fired];
    }, [_top, _fy, _unit, _case]] call skd_fnc_step;
} forEach [["crate"], ["script"]];

["each gun taken up in place of the loaded one holds its hook and fires", {
    ["[case, holds one round within 3 s, fired]", acc_m04_swap] call skd_fnc_evidence;
    [acc_m04_swap, "==", [["crate", true, true], ["script", true, true]], "each gun taken up in place of the loaded one holds its hook within 3 s and fires"] call skd_fnc_expect;
}, []] call skd_fnc_step;
