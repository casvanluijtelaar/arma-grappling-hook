// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [entry, last] call agh_fnc_simDraw, on a machine with a player: draws a rope or loose rope through the points
// it steps, as local simple objects of the game's rope segment model at its own size (agh_fnc_ropeObject,
// ROPE-05, C4), as many along each length between two points as cover it, and keeps the points in the anchor's
// agh_ropeDrawn (6.4). With `last` given, it draws again only the lengths up to that point, with as many
// objects as the last whole draw gave each: the lengths a frame moves between two steps, to the hook in flight
// or the holder's hip (agh_fnc_simTick).
#include "..\script_component.hpp"

params ["_e", ["_last", -1]];
if (!hasInterface) exitWith {};
private _pts = (_e get "rope") get "pos";
private _objs = _e get "objs";
private _per = _e getOrDefault ["per", []];
if (_last >= 0 && { count _per > _last }) exitWith {
    private _k = 0;
    for "_i" from 0 to _last do {
        private _a = _pts select _i;
        private _ab = (_pts select (_i + 1)) vectorDiff _a;
        private _m = _per select _i;
        for "_j" from 0 to (_m - 1) do {
            [_objs select _k, _a vectorAdd (_ab vectorMultiply (_j / _m)), _a vectorAdd (_ab vectorMultiply ((_j + 1) / _m))] call agh_fnc_ropeSegment;
            _k = _k + 1;
        };
    };
    if ((_e get "kind") isEqualTo "anchor") then { (_e get "obj") setVariable ["agh_ropeDrawn", +_pts] };
};
_per = [];
private _k = 0;
for "_i" from 0 to (count _pts - 2) do {
    private _a = _pts select _i;
    private _ab = (_pts select (_i + 1)) vectorDiff _a;
    // A length a frame stretches, the hip's or the hook's, keeps its objects covered as it grows.
    private _m = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG + 0.5) max 1;
    _per pushBack _m;
    for "_j" from 0 to (_m - 1) do {
        private _p = _a vectorAdd (_ab vectorMultiply (_j / _m));
        private _q = _a vectorAdd (_ab vectorMultiply ((_j + 1) / _m));
        if (_k >= count _objs) then { _objs pushBack ([_p] call agh_fnc_ropeObject) };
        [_objs select _k, _p, _q] call agh_fnc_ropeSegment;
        _k = _k + 1;
    };
};
while { count _objs > _k } do { deleteVehicle (_objs deleteAt (count _objs - 1)) };
_e set ["per", _per];
if ((_e get "kind") isEqualTo "anchor") then { (_e get "obj") setVariable ["agh_ropeDrawn", +_pts] };
