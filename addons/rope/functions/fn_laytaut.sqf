// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [corners, standDepth, bridge] call agh_fnc_layTaut: the corners pulled taut (pullTaut of the prototype, SPK-07):
// between two tops deep enough to stand on the upper hull, which passes a sill or a small dip. A dip deeper than the
// bridge is not passed: the hull is taken on both sides of its deepest point. Returns the corners that are left.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_pts", "_standDepth", "_bridge"];

// [points, i, j] call _far: the point between i and j furthest from the line between them, [index, distance squared].
private _far = {
    params ["_p", "_i", "_j"];
    (_p select _i) params ["_as", "_ah"];
    (_p select _j) params ["_bs", "_bh"];
    private _ds = _bs - _as;
    private _dh = _bh - _ah;
    private _len2 = _ds * _ds + _dh * _dh;
    if (_len2 < 1e-12) then { _ds = 0; _dh = 0; _len2 = 1 };
    private _at = -1;
    private _off = 0;
    for "_q" from (_i + 1) to (_j - 1) do {
        (_p select _q) params ["_s", "_h"];
        _s = _s - _as;
        _h = _h - _ah;
        private _u = 0 max (((_s * _ds + _h * _dh) / _len2) min 1);
        private _d = (_s - _ds * _u) ^ 2 + (_h - _dh * _u) ^ 2;
        if (_d > _off) then { _off = _d; _at = _q };
    };
    [_at, _off]
};

private _hull = {
    params ["_part"];
    if (count _part < 3) exitWith { _part };
    private _up = [];
    {
        _x params ["_s", "_h"];
        while {
            count _up > 1 && {
                (_part select (_up select -2)) params ["_as", "_ah"];
                (_part select (_up select -1)) params ["_bs", "_bh"];
                (_bs - _as) * (_h - _ah) - (_bh - _ah) * (_s - _as) >= 0
            }
        } do { _up deleteAt (count _up - 1) };
        _up pushBack _forEachIndex;
    } forEach _part;
    private _res = [_part select 0];
    for "_k" from 1 to (count _up - 1) do {
        private _i = _up select (_k - 1);
        private _j = _up select _k;
        ([_part, _i, _j] call _far) params ["_at", "_off"];
        if (_off > _bridge * _bridge) then {
            {
                private _side = [_x] call _hull;
                _res append (_side select [1, count _side]);
            } forEach [_part select [_i, _at - _i + 1], _part select [_at, _j - _at + 1]];
        } else { _res pushBack (_part select _j) };
    };
    _res
};

private _last = count _pts - 1;
private _res = [_pts select 0];
// Where the part since the last top began.
private _loose = 0;
private _i = 0;
while { _i < _last } do {
    private _j = _i;
    while {
        _j < _last && {
            (_pts select _j) params ["_as", "_ah"];
            (_pts select (_j + 1)) params ["_bs", "_bh"];
            abs (_bh - _ah) <= LAY_STEEP * (_bs - _as)
        }
    } do { _j = _j + 1 };
    if (_j > _i && { ((_pts select _j) select 0) - ((_pts select _i) select 0) >= _standDepth }) then {
        private _part = [_pts select [_loose, _i - _loose + 1]] call _hull;
        _res append (_part select [1, count _part]);
        _res append (_pts select [_i + 1, _j - _i]);
        _loose = _j;
    };
    _i = _j max (_i + 1);
};
private _part = [_pts select [_loose, _last - _loose + 1]] call _hull;
_res append (_part select [1, count _part]);
_res
