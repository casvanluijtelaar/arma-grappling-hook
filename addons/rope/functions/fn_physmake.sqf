// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [points, lengths, pointMass] call agh_fnc_physMake: a rope of the rope's physics (C4; prototypes/rope,
// makeRope): points at `points`, `lengths` apart (one fewer), each weighing pointMass kg, at rest, none of
// them heavy. Or [state] with a HashMap of a rope's lists, which it copies (a check's start). Returns the rope,
// a HashMap: pos, prev, vel, acc, winv, rad, damp, len, pull, late, pointMass, taut, work, restFor, restPos,
// asleep.
#include "..\script_component.hpp"

if (_this isEqualTypeArray [createHashMap]) exitWith {
    private _s = _this select 0;
    private _r = createHashMap;
    { _r set [_x, +(_s get _x)] } forEach ["pos", "vel", "len", "pull", "late", "winv", "rad", "damp"];
    _r set ["prev", +(_s get "pos")];
    _r set ["acc", (_s get "pos") apply { [0, 0, 0] }];
    _r set ["pointMass", _s get "pointMass"];
    _r set ["taut", _s getOrDefault ["taut", 0]];
    _r set ["work", 0];
    _r set ["restFor", 0];
    _r set ["restPos", []];
    _r set ["asleep", false];
    _r
};
params ["_points", "_lengths", "_pm"];
createHashMapFromArray [
    ["pos", +_points], ["prev", +_points], ["vel", _points apply { [0, 0, 0] }], ["acc", _points apply { [0, 0, 0] }],
    ["winv", _points apply { 1 / _pm }], ["rad", _points apply { AGH_PHYS_RADIUS }], ["damp", _points apply { 0 }],
    ["len", +_lengths], ["pull", _lengths apply { 0 }], ["late", _lengths apply { 0 }],
    ["pointMass", _pm], ["taut", 0], ["work", 0], ["restFor", 0], ["restPos", []], ["asleep", false]
]
