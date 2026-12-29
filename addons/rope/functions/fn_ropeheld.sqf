// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hip] call agh_fnc_ropeHeld: how the part a rope is held on is drawn (ROPE-01), as [from, to, points, line]: the
// indexes of its two ends among the points of agh_fnc_layPose, and the points, ASL, that stand in for those from one end to
// the other, the hook's end first, no further apart than AGH_ROPE_SEG, and the corners alone of the same. From the top it lies over what it lies over above the
// hip (agh_fnc_ropeOver), runs from there straight to the hip, and from the hip hangs down: over the bends more than 0.3 m
// below it and on to the bottom; with none left, straight down to the bottom's height and along to it; or for the
// rest of the rope's length where it ends above the ground. What the rope does above and below the part stays as it lay.
#include "..\script_component.hpp"

params ["_anchor", "_hip"];
private _i = _anchor getVariable ["agh_holderPart", -1];
private _part = [_anchor, _i] call agh_fnc_ropePart;
((([_anchor] call agh_fnc_layPose) select 3) select _i) params ["_from", "_to", "_drawn"];
([_part, _hip, _part get "lenTop"] call agh_fnc_ropeOver) params ["_about", "", "_at"];
private _bottom = _drawn select -1;
private _z = _hip select 2;
if (_part get "ground") then { _z = _z max ((_bottom select 2) + 0.05) };
_hip = [_hip select 0, _hip select 1, _z];
private _line = _drawn select [0, _at + 1];
_line pushBack _hip;
if (_part get "ground") then {
    private _below = (_drawn select [_at + 1]) select { _x select 2 < _z - 0.3 };
    if (count _below < 2) then {
        // A part that leans is under the hip further down: the rope goes to its foot as it is.
        private _out = _part get "out";
        if (_z - (_bottom select 2) > 0.05 && { (_hip vectorDiff _bottom) vectorDotProduct _out > 0 }) then { _line pushBack [_hip select 0, _hip select 1, _bottom select 2] };
        _below = [_bottom];
    };
    _line append _below;
} else {
    private _way = _part get "along";
    _line pushBack (_hip vectorAdd [0, 0, -(0.05 max ((_way select -1) - (_way select _at) - (_about distance _hip)))]);
};
private _pts = [_line select 0];
for "_k" from 1 to (count _line - 1) do {
    private _a = _line select (_k - 1);
    private _d = (_line select _k) vectorDiff _a;
    private _long = vectorMagnitude _d;
    if (_long < 0.01) then { continue };
    private _n = ceil (_long / AGH_ROPE_SEG);
    // Hundreds of points on a long rope, in every frame its climber moves: apply takes half of what a counted loop does.
    private _step = _d vectorMultiply (1 / _n);
    _pts append ((agh_rope_steps select [0, _n]) apply { _a vectorAdd (_step vectorMultiply _x) });
};
if ((_part get "first") > (_part get "last")) then { reverse _pts; reverse _line };
[_from, _to, _pts, _line]
