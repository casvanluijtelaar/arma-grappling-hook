// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [state, most] call agh_fnc_laySimplify: goes on with one simplifying, Ramer-Douglas-Peucker with a stack of its own
// (simplify of the prototype, SPK-07), by at most about that many looks at a point, so that a frame pays for a part of
// it. The state is [points, keep, stack, segment, tolerance], made as [points, points apply { false }, [[0, last]],
// [], tolerance] with the first and last of keep true. Returns the looks it took; it is done once the stack and the
// segment are empty, keep then telling which points stay.
#include "..\script_component.hpp"

params ["_st", "_most"];
_st params ["_pts", "_keep", "_stack", "_seg", "_tol"];
// A whole number, as the looks count indexes.
_most = ceil _most;
private _looks = 0;
while { _looks < _most && { _seg isNotEqualTo [] || { _stack isNotEqualTo [] } } } do {
    if (_seg isEqualTo []) then {
        (_stack deleteAt (count _stack - 1)) params ["_i", "_j"];
        _seg = [_i, _j, _i + 1, -1, 0];
    };
    _seg params ["_i", "_j", "_k", "_at", "_off"];
    (_pts select _i) params ["_as", "_ah"];
    (_pts select _j) params ["_bs", "_bh"];
    private _ds = _bs - _as;
    private _dh = _bh - _ah;
    private _len2 = _ds * _ds + _dh * _dh;
    if (_len2 < 1e-12) then { _ds = 0; _dh = 0; _len2 = 1 };
    private _last = (_j - 1) min (_k + _most - _looks - 1);
    for "_q" from _k to _last do {
        (_pts select _q) params ["_s", "_h"];
        _s = _s - _as;
        _h = _h - _ah;
        private _u = 0 max (((_s * _ds + _h * _dh) / _len2) min 1);
        private _d = (_s - _ds * _u) ^ 2 + (_h - _dh * _u) ^ 2;
        if (_d > _off) then { _off = _d; _at = _q };
    };
    _looks = _looks + ((_last - _k + 1) max 1);
    if (_last >= _j - 1) then {
        if (_off > _tol * _tol) then {
            _keep set [_at, true];
            _stack pushBack [_i, _at];
            _stack pushBack [_at, _j];
        };
        _seg = [];
    } else { _seg = [_i, _j, _last + 1, _at, _off] };
};
_st set [3, _seg];
_looks
