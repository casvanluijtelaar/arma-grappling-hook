// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CBA's fired handler of every man, on every machine (05-integrations.md, section 4): finds the mod's own
// thrown hook. The server notes each throw it sees, when, where the thrower stood and which item: a landing report
// counts only for a throw noted here that no report has answered yet (AUTH-03, agh_fnc_srvLanding).
// The thrower's machine alone records where the hook left the hand, gives the throw its speed from the reach
// settings (THR-01, agh_fnc_throwSpeed), and follows the hook to its first contact (agh_fnc_hookContact).
#include "..\script_component.hpp"

params ["_unit", "_weapon", "", "", "_ammo", "_magazine", "_projectile"];
if (_ammo != "agh_ammo_hook") exitWith {};

// The server notes the throw whether or not it has the hook: for a remote thrower whose hook touches within a
// frame or two of leaving the hand, the server's fired event comes with no projectile (finding M01-006).
if (isServer) then {
    private _seen = (_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 };
    _seen pushBack [time, getPosASL _unit, _magazine];
    _unit setVariable ["agh_throw_seen", _seen];
};
if (isNull _projectile) exitWith {};
// Every machine with a player that sees the hook leave steps its own loose rope at it (ROPE-11, C18).
if (agh_physLive) then { [_projectile, _magazine, getPosASL _projectile] call agh_fnc_simLoose };
if (!local _unit) exitWith {};

// A throw takes its speed from the reach settings; the grapple gun fires the hook at the gun's own speed (C9).
if (_weapon isEqualTo "Throw") then {
    private _dir = vectorNormalized (velocity _projectile);
    _projectile setVelocity (_dir vectorMultiply ([_dir select 2] call agh_fnc_throwSpeed));
} else {
    // The engine fires a magazine at its own speed, the throw's; the gun's is its own hook's.
    private _dir = vectorNormalized (velocity _projectile);
    _projectile setVelocity (_dir vectorMultiply getNumber (configFile >> "CfgMagazines" >> "agh_gun_hook" >> "initSpeed"));
};
_projectile setVariable ["agh_throw", [_unit, _magazine, getPosASL _projectile]];
_projectile addEventHandler ["HitPart", {
    params ["_projectile", "_object", "", "_pos", "_velocity", "_normal"];
    [_projectile, _pos, _normal, _object, _velocity] call agh_fnc_hookContact;
}];
// A hook that glances off the ground touched it there.
_projectile addEventHandler ["Deflected", {
    params ["_projectile", "_pos", "_velocity", "_object"];
    [_projectile, _pos, [surfaceNormal _pos, [0, 0, 1]] select (!isNull _object), _object, _velocity] call agh_fnc_hookContact;
}];
// A hook that goes without touching anything (into water, out of the world) still lands where it was last.
_projectile addEventHandler ["Deleted", {
    params ["_projectile"];
    [_projectile, getPosASL _projectile, [0, 0, 1], objNull, velocity _projectile] call agh_fnc_hookContact;
}];
