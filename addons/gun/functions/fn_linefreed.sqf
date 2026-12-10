// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineFreed, on the server, from agh_fnc_setHolder: the rider has left the line, by climbing
// over, letting go, reaching the ground, falling down or dying (GUN-03). The gun reels the line in over its
// length out then, from the hook to the shooter's hands, at most the gun's range. A shooter who is gone takes the
// line with them at once (PLAT-09).
#include "..\script_component.hpp"

params ["_line"];
if (isNull _line || {_line getVariable ["agh_rope_removed", false]} || {!isNil { _line getVariable "agh_reelAt" }}) exitWith {};
private _shooter = _line getVariable ["agh_shooter", objNull];
if (isNull _shooter) exitWith { [_line] call agh_fnc_lineRemove };
([_line] call agh_fnc_lineGeom) params ["_hook"];
private _out = _hook distance ((getPosASL _shooter) vectorAdd [0, 0, AGH_ROPE_HANDS_UP]);
[_shooter, _out, _line] call agh_fnc_gunReel;
