// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CBA's fired handler of every man, on every machine (05-integrations.md, section 4): finds the mod's own
// hook in flight, a thrown hook from the hand or a gun hook fired by the grapple gun (C9). The server notes each throw it sees, when, where the thrower
// stood, which item, whether the gun fired it and how fast the thrower moved: a landing report
// counts only for a throw noted here that no report has answered yet (AUTH-03, agh_fnc_srvLanding).
// The thrower's machine alone records where the hook left the hand, gives the throw the launch speed setting
// (THR-01), and follows the hook to its first contact (agh_fnc_hookContact).
#include "..\script_component.hpp"

params ["_unit", "_weapon", "", "", "_ammo", "_magazine", "_projectile"];
if (_ammo != "agh_ammo_hook") exitWith {};

// The server notes the throw whether or not it has the hook: for a remote thrower whose hook touches within a
// frame or two of leaving the hand, the server's fired event comes with no projectile (finding M01-006).
if (isServer) then {
    private _seen = (_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 };
    _seen pushBack [time, getPosASL _unit, _magazine, ["thrown", "gun"] select (_weapon isEqualTo "agh_gun"), vectorMagnitude velocity vehicle _unit];
    _unit setVariable ["agh_throw_seen", _seen];
};
if (isNull _projectile) exitWith {};
// Every machine with a player that sees the hook leave draws the bare hook at it, and the thrower's machine makes its
// loose rope, once the hook has its speed and place below (ROPE-11, C18).
if (!local _unit) exitWith { [_projectile, _magazine, false] call agh_fnc_looseStart };

// A throw leaves at the thrown hook's launch speed setting (THR-01); the grapple gun fires the hook at its own (C9, GUN-06).
if (_weapon isEqualTo "Throw") then {
    private _dir = vectorNormalized (velocity _projectile);
    _projectile setVelocity (_dir vectorMultiply agh_throwSpeed);
} else {
    // The grapple gun fires every gun hook at its launch speed setting (GUN-06), where its shooter aims, from 0.8 m before the eyes along
    // it (C9), so the hook goes where the crosshair is, whatever way the gun's model points in the frame of the shot,
    // and never touches the shooter as it leaves. A player aims where their view looks, the crosshair at its centre;
    // another unit where its eyes look.
    private _dir = vectorNormalized (if (_unit isEqualTo player) then {
        (AGLToASL (positionCameraToWorld [0, 0, 1])) vectorDiff (AGLToASL (positionCameraToWorld [0, 0, 0]))
    } else { eyeDirection _unit });
    _projectile setPosASL ((eyePos _unit) vectorAdd (_dir vectorMultiply 0.8));
    _projectile setVelocity (_dir vectorMultiply agh_gunSpeed);
    // The game's reload of the gun takes the version it last fired first (agh_fnc_gunReload).
    _unit setVariable ["agh_gunLast", _magazine];
};
_projectile setVariable ["agh_throw", [_unit, _magazine, getPosASL _projectile, velocity _projectile, time]];
_projectile addEventHandler ["HitPart", {
    params ["_projectile", "_object", "", "_pos", "_velocity", "_normal"];
    [_projectile, _pos, _normal, _object, _velocity] call agh_fnc_hookContact;
}];
// A hook that glances off the ground touched it there.
_projectile addEventHandler ["Deflected", {
    params ["_projectile", "_pos", "_velocity", "_object"];
    [_projectile, _pos, [surfaceNormal _pos, [0, 0, 1]] select (!isNull _object), _object, _velocity, true] call agh_fnc_hookContact;
}];
// A hook that goes without touching anything, as out of the world, still lands where it was last. One that falls into the
// sea sinks and touches the bed.
_projectile addEventHandler ["Deleted", {
    params ["_projectile"];
    [_projectile, getPosASL _projectile, [0, 0, 1], objNull, velocity _projectile, true] call agh_fnc_hookContact;
}];
[_projectile, _magazine, true] call agh_fnc_looseStart;
