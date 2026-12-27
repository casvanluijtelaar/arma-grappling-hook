// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [key] call agh_fnc_looseRemove: deletes what this machine has of a hook in flight or a loose rope (ROPE-11): the bare
// hook it draws and, where it made the rope, the rope and its end, which go from every machine. When a rope goes up in
// its place, when its missed hook is picked up or goes, or when nothing took the hook's place. What took its place shows
// from now on (agh_fnc_looseShown).
#include "..\script_component.hpp"

params ["_key"];
private _l = agh_loose getOrDefault [_key, createHashMap];
if (count _l == 0) exitWith {};
agh_loose deleteAt _key;
if (!isNull (_l get "rope")) then { ropeDestroy (_l get "rope") };
[_l] call agh_fnc_looseShown;
if (!isNull (_l get "end")) then { deleteVehicle (_l get "end") };
{ if (!isNull _x) then { _x setVariable ["agh_looseRope", nil] } } forEach [_l get "proj"];
["agh_looseGone", [_key]] call CBA_fnc_localEvent;
