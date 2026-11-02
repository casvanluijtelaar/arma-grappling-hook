// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_ropeReach: how the unit is in reach of the rope (04-functional-requirements.md,
// section 1): "top" standing on the top within 1.5 m of the anchor, "line" within 2.0 m of the nearest
// point of the rope's line, or "" out of reach.
#include "..\script_component.hpp"

params ["_unit", "_anchor"];

private _pos = getPosASL _unit;
private _anchorPos = getPosASL _anchor;
if (_pos distance _anchorPos <= 1.5 && {(_pos select 2) > (_anchorPos select 2) - 0.5}) exitWith { "top" };

([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom"];
private _z = ((_pos select 2) max (_bottom select 2)) min (_top select 2);
private _nearest = [_top select 0, _top select 1, _z];
["", "line"] select (_pos distance _nearest <= 2)
