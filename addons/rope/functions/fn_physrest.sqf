// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [rope, dt] call agh_fnc_physRest: whether the rope has come to rest, called once a step while nobody holds it
// (prototypes/rope, ropeAtRest): no point has gone further than 3 cm in 0.5 s (04-functional-requirements.md,
// section 1). Once it is at rest the caller steps it no more (ROPE-09, PERF-01). [rope] with no dt wakes it.
#include "..\script_component.hpp"

params ["_r", ["_dt", -1]];
if (_dt < 0) exitWith {
    _r set ["restFor", 0];
    _r set ["restPos", []];
    _r set ["asleep", false];
    false
};
private _for = (_r get "restFor") + _dt;
_r set ["restFor", _for];
if (_for < AGH_PHYS_REST_TIME - 0.000001) exitWith { _r get "asleep" };
_r set ["restFor", 0];
private _pos = _r get "pos";
private _was = _r get "restPos";
private _still = _was isNotEqualTo [] && { count _was == count _pos };
if (_still) then {
    { if ((_x distance (_was select _forEachIndex)) > AGH_PHYS_REST_WAY) exitWith { _still = false } } forEach _pos;
};
_r set ["restPos", +_pos];
_r set ["asleep", _still];
_still
