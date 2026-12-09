// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_addActions, on a machine with a player: adds the interaction-menu actions to the
// player's unit (CTL-02): "Place hook" while the unit carries a placed hook, and "Get on rope" and
// "Retrieve rope" while a free rope is in reach. Run for each new player unit (C6). The mark of a unit
// that has them names the unit itself, because the engine hands a respawned unit the variables of the unit
// that died, and the new unit has none of its actions.
#include "..\script_component.hpp"

params ["_unit"];
if ((_unit getVariable ["agh_rope_actions", objNull]) isEqualTo _unit) exitWith {};
_unit setVariable ["agh_rope_actions", _unit];

private _off = "_this isEqualTo _target && {(_target getVariable ['agh_climbState', 'OFF']) isEqualTo 'OFF'}";
{
    _x params ["_item", "_title"];
    _unit addAction [localize _title, {
        params ["_target", "", "", "_item"];
        [_target, _item] call agh_fnc_placeHook;
    }, _item, 1.4, false, true, "", format ["%1 && {'%2' in items _target}", _off, _item]];
} forEach [["agh_placed_short", "STR_agh_rope_actionPlaceShort"], ["agh_placed_long", "STR_agh_rope_actionPlaceLong"]];

_unit addAction [localize "STR_agh_rope_actionGetOn", {
    params ["_target"];
    private _anchor = [_target, true] call agh_fnc_ropeInReach;
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_getOn };
}, nil, 1.5, true, true, "", _off + " && {!isNull ([_target, true] call agh_fnc_ropeInReach)}"];

_unit addAction [localize "STR_agh_rope_actionRetrieve", {
    params ["_target"];
    private _anchor = [_target, true] call agh_fnc_ropeInReach;
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_retrieve };
}, nil, 1.3, false, true, "", _off + " && {!isNull ([_target, true] call agh_fnc_ropeInReach)}"];
