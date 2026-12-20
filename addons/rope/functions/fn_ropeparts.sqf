// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hip] call agh_fnc_ropeParts: the rope's pose in parts, [hanging, coil, coilOffset]. The hanging part
// runs from the eye of the bare hook on the lip (agh_fnc_lipHook, ROPE-05) straight to the bottom of the rope's line, or, when held, through the holder's hip (an ASL point,
// or [] for none) and from it straight down, along the ground to the bottom where it reaches the ground
// (ROPE-01), in pieces of at most AGH_ROPE_SEG. A rope that reaches its bottom lays the rest of its
// length there as the first `coil` points of agh_fnc_ropeCoil after the bottom; one that ends above the
// ground hangs its whole length, from the hip when held, and has a coil of 0. The coil lies at agh_fnc_ropeCoil's points
// moved by coilOffset, [0, 0, 0] but for a holder on foot.
#include "..\script_component.hpp"

params ["_anchor", ["_hip", []]];

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom"];
// The rope is drawn from where it is tied, the hook's eye down the face below the lip, not from the line's top out
// over the drop that a climber moves along.
private _eye = ([_anchor] call agh_fnc_lipHook) select 2;
private _length = _anchor getVariable ["agh_length", 0];

// A holder on foot (CLB-16): the rope runs straight from the top to the hip and down to the feet, and the
// length they do not need lies at their feet, the coil moved there by the offset returned.
if (_hip isNotEqualTo [] && { _anchor getVariable ["agh_onFoot", false] }) exitWith {
    private _feet = [_hip select 0, _hip select 1, (_hip select 2) - AGH_HIP_UP + 0.02];
    private _hang = [_eye];
    private _used = 0;
    {
        private _a = _hang select -1;
        private _ab = _x vectorDiff _a;
        _used = _used + vectorMagnitude _ab;
        private _n = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG) max 1;
        for "_k" from 1 to _n do { _hang pushBack (_a vectorAdd (_ab vectorMultiply (_k / _n))) };
    } forEach [_hip, _feet];
    private _coilPts = [_anchor] call agh_fnc_ropeCoil;
    private _coil = (floor ((_length - _used) / AGH_ROPE_SEG) max 0) min (count _coilPts - 1);
    [_hang, _coil, _feet vectorDiff (_coilPts select 0)]
};
// The rope reaches the ground when its bottom lies above the end of its length; one whose bottom is the end
// of its length (agh_fnc_ropeCreate) hangs free, as agh_fnc_holdStart reads it.
private _ground = ((_top select 2) - _length) < (_bottom select 2) - 0.01;

private _line = [_eye];
if (_hip isNotEqualTo []) then {
    _line pushBack [_hip select 0, _hip select 1, ((_hip select 2) min ((_top select 2) - 0.05)) max ((_bottom select 2) + 0.05)];
};
// The rope's length is measured from the line's top, as the climber's (agh_bottomASL): the hook takes the drop
// from the top to its eye, so a rope that hangs free ends at its bottom and lays the coil it would from the top.
private _used = ((_top select 2) - (_eye select 2)) max 0;
for "_i" from 1 to (count _line - 1) do { _used = _used + ((_line select (_i - 1)) distance (_line select _i)) };
if (_ground) then {
    // From the hip straight down to the ground, and along it to the bottom.
    if (_hip isNotEqualTo []) then {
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

private _hang = [_eye];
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
[_hang, _coil, [0, 0, 0]]
