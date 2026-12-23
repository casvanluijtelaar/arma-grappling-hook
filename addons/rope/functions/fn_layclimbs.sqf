// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [corners] call agh_fnc_layClimbs: the upright parts of a laid rope that are high enough to climb, as [first, last]
// indexes into its corners (findClimbs of the prototype, SPK-07).
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_pts"];
private _climbs = [];
private _start = 0;
private _sign = 0;
private _close = {
    if (_sign != 0 && { abs (((_pts select _this) select 1) - ((_pts select _start) select 1)) >= LAY_CLIMB_MIN }) then { _climbs pushBack [_start, _this] };
};
for "_i" from 1 to (count _pts - 1) do {
    (_pts select (_i - 1)) params ["_as", "_ah"];
    (_pts select _i) params ["_bs", "_bh"];
    private _dh = _bh - _ah;
    private _now = [0, [-1, 1] select (_dh > 0)] select (abs _dh > LAY_STEEP * abs (_bs - _as));
    if (_now != _sign) then {
        (_i - 1) call _close;
        _start = _i - 1;
        _sign = _now;
    };
};
(count _pts - 1) call _close;
_climbs
