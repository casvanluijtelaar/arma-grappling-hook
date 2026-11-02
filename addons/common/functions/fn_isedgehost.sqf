// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object] call agh_fnc_isEdgeHost: whether an object, or terrain (objNull), can hold a hook (ROPE-03, part
// 3): not a vehicle, person or animal, tree or bush. The stand-in filter of research/tests/edge-probe until M01.
#include "..\script_component.hpp"

params ["_obj"];

if (isNull _obj) exitWith { true };
if (_obj isKindOf "AllVehicles") exitWith { false };
private _vegetation = nearestTerrainObjects [getPosATL _obj, ["TREE", "SMALL TREE", "BUSH"], 1, false, true];
if (_obj in _vegetation) exitWith { false };
private _path = toLowerANSI ((getModelInfo _obj) select 1);
(["plants", "vegetation", "\tree\", "\bush\"] findIf { (_path find _x) > -1 }) == -1
