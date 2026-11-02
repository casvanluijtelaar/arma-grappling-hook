// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_retrieve: asks the server to take the rope down and give the unit its item
// (PR-10).
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_anchor", objNull, [objNull]]];
if (!hasInterface || {isNull _unit} || {!local _unit}) exitWith {};

[_unit, _anchor] remoteExecCall ["agh_fnc_srvRetrieve", 2];
