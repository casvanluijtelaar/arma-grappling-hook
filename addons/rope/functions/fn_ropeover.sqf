// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [part, hipASL, length] call agh_fnc_ropeOver: what the rope above a climber's hip lies over (CLB-14): [the point the
// climber swings about, ASL, the length of rope from it to the hip, its index among the corners of the part's way
// (agh_fnc_ropePart)]. A rope pulled taut from the top of the part to the hip lies over each bend that
// stands out past the straight line between what is above it and the hip, and comes off it as the hip goes out past that
// line, so a climber on the face below a bend swings about the bend and one who pushes off far enough about what is above
// it. The length of rope from the top to the hip is what a rope so pulled has to where they rest (agh_fnc_ropeAt).
// A straight part has the top and nothing more.
#include "..\script_component.hpp"

params ["_part", "_hip", "_len"];
private _way = _part get "way";
private _top = _way select 0;
if !(_part get "bent") exitWith { [_top, _len, 0] };
private _outs = _part get "outs";
private _out = _part get "out";
// The corners a taut rope to a point lies over, as indexes, the top first.
private _taut = {
    params ["_to"];
    private _toOut = (_to vectorDiff _top) vectorDotProduct _out;
    private _toZ = _to select 2;
    private _on = [0];
    {
        private _k = _forEachIndex + 1;
        if (_x select 2 <= _toZ + 0.01) exitWith {};
        _on pushBack _k;
    } forEach (_way select [1]);
    // From the last corner up, each that lies inside the line past it is not touched.
    private _hull = [];
    {
        private _c = [_outs select _x, (_way select _x) select 2, _x];
        while { count _hull > 1 && { [_hull select -2, _hull select -1, _c] call _inside } } do { _hull deleteAt (count _hull - 1) };
        _hull pushBack _c;
    } forEach _on;
    private _c = [_toOut, _toZ, -1];
    while { count _hull > 1 && { [_hull select -2, _hull select -1, _c] call _inside } } do { _hull deleteAt (count _hull - 1) };
    _hull apply { _x select 2 }
};
private _inside = {
    params ["_a", "_b", "_c"];
    (_b select 0) <= (_a select 0) + ((_c select 0) - (_a select 0)) * ((_a select 1) - (_b select 1)) / (0.001 max ((_a select 1) - (_c select 1))) + 0.005
};
private _length = {
    params ["_on"];
    private _sum = 0;
    for "_k" from 1 to (count _on - 1) do { _sum = _sum + ((_way select (_on select _k)) distance (_way select (_on select (_k - 1)))) };
    _sum
};
private _rest = [_part, _len] call agh_fnc_ropeAt;
private _under = [_rest] call _taut;
private _over = [_hip] call _taut;
private _at = _over select -1;
[
    _way select _at,
    0.05 max (([_under] call _length) + (_rest distance (_way select (_under select -1))) - ([_over] call _length)),
    _at
]
