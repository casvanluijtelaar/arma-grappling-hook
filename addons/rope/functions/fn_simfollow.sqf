// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [entry] call agh_fnc_simFollow, on a machine with a player, in a frame between two steps of a rope: a loose
// rope's first point is put on the hook this frame draws in flight, and a held rope's hip on the hip this frame
// sees, with the straight length above it from the top, and those lengths alone are drawn again
// (agh_fnc_simDraw). The physics takes them from there at its next step.
#include "..\script_component.hpp"

params ["_e"];
private _r = _e get "rope";
private _pos = _r get "pos";
private _o = _e get "obj";
if ((_e get "kind") isEqualTo "loose") exitWith {
    if (isNull _o || { (typeOf _o) isNotEqualTo "agh_ammo_hook" }) exitWith {};
    _pos set [0, getPosASLVisual _o];
    [_e, 0] call agh_fnc_simDraw;
};
private _h = _e get "hip";
if (_h < 1) exitWith {};
private _hip = [_o] call agh_fnc_ropeHands;
if (_hip isEqualTo []) exitWith {};
private _top = _pos select 0;
private _d = _hip vectorDiff _top;
for "_i" from 1 to (_h - 1) do { _pos set [_i, _top vectorAdd (_d vectorMultiply (_i / _h))] };
_pos set [_h, _hip];
[_e, _h] call agh_fnc_simDraw;
