// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [diag, off, rhs, lam, fixed, n] call agh_fnc_physBand: the change of each pull of agh_fnc_physStep, the band
// of equations diag, off, rhs solved with one walk down and one back up (prototypes/rope, solveBand). A fixed
// pull goes to 0 whatever the others do. Returns the n changes.
#include "..\script_component.hpp"

params ["_diag", "_off", "_rhs", "_lam", "_fixed", "_n"];
private _c = [];
private _xs = [];
private _cBefore = 0;
private _xBefore = 0;
for "_i" from 0 to (_n - 1) do {
    if (_fixed select _i) then {
        _cBefore = 0;
        _xBefore = -(_lam select _i);
    } else {
        private _o = if (_i > 0) then { _off select (_i - 1) } else { 0 };
        private _b = (_rhs select _i) - _o * _xBefore;
        private _k = (_diag select _i) - _o * _cBefore;
        _cBefore = if (_i < _n - 1) then { (_off select _i) / _k } else { 0 };
        if (_i < _n - 1 && { _fixed select (_i + 1) }) then {
            _b = _b + (_off select _i) * (_lam select (_i + 1));
            _cBefore = 0;
        };
        _xBefore = _b / _k;
    };
    _c pushBack _cBefore;
    _xs pushBack _xBefore;
};
for "_i" from (_n - 2) to 0 step -1 do { _xs set [_i, (_xs select _i) - (_c select _i) * (_xs select (_i + 1))] };
_xs
