// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [key] call agh_fnc_simRemove: stops stepping a rope or loose rope of agh_sim and deletes what this machine drew
// of it.
#include "..\script_component.hpp"

params ["_key"];
private _e = agh_sim get _key;
if (isNil "_e") exitWith {};
{ deleteVehicle _x } forEach (_e get "objs");
agh_sim deleteAt _key;
private _o = _e get "obj";
if (!isNull _o) then {
    _o setVariable [["agh_looseRope", "agh_ropeDrawn"] select ((_e get "kind") isEqualTo "anchor"), nil];
};
