// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [shooter, lengthOut, line] call agh_fnc_gunReel, on the server: the gun reels its hook in (GUN-03, GUN-04).
// The gun is REELING for the line's length out divided by the reel-in speed, then the hook is back
// (agh_fnc_gunReelEnd). A line, if one is up, shares when its reel started and how long it takes, agh_reelAt in
// CBA_missionTime and agh_reelTime, so every machine draws it reeling in toward the shooter and nothing of it
// stays on the edge; at the end it goes. The reel is the server's own: agh_gun_reels lists
// [shooter, endTime, carriers, line], the carriers being whoever took up the gun meanwhile (GUN-03).
#include "..\script_component.hpp"

params ["_unit", "_length", ["_line", objNull]];
if (!isServer || {isNull _unit}) exitWith {};
private _t = ((_length min agh_gunRange) max 0) / agh_reelSpeed;
[_unit, "REELING"] call agh_fnc_gunSetState;
if (!isNull _line) then {
    _line setVariable ["agh_reelAt", CBA_missionTime, true];
    _line setVariable ["agh_reelTime", _t, true];
};
private _end = time + _t;
agh_gun_reels = (agh_gun_reels select { (_x select 0) isNotEqualTo _unit }) + [[_unit, _end, [], _line]];
[{ _this call agh_fnc_gunReelEnd }, [_unit, _end], _t] call CBA_fnc_waitAndExecute;
