// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_ropePieces: what a rope along the points of line, ASL, is drawn with, as one entry a straight:
// [its way, its pieces], each piece as [its index in agh_rope_pieces, where it starts]. A straight takes the longest pieces
// that fit, for an object costs the same whatever its length (PERF-02, PERF-05); its last piece ends on the straight's end
// and lies back over the one before it, so none sticks out through what the corner lies on. A straight shorter than the
// shortest piece takes that one, and one of no length none.
#include "..\script_component.hpp"

params ["_line"];
private _all = [];
for "_i" from 1 to (count _line - 1) do {
    private _a = _line select (_i - 1);
    private _way = _a vectorFromTo (_line select _i);
    private _long = _a distance (_line select _i);
    private _pieces = [];
    if (_long >= 0.01) then {
        // The longest piece no longer than the straight, as often as it fits; then what is left by the shortest one that
        // covers it.
        private _lengths = [0.3, 0.9, 3, 9];
        private _k = (_lengths findIf { _x > _long }) - 1;
        if (_k < -1) then { _k = 3 };
        _k = _k max 0;
        private _length = _lengths select _k;
        private _n = floor (_long / _length + 0.001);
        for "_q" from 0 to (_n - 1) do { _pieces pushBack [_k, _a vectorAdd (_way vectorMultiply (_q * _length))] };
        private _rest = _long - _n * _length;
        if (_n == 0) then { _pieces pushBack [0, _a] };
        if (_n > 0 && { _rest > 0.001 }) then {
            private _last = _lengths findIf { _x >= _rest };
            _pieces pushBack [AGH_ROPE_STRAIGHTS / 2 + _last, _a vectorAdd (_way vectorMultiply (_long - (_lengths select _last)))];
        };
    };
    _all pushBack [_way, _pieces];
};
_all
