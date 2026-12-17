// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineHands: where this machine draws the grapple gun's line to, the gun in its rider's
// hands, ASL, or [] for none. The rider is the holder; while the line reels in, the shooter it reels toward.
// Read as this machine draws the unit: AGH_LINE_HANDS_UP above the feet and AGH_LINE_HANDS_OUT in front of
// them. A rider's hands are drawn only within the range tolerance, 1.5 m, of the line's path from where they
// fired to the top, and through the nearest point within it when seen outside (AUTH-06).
#include "..\script_component.hpp"

params ["_line"];
private _holder = _line getVariable ["agh_holder", objNull];
private _who = _holder;
if (isNull _who && { !isNil { _line getVariable "agh_reelAt" } }) then { _who = _line getVariable ["agh_shooter", objNull] };
if (isNull _who || {!alive _who}) exitWith { [] };
private _dir = vectorDirVisual _who;
_dir = [_dir select 0, _dir select 1, 0];
_dir = if (vectorMagnitude _dir < 0.01) then { [0, 0, 0] } else { vectorNormalized _dir };
private _hands = ((getPosASLVisual _who) vectorAdd (_dir vectorMultiply AGH_LINE_HANDS_OUT)) vectorAdd [0, 0, AGH_LINE_HANDS_UP];
if (isNull _holder) exitWith { _hands };

([_line] call agh_fnc_lineGeom) params ["", "_top", "_bottom"];
private _ab = _bottom vectorDiff _top;
private _l2 = _ab vectorDotProduct _ab;
private _k = if (_l2 < 0.0001) then { 0 } else { (((_hands vectorDiff _top) vectorDotProduct _ab) / _l2) max 0 min 1 };
private _near = _top vectorAdd (_ab vectorMultiply _k);
private _off = _hands vectorDiff _near;
if (vectorMagnitude _off > 1.5) then { _hands = _near vectorAdd ((vectorNormalized _off) vectorMultiply 1.5) };
_hands
