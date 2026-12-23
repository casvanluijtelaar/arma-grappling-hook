// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, state] call agh_fnc_layDraw, on a machine with a player: draws a laid rope once (SPK-07) from the state the
// server shares, [corners ASL from the hook on, length left over, parts, caught], with the game's rope segments, as
// agh_fnc_ropeDraw does: along the corners 2 cm off what they lie on, the length left over as a flat coil at the
// rope's end where that lies on something, and the bare hook at its first corner, over the edge it caught or lying.
// The objects go with agh_fnc_layRemove.
#include "..\script_component.hpp"

params ["_anchor", "_state"];
_state params ["_corners", "_spare", "", "_caught"];
if (!hasInterface || { count _corners < 1 }) exitWith {};
private _pts = _corners apply { _x vectorAdd [0, 0, 0.02] };
private _objs = [];
private _draw = {
    params ["_a", "_b"];
    if (_a distance _b < 0.005) exitWith {};
    private _o = [_a] call agh_fnc_ropeObject;
    [_o, _a, _b] call agh_fnc_ropeSegment;
    _objs pushBack _o;
};
for "_i" from 1 to (count _pts - 1) do {
    private _a = _pts select (_i - 1);
    private _b = _pts select _i;
    private _d = _a distance _b;
    // A segment is as long as its model, so the last one of a length ends on the corner and lies back over the one
    // before it, and never sticks out through what the corner lies on.
    if (_d > AGH_ROPE_SEG) then {
        private _u = (_b vectorDiff _a) vectorMultiply (1 / _d);
        for "_k" from 0 to (floor (_d / AGH_ROPE_SEG) - 1) do {
            [_a vectorAdd (_u vectorMultiply (_k * AGH_ROPE_SEG)), _b] call _draw;
        };
        [_b vectorDiff (_u vectorMultiply AGH_ROPE_SEG), _b] call _draw;
    } else { [_a, _b] call _draw };
};
if (_spare >= AGH_ROPE_SEG) then {
    // A flat spiral like agh_fnc_ropeCoil's, 4.5 cm further out each turn.
    private _end = _pts select -1;
    private _prev = _end;
    private _n = floor (_spare / AGH_ROPE_SEG);
    private _r = 0.25;
    private _phi = 0;
    for "_k" from 1 to _n do {
        _phi = _phi + AGH_ROPE_SEG / _r;
        _r = 0.25 + 0.00716 * _phi;
        private _p = _end vectorAdd [_r * sin deg _phi, 0.25 - _r * cos deg _phi, 0];
        [_prev, _p] call _draw;
        _prev = _p;
    };
};
private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _pts select 0, true];
private _back = if (count _pts > 1) then { (_pts select 1) vectorDiff (_pts select 0) } else { [0, 1, 0] };
if (vectorMagnitude _back < 0.01) then { _back = [0, 1, 0] };
_back = vectorNormalized _back;
private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_back select 2) > 0.9);
_hook setVectorDirAndUp [vectorNormalized (_back vectorCrossProduct _side), _back];
// Caught, its crown lies on the lip and its shank along the rope; else its eye is at the rope's first corner.
_hook setPosASL ((_pts select 0) vectorAdd (_back vectorMultiply ([-AGH_HOOK_EYE, AGH_HOOK_CROWN] select _caught)) vectorAdd [0, 0, 0.03]);
_objs pushBack _hook;
agh_lay_drawn set [netId _anchor, _objs];
