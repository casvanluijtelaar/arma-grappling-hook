// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [rope, h, ds, spacing] call agh_fnc_physFeed: the hip, point h of the rope, moves ds m down the rope (up when
// negative): the length above it grows and the one below shrinks (prototypes/rope, ropeFeed). Once one is under
// half a point's spacing, the point beyond it changes sides, set on the straight line between its new
// neighbours, so the rope's shape and length stay as they were. Returns the hip's place in the list.
#include "..\script_component.hpp"

params ["_r", "_h", "_ds", "_sp"];
private _len = _r get "len";
private _pull = _r get "pull";
private _late = _r get "late";
private _n = count (_r get "pos");
private _swap = {
    params ["_a", "_b"];
    { private _l = _r get _x; private _t = _l select _a; _l set [_a, _l select _b]; _l set [_b, _t] } forEach ["pos", "vel", "acc", "winv", "rad", "damp"];
};
private _between = {
    params ["_i", "_a", "_b", "_t"];
    private _s = (_t max 0) min 1;
    private _pos = _r get "pos";
    private _vel = _r get "vel";
    _pos set [_i, (_pos select _a) vectorAdd (((_pos select _b) vectorDiff (_pos select _a)) vectorMultiply _s)];
    _vel set [_i, (_vel select _a) vectorAdd (((_vel select _b) vectorDiff (_vel select _a)) vectorMultiply _s)];
};
_len set [_h - 1, (_len select (_h - 1)) + _ds];
_len set [_h, (_len select _h) - _ds];
if ((_len select (_h - 1)) < 0.5 * _sp && { _h > 1 }) exitWith {
    private _below = _len select _h;
    [_h - 1, _h] call _swap;
    _len set [_h - 2, (_len select (_h - 2)) + (_len select (_h - 1))];
    _len set [_h - 1, _below - _sp];
    _len set [_h, _sp];
    _pull set [_h - 2, _pull select (_h - 1)];
    _pull set [_h - 1, _pull select _h];
    _late set [_h - 1, 0];
    _late set [_h, 0];
    [_h, _h - 1, _h + 1, (_len select (_h - 1)) / _below] call _between;
    _h - 1
};
if ((_len select _h) < 0.5 * _sp && { _h < _n - 2 }) exitWith {
    private _above = _len select (_h - 1);
    [_h, _h + 1] call _swap;
    _len set [_h + 1, (_len select (_h + 1)) + (_len select _h)];
    _len set [_h - 1, _sp];
    _len set [_h, _above - _sp];
    _pull set [_h + 1, _pull select _h];
    _pull set [_h, _pull select (_h - 1)];
    _late set [_h - 1, 0];
    _late set [_h, 0];
    _late set [_h + 1, 0];
    [_h, _h - 1, _h + 1, _sp / _above] call _between;
    _h + 1
};
_h
