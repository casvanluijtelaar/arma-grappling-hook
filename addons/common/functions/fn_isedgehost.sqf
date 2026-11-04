// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [object] call agh_fnc_isEdgeHost: whether a surface's object can hold a hook (ROPE-03, part 3). objNull is
// terrain. Not a vehicle, person or animal (AllVehicles), not a weapon holder (a missed hook lying there),
// and not a tree, bush or fence: by the map type of a
// map object, and by the class and model path of any other.
#include "..\script_component.hpp"

params ["_obj"];

if (isNull _obj) exitWith { true };
if (_obj isKindOf "AllVehicles" || { _obj isKindOf "WeaponHolder" } || { _obj isKindOf "WeaponHolderSimulated" }) exitWith { false };
if (_obj in (nearestTerrainObjects [getPosATL _obj, ["TREE", "SMALL TREE", "BUSH", "FENCE"], 1, false, true])) exitWith { false };
private _s = toLowerANSI (((getModelInfo _obj) select 1) + "|" + typeOf _obj);
(["\plants", "plants_f", "vegetation", "\tree\", "\bush\", "fence", "wired", "wire_"] findIf { (_s find _x) > -1 }) == -1
