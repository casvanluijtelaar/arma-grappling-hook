// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init. On the server: the gun state of every unit that takes up a grapple gun, twice a second
// (agh_fnc_gunWatch); a respawned unit starts with no gun state, as the engine hands it the variables of the
// unit that died. On a machine with a player: the gun's handlers on each unit it controls
// (agh_fnc_gunClient); a spare of the gun's hidden magazine in the inventory goes, so no hook but its own is
// ever loaded (ITM-04, C9); and while the player rides a line with the grapple gun in hand, the trigger gives
// the gun's dry click, which the riding pose, in which no weapon fires, would not (ITM-04).
#include "script_component.hpp"

if (isServer) then {
    addMissionEventHandler ["EntityRespawned", {
        params ["_new"];
        if (!isNil { _new getVariable "agh_gunState" }) then { _new setVariable ["agh_gunState", nil, true] };
    }];
    [{ call agh_fnc_gunWatch }, 0.5] call CBA_fnc_addPerFrameHandler;
};

if (!hasInterface) exitWith {};

["unit", {
    params ["_unit"];
    [_unit] call agh_fnc_gunClient;
}, true] call CBA_fnc_addPlayerEventHandler;

[{
    if (!isNull player && { "agh_gun_hook" in magazines player }) then { player removeMagazines "agh_gun_hook" };
}, 0.5] call CBA_fnc_addPerFrameHandler;

addUserActionEventHandler ["defaultAction", "Activate", {
    if (isNull player || { isNil "agh_climb_hold" } || { !(agh_climb_hold getOrDefault ["line", false]) }) exitWith {};
    if ((agh_climb_hold get "unit") isNotEqualTo player || { currentWeapon player isNotEqualTo "agh_gun" } || { !isNull findDisplay 602 }) exitWith {};
    (getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "drySound")) params [["_file", ""], ["_volume", 1], ["_pitch", 1], ["_distance", 10]];
    if (_file isEqualTo "") exitWith {};
    if ((_file select [0, 1]) isEqualTo "\") then { _file = _file select [1] };
    if ((_file find ".") < 0) then { _file = _file + ".wss" };
    playSound3D [_file, player, false, eyePos player, _volume, _pitch, _distance, 0, true];
    agh_gun_dryAt = time;
}];
