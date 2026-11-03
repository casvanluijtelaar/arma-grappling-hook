// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeCoil: the coil a rope that reaches its bottom lays there, as points AGH_ROPE_SEG
// apart from the bottom outward: a flat spiral on the side the rope faces out to, 4.5 cm further out each
// turn, as long as the rope. Computed once from the rope's state and kept on the anchor, on this machine.
#include "..\script_component.hpp"

params ["_anchor"];
private _coil = _anchor getVariable "agh_rope_coil";
if (!isNil "_coil") exitWith { _coil };

([_anchor] call agh_fnc_ropeLine) params ["", "_bottom", "_facing"];
private _length = _anchor getVariable ["agh_length", 0];
private _r0 = 0.25;
private _centre = _bottom vectorAdd [_r0 * sin _facing, _r0 * cos _facing, 0];
private _z = (_bottom select 2) + 0.02;
_coil = [[_bottom select 0, _bottom select 1, _z]];
private _prev = _coil select 0;
private _arc = 0;
private _phi = 0;
while { (count _coil - 1) * AGH_ROPE_SEG < _length } do {
    _phi = _phi + 0.05;
    private _r = _r0 + 0.00716 * _phi;
    private _ang = _facing + 180 + deg _phi;
    private _p = [(_centre select 0) + _r * sin _ang, (_centre select 1) + _r * cos _ang, _z];
    _arc = _arc + (_p distance _prev);
    _prev = _p;
    if (_arc >= AGH_ROPE_SEG) then { _coil pushBack _p; _arc = 0 };
};
_anchor setVariable ["agh_rope_coil", _coil];
_coil
