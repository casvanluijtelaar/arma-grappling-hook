// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hands] call agh_fnc_ropeParts: the rope's pose in two parts, [hanging, coil]. The hanging part
// runs from the top of the rope's line straight to its bottom, or, when held, through the hands (an ASL point,
// or [] for none) and from them straight down, along the ground to the bottom where it reaches the ground
// (ROPE-01), in pieces of at most AGH_ROPE_SEG. A rope that reaches its bottom lays the rest of its
// length there as the first `coil` points of agh_fnc_ropeCoil after the bottom; one that ends above the
// ground hangs its whole length, from the hands when held, and has a coil of 0.
#include "..\script_component.hpp"

params ["_anchor", ["_hands", []]];

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom"];
private _length = _anchor getVariable ["agh_length", 0];
private _ground = ((_top select 2) - _length) < (_bottom select 2) + 0.01;

private _line = [_top];
if (_hands isNotEqualTo []) then {
    _line pushBack [_hands select 0, _hands select 1, ((_hands select 2) min ((_top select 2) - 0.05)) max ((_bottom select 2) + 0.05)];
};
private _used = 0;
for "_i" from 1 to (count _line - 1) do { _used = _used + ((_line select (_i - 1)) distance (_line select _i)) };
if (_ground) then {
    // From the hands straight down to the ground, and along it to the bottom.
    if (_hands isNotEqualTo []) then {
        private _below = [(_line select -1) select 0, (_line select -1) select 1, _bottom select 2];
        if (((_below distance2D _bottom) > 0.05) && { ((_line select -1) select 2) > (_bottom select 2) + 0.05 }) then {
            _used = _used + ((_line select -1) distance _below);
            _line pushBack _below;
        };
    };
    _used = _used + ((_line select -1) distance _bottom);
    _line pushBack _bottom;
} else {
    _line pushBack ((_line select -1) vectorAdd [0, 0, -((_length - _used) max 0)]);
    _used = _length;
};

private _hang = [_top];
for "_i" from 1 to (count _line - 1) do {
    private _a = _line select (_i - 1);
    private _ab = (_line select _i) vectorDiff _a;
    private _n = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG) max 1;
    for "_k" from 1 to _n do { _hang pushBack (_a vectorAdd (_ab vectorMultiply (_k / _n))) };
};
private _coil = 0;
if (_ground) then {
    _coil = (floor ((_length - _used) / AGH_ROPE_SEG) max 0) min (count ([_anchor] call agh_fnc_ropeCoil) - 1);
};
[_hang, _coil]
