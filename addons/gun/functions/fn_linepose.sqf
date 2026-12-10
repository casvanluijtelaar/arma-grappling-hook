// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line, hands] call agh_fnc_linePose: the points, ASL, that the grapple gun's line is drawn through, in pieces
// of at most AGH_ROPE_SEG: straight from its hook to the gun in the hands (an ASL point; [] for where they fired
// from). While it reels in, the hook moves from the lip toward the hands over the reel's time, so the line
// shortens to nothing (GUN-03). Computed from the line's state and the hands alone, so every machine that has
// the state gets the same points (MP-01); agh_fnc_ropePose answers for a line with these.
#include "..\script_component.hpp"

params ["_line", ["_hands", []]];
([_line] call agh_fnc_lineGeom) params ["_hook", "", "_bottom"];
private _end = [_hands, _bottom] select (_hands isEqualTo []);
private _at = _line getVariable "agh_reelAt";
if (!isNil "_at") then {
    private _k = ((CBA_missionTime - _at) / ((_line getVariable ["agh_reelTime", 0]) max 0.01)) max 0 min 1;
    _hook = _hook vectorAdd ((_end vectorDiff _hook) vectorMultiply _k);
};
private _ab = _end vectorDiff _hook;
if (vectorMagnitude _ab < 0.01) exitWith { [_end] };
private _n = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG) max 1;
private _points = [_hook];
for "_k" from 1 to _n do { _points pushBack (_hook vectorAdd (_ab vectorMultiply (_k / _n))) };
_points
