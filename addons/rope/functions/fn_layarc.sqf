// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [originASL, touchedASL, arrival] call agh_fnc_layArc: a hook's flight rebuilt from what its landing report carries
// (SPK-07): where it left the hand, where it touched and its velocity there. Returns [span, height, m, k]: d metres
// back across the ground from the touch, the hook flew at height - m d - k d^2 (LAY arcs, agh_fnc_layStep). A thrown
// hook has no air friction (THR-01), so k = g / (2 v^2) for its speed v across the ground, which a flight never
// changes, and m follows from its passing through the origin.
#include "..\script_component.hpp"

params ["_origin", "_touched", "_arrival"];
private _span = _origin distance2D _touched;
private _height = _touched select 2;
private _across = if (_arrival isEqualTo []) then { 0 } else { vectorMagnitude [_arrival select 0, _arrival select 1, 0] };
if (_span < 0.01) exitWith { [_span, _height max (_origin select 2), 0, 0] };
private _k = if (_across < 0.05) then { 0 } else { 9.8066 / (2 * _across * _across) };
[_span, _height, (_height - (_origin select 2) - _k * _span * _span) / _span, _k]
