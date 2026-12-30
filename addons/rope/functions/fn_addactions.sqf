// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_addActions, on a machine with a player: adds the interaction-menu actions to the
// player's unit (CTL-02): "Place hook", one for each length, while the unit carries that hook and stands at an
// edge, by the answer agh_fnc_placeLook keeps, and "Get on rope" and
// "Retrieve rope" while a rope is in reach, free or held: the server refuses a held one with taken, so the
// player sees "Someone is on this rope." (US-019, US-026), and a free one in reach is chosen first. Run for each new player unit and once a second (C6). The
// mark on the unit, agh_rope_actions, is [unit, action ids]: it names the unit itself, because the engine
// hands a respawned unit the variables of the unit that died, and the new unit has none of its actions;
// and it lists the ids, so actions a mission removed (CTL-03, US-052) are found missing and added again,
// the ones left removed first so none shows twice.
#include "..\script_component.hpp"

params ["_unit"];
(_unit getVariable ["agh_rope_actions", []]) params [["_owner", objNull], ["_ids", []]];
if (_owner isEqualTo _unit && {_ids isNotEqualTo []} && {private _have = actionIDs _unit; (_ids findIf { !(_x in _have) }) < 0}) exitWith {};
if (_owner isEqualTo _unit) then { { _unit removeAction _x } forEach _ids };

private _off = "_this isEqualTo _target && {(_target getVariable ['agh_climbState', 'OFF']) isEqualTo 'OFF'}";
_ids = [];
{
    _x params ["_items", "_title"];
    _ids pushBack (_unit addAction [localize _title, {
        params ["_target", "", "", "_items"];
        private _item = (_items arrayIntersect itemsWithMagazines _target) param [0, ""];
        if (_item isNotEqualTo "") then { [_target, _item] call agh_fnc_placeHook };
    }, _items, 1.4, false, true, "", format ["%1 && {agh_place_edge isEqualTo _target} && {(%2 arrayIntersect itemsWithMagazines _target) isNotEqualTo []}", _off, _items]]);
    // A hook of release 0.1.0, which can only be placed, goes first.
} forEach [[["agh_placed_short", "agh_hook_short"], "STR_agh_rope_actionPlaceShort"], [["agh_placed_long", "agh_hook_long"], "STR_agh_rope_actionPlaceLong"]];

_ids pushBack (_unit addAction [localize "STR_agh_rope_actionGetOn", {
    params ["_target"];
    private _anchor = [_target, true] call agh_fnc_ropeInReach;
    if (isNull _anchor) then { _anchor = [_target, false] call agh_fnc_ropeInReach };
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_getOn };
}, nil, 1.5, true, true, "", _off + " && {!isNull ([_target, false] call agh_fnc_ropeInReach)}"]);

_ids pushBack (_unit addAction [localize "STR_agh_rope_actionRetrieve", {
    params ["_target"];
    private _anchor = [_target, true, true] call agh_fnc_ropeInReach;
    if (isNull _anchor) then { _anchor = [_target, false, true] call agh_fnc_ropeInReach };
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_retrieve };
}, nil, 1.3, false, true, "", _off + " && {!isNull ([_target, false, true] call agh_fnc_ropeInReach)}"]);

_unit setVariable ["agh_rope_actions", [_unit, _ids]];
