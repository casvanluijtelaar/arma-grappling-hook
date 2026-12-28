// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, part] call agh_fnc_ropePart: one part of a rope that can be climbed (CLB-13), by its index in the anchor's
// agh_parts, or the one its holder is on where part is left out (agh_holderPart): a HashMap, empty for no such part.
// Worked out once on each machine from the state the server shares and kept on the anchor, so every machine, the server's
// range check of AUTH-06 among them, has the same.
//   first, last   the indexes of its top and its bottom in agh_corners
//   facing, out   the way out from the wall it hangs on, in degrees and as a unit vector
//   way           the line a climber's hip rests along, from the top down, ASL: a point for each corner of the part,
//                 AGH_HANG_OUT out from it, and AGH_LEAN_OUT for each metre the part goes out as it goes down more, so
//                 that a climber on a slope has their soles on it
//   outs, along   how far out each of those lies from the top, and how far down the line it lies
//   bent          whether the part has a bend on its way or leans, so the rope may lie over something (agh_fnc_ropeOver)
//   lenTop        the length of rope above the hip at the top, where the feet hang AGH_TOP_DROP below the edge, or where
//                 the part is so low that the feet are on the ground before that, there
//   lenMax        and at the bottom, where the feet reach it, or the rope's end above the ground
//   ground        whether the bottom lies on something: false for the end of a rope that hangs in the air
//   bottomZ       the bottom's height
#include "..\script_component.hpp"

params ["_anchor", ["_i", -2]];
if (_i == -2) then { _i = _anchor getVariable ["agh_holderPart", -1] };
private _parts = _anchor getVariable ["agh_parts", []];
if (_i < 0 || { _i >= count _parts }) exitWith { createHashMap };
private _kept = _anchor getVariable "agh_rope_parts";
if (isNil "_kept") then {
    _kept = _parts apply { createHashMap };
    _anchor setVariable ["agh_rope_parts", _kept];
};
private _part = _kept select _i;
if (count _part > 0) exitWith { _part };

(_parts select _i) params ["_top", "_bottom", "_facing"];
private _corners = _anchor getVariable "agh_corners";
private _first = _corners find _top;
private _last = _corners find _bottom;
private _points = _corners select [_first min _last, abs (_first - _last) + 1];
if (_first > _last) then { reverse _points };
private _out = [sin _facing, cos _facing, 0];
// How far each stretch goes out for each metre it goes down, and each corner's hip as its stretches have it.
private _leans = [];
for "_k" from 1 to (count _points - 1) do {
    private _d = (_points select _k) vectorDiff (_points select (_k - 1));
    _leans pushBack (0 max ((_d vectorDotProduct _out) / (0.01 max -(_d select 2))));
};
private _way = [];
{
    private _lean = ((_leans select (0 max (_forEachIndex - 1))) + (_leans select (_forEachIndex min (count _leans - 1)))) / 2;
    _way pushBack (_x vectorAdd (_out vectorMultiply (AGH_HANG_OUT + AGH_LEAN_OUT * _lean)));
} forEach _points;
private _from = _way select 0;
private _outs = _way apply { (_x vectorDiff _from) vectorDotProduct _out };
private _along = [0];
for "_k" from 1 to (count _way - 1) do { _along pushBack ((_along select -1) + ((_way select _k) distance (_way select (_k - 1)))) };
_part = createHashMapFromArray [
    ["first", _first], ["last", _last], ["facing", _facing], ["out", _out], ["way", _way], ["outs", _outs], ["along", _along],
    ["bent", count _way > 2 || { selectMax _outs > AGH_LEANS }], ["bottomZ", _bottom select 2],
    ["ground", !(_anchor getVariable ["agh_rope_hangs", false] && { _last == count _corners - 1 })]
];
// The length at which the hip is AGH_HIP_UP above the bottom.
private _z = (_bottom select 2) + AGH_HIP_UP;
private _len = 0;
for "_k" from 1 to (count _way - 1) do {
    private _a = (_way select (_k - 1)) select 2;
    private _b = (_way select _k) select 2;
    if (_b <= _z) exitWith {
        _len = (_along select (_k - 1)) + ((_along select _k) - (_along select (_k - 1))) * (0 max ((_a - _z) / (0.001 max (_a - _b))));
    };
};
private _lenTop = (AGH_TOP_DROP - AGH_HIP_UP) min _len max AGH_TOP_LEAST;
_part set ["lenTop", _lenTop];
_part set ["lenMax", _len max _lenTop];
_kept set [_i, _part];
_part
