// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [key] call agh_fnc_looseRemove, on a machine with a player: deletes a loose rope this machine draws and its bare
// hook in flight (ROPE-11): when a rope goes up in its place, when its missed hook is picked up or goes, or when
// nothing took the hook's place.
#include "..\script_component.hpp"

params ["_key"];
private _l = agh_loose getOrDefault [_key, createHashMap];
if (count _l == 0) exitWith {};
agh_loose deleteAt _key;
{ deleteVehicle _x } forEach (_l get "coilObjs");
{ { deleteVehicle _x } forEach (_y select 0) } forEach (_l get "pool");
if (!isNull (_l get "hook")) then { deleteVehicle (_l get "hook") };
{ if (!isNull _x) then { _x setVariable ["agh_looseRope", nil] } } forEach [_l get "proj", _l get "holder"];
["agh_looseGone", [_key]] call CBA_fnc_localEvent;
