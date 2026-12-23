// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [corners, length] call agh_fnc_layLength: the rope laid from the hook, the first corner, until its length runs out
// (layLength of the prototype, SPK-07). One that runs out hangs in the air; one that runs out on its way up something
// falls back to the foot of it. Returns [corners laid, length left over].
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_pts", "_length"];
private _steepUp = {
    params ["_p", "_q"];
    private _rise = (_q select 1) - (_p select 1);
    _rise > 0 && { _rise > LAY_STEEP * abs ((_q select 0) - (_p select 0)) }
};
private _laid = [_pts select 0];
private _left = _length;
for "_i" from 1 to (count _pts - 1) do {
    private _a = _pts select (_i - 1);
    private _b = _pts select _i;
    private _d = _a distance2D _b;
    if (_d > _left) exitWith {
        if ([_a, _b] call _steepUp) then {
            while { count _laid > 1 && { [_laid select -2, _laid select -1] call _steepUp } } do {
                private _p = _laid deleteAt (count _laid - 1);
                _left = _left + (_p distance2D (_laid select -1));
            };
        } else {
            private _f = _left / _d;
            _laid pushBack [(_a select 0) + ((_b select 0) - (_a select 0)) * _f, (_a select 1) + ((_b select 1) - (_a select 1)) * _f];
            _left = 0;
        };
    };
    _laid pushBack _b;
    _left = _left - _d;
};
[_laid, _left]
