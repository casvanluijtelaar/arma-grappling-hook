// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [state, most] call agh_fnc_layTaut: goes on with pulling corners taut (pullTaut of the prototype, SPK-07) by about
// that many looks at a corner, so that a frame pays for a part of it. Between two tops deep enough to stand on the rope
// is their upper hull, which passes a sill and a small dip; any other dip deeper than the bridge is not passed: the hull
// is taken on both sides of its deepest point. A gap narrower than the stand depth, such as the slit between a wall and
// a ramp built against it, is passed however deep. The state is made as [corners, standDepth, bridge]; it is done, and
// its first element holds the corners that are left, once its fourth is 3. Returns the looks it took.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_st", "_most"];
if (count _st == 3) then { _st append [0, 0, [], [], 0] };
// pts, stand depth, bridge, stage, the corner it is at, kept corners or the result, parts to come, where the part since
// the last top began.
_st params ["_pts", "_standDepth", "_bridge", "_stage", "_i", "_res", "_todo", "_loose"];
private _looks = 0;
while { _looks < _most && { _stage < 3 } } do {
    switch (_stage) do {
        // The gaps narrower than the stand depth go first: a corner with a higher one on both sides of it, the two no
        // further apart than that.
        case 0: {
            private _end = count _pts - 1;
            while { _i <= _end && { _looks < _most } } do {
                (_pts select _i) params ["_s", "_h"];
                private _left = -1e6;
                private _slit = false;
                private _q = _i - 1;
                while { !_slit && { _q >= 0 } && { _s - ((_pts select _q) select 0) <= _standDepth } } do {
                    (_pts select _q) params ["_as", "_ah"];
                    _looks = _looks + 1;
                    if (_ah > _h + 0.01 && { _ah > _left }) then {
                        _left = _ah;
                        private _j = _i + 1;
                        while { _j <= _end && { ((_pts select _j) select 0) - _as <= _standDepth } } do {
                            _looks = _looks + 1;
                            if (((_pts select _j) select 1) > _h + 0.01) exitWith { _slit = true };
                            _j = _j + 1;
                        };
                    };
                    _q = _q - 1;
                };
                if (!_slit) then { _res pushBack (_pts select _i) };
                _looks = _looks + 1;
                _i = _i + 1;
            };
            if (_i > _end) then {
                _pts = _res;
                _res = [_pts select 0];
                _stage = 1;
                _i = 0;
            };
        };
        // The tops deep enough to stand on, and the parts between them: [0, corners] for a hull, [1, corners] as it is.
        case 1: {
            private _last = count _pts - 1;
            while { _i < _last && { _looks < _most } } do {
                private _j = _i;
                while {
                    _j < _last && {
                        (_pts select _j) params ["_as", "_ah"];
                        (_pts select (_j + 1)) params ["_bs", "_bh"];
                        abs (_bh - _ah) <= LAY_STEEP * (_bs - _as)
                    }
                } do { _j = _j + 1; _looks = _looks + 1 };
                if (_j > _i && { ((_pts select _j) select 0) - ((_pts select _i) select 0) >= _standDepth }) then {
                    _todo pushBack [0, _pts select [_loose, _i - _loose + 1]];
                    _todo pushBack [1, _pts select [_i + 1, _j - _i]];
                    _loose = _j;
                };
                _i = _j max (_i + 1);
                _looks = _looks + 1;
            };
            if (_i >= _last) then {
                _todo pushBack [0, _pts select [_loose, _last - _loose + 1]];
                reverse _todo;
                _stage = 2;
            };
        };
        // Each part adds all its corners but the first, which the one before it ended on.
        case 2: {
            if (_todo isEqualTo []) exitWith { _pts = _res; _stage = 3 };
            (_todo deleteAt (count _todo - 1)) params ["_kind", "_part", "_i0", "_j0"];
            switch (_kind) do {
                case 0: {
                    if (count _part < 3) exitWith { _res append (_part select [1, count _part]); _looks = _looks + 1 };
                    // The upper hull; each of its sides is looked at next.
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
                    for "_k" from (count _up - 1) to 1 step -1 do { _todo pushBack [2, _part, _up select (_k - 1), _up select _k] };
                    _looks = _looks + count _part;
                };
                case 1: { _res append _part; _looks = _looks + 1 };
                case 2: {
                    // The corner furthest under this side.
                    (_part select _i0) params ["_as", "_ah"];
                    (_part select _j0) params ["_bs", "_bh"];
                    private _ds = _bs - _as;
                    private _dh = _bh - _ah;
                    private _len2 = _ds * _ds + _dh * _dh;
                    if (_len2 < 1e-12) then { _ds = 0; _dh = 0; _len2 = 1 };
                    private _at = -1;
                    private _off = 0;
                    for "_q" from (_i0 + 1) to (_j0 - 1) do {
                        (_part select _q) params ["_s", "_h"];
                        _s = _s - _as;
                        _h = _h - _ah;
                        private _u = 0 max (((_s * _ds + _h * _dh) / _len2) min 1);
                        private _d = (_s - _ds * _u) ^ 2 + (_h - _dh * _u) ^ 2;
                        if (_d > _off) then { _off = _d; _at = _q };
                    };
                    _looks = _looks + _j0 - _i0;
                    if (_off > _bridge * _bridge) then {
                        _todo pushBack [0, _part select [_at, _j0 - _at + 1]];
                        _todo pushBack [0, _part select [_i0, _at - _i0 + 1]];
                    } else { _res pushBack (_part select _j0) };
                };
            };
        };
    };
};
{ _st set [_forEachIndex, _x] } forEach [_pts, _standDepth, _bridge, _stage, _i, _res, _todo, _loose];
_looks
