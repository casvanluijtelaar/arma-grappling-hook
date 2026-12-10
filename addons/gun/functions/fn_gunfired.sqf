// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CBA's fired handler of every man, on every machine: a shot of the grapple gun (PR-03). The server counts a
// shot only from a gun it has LOADED (a unit that carries the gun and has no state yet is LOADED): it notes the
// shot, when, where the shooter stood and the item agh_gun_hook, for the report that answers it (AUTH-03,
// agh_fnc_claimShot), and the gun is HOOK_OUT. A shot from a gun the server has out is no shot of the mod's: it
// makes no line and no miss. A hook the server hears nothing of within AGH_GUN_LOST seconds is a miss beyond the
// maximum range, so a lost report never leaves the gun out.
// The shooter's machine alone follows its hook: its first contact is reported as a thrown hook's is
// (agh_fnc_hookContact), and once it is further from the muzzle than the maximum range, it is gone and the
// miss is reported (agh_fnc_srvGunMiss, GUN-06).
#include "..\script_component.hpp"

params ["_unit", "", "", "", "_ammo", "", "_projectile"];
if (_ammo != "agh_ammo_gun") exitWith {};

if (isServer && { (_unit getVariable ["agh_gunState", "LOADED"]) isEqualTo "LOADED" }) then {
    private _seen = (_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 };
    _seen pushBack [time, getPosASL _unit, "agh_gun_hook"];
    _unit setVariable ["agh_throw_seen", _seen];
    [_unit, "HOOK_OUT"] call agh_fnc_gunSetState;
    private _shot = (_unit getVariable ["agh_gun_shot", 0]) + 1;
    _unit setVariable ["agh_gun_shot", _shot];
    [{
        params ["_unit", "_shot"];
        if (isNull _unit || { (_unit getVariable ["agh_gun_shot", 0]) != _shot } || { (_unit getVariable ["agh_gunState", ""]) isNotEqualTo "HOOK_OUT" }) exitWith {};
        _unit setVariable ["agh_throw_seen", (_unit getVariable ["agh_throw_seen", []]) select { (_x select 2) isNotEqualTo "agh_gun_hook" }];
        ["agh_snd_miss", getPosASL _unit] call agh_fnc_playSound;
        [_unit, agh_gunRange, objNull] call agh_fnc_gunReel;
        ["agh_decided", [_unit, "agh_gun_hook", "miss", "outOfReach"]] call CBA_fnc_localEvent;
    }, [_unit, _shot], AGH_GUN_LOST] call CBA_fnc_waitAndExecute;
};
if (!local _unit || { isNull _projectile }) exitWith {};

private _origin = getPosASL _projectile;
_projectile setVariable ["agh_throw", [_unit, "agh_gun_hook", _origin]];
_projectile addEventHandler ["HitPart", {
    params ["_projectile", "_object", "", "_pos", "_velocity", "_normal"];
    [_projectile, _pos, _normal, _object, _velocity] call agh_fnc_hookContact;
}];
_projectile addEventHandler ["Deflected", {
    params ["_projectile", "_pos", "_velocity", "_object"];
    [_projectile, _pos, [surfaceNormal _pos, [0, 0, 1]] select (!isNull _object), _object, _velocity] call agh_fnc_hookContact;
}];
_projectile addEventHandler ["Deleted", {
    params ["_projectile"];
    [_projectile, getPosASL _projectile, [0, 0, 1], objNull, velocity _projectile] call agh_fnc_hookContact;
}];
// The range: each frame until the hook is gone or reported.
[{
    params ["_args", "_pfh"];
    _args params ["_projectile", "_origin", "_unit"];
    if (isNull _projectile || { (_projectile getVariable ["agh_throw", []]) isEqualTo [] }) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler };
    if (((getPosASL _projectile) distance _origin) > agh_gunRange) then {
        [_pfh] call CBA_fnc_removePerFrameHandler;
        _projectile setVariable ["agh_throw", []];
        [_unit] remoteExecCall ["agh_fnc_srvGunMiss", 2];
        deleteVehicle _projectile;
    };
}, 0, [_projectile, _origin, _unit]] call CBA_fnc_addPerFrameHandler;
