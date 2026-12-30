// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass] call agh_fnc_placeHook, with agh_hook_short or agh_hook_long: asks the server to place a hook at the edge the unit stands on
// (PR-05). Called where the unit is local; the outcome shows in the rope state and agh_refused.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_item", "", [""]]];
if (!hasInterface || {isNull _unit} || {!local _unit}) exitWith {};

[_unit, _item] remoteExecCall ["agh_fnc_srvPlace", 2];
