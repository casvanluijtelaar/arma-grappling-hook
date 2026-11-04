// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [soundClass, positionASL] call agh_fnc_playSound, on the server: plays one of the mod's CfgSounds once at
// the point, for every player within its distance (FB-02, SIG-01, C13). One playSound3D reaches every machine.
// Raises the server's local event agh_soundPlayed with [soundClass, positionASL].
#include "..\script_component.hpp"

params ["_class", "_pos"];
if (!isServer) exitWith {};
(getArray (configFile >> "CfgSounds" >> _class >> "sound")) params ["_file", ["_volume", 1], ["_pitch", 1], ["_distance", 50]];
playSound3D [_file, objNull, false, _pos, _volume, _pitch, _distance];
["agh_soundPlayed", [_class, _pos]] call CBA_fnc_localEvent;
